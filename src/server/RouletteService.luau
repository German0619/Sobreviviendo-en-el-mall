--!strict
-- RouletteService (lobby): ruletas fisicas de la plaza (Config.LobbyRoulettes).
--
-- Vas a la rueda, pulsas [E] en la consola (el cliente llama a RequestWheelSpin),
-- se cobran los diamantes y la rueda gira para todos:
--   * Clases: ClassService.Spin (mismo precio, descuento VIP, politica de objetos
--     aleatorios y reemplazo de la clase del slot equipado que el panel CLASES).
--   * Skins: CosmeticsService.Spin (precio de la caja, repetida = diamantes).
-- El servidor decide el resultado y el angulo final y lo publica en atributos del
-- modelo (SpinId, SpinFrom, SpinTo, SpinStart, SpinDuration, Spinner, Result...);
-- cada cliente anima la rueda con la hora del servidor (client/LobbyRoulettes).
-- Una rueda gira para una persona a la vez.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local Tags = require(Shared.Tags)
local Place = require(Shared.Place)

local RouletteBuilder = require(script.Parent.RouletteBuilder)
local ClassService = require(script.Parent.ClassService)
local CosmeticsService = require(script.Parent.CosmeticsService)

local RouletteService = {}

local RC = Config.LobbyRoulettes
local rng = Random.new()
local wheels: { [string]: Model } = {}
local busyUntil: { [string]: number } = {}
local lastRequest: { [Player]: number } = {}

local function notify(player: Player, message: string, kind: string?)
	Remotes.event("Notify"):FireClient(player, message, kind or "info")
end

-- Quita el puesto que la rueda sustituye (si sigue en el place).
local function removeStand(standId: string?)
	if not standId then
		return
	end
	for _, stand in CollectionService:GetTagged(Tags.LobbyStand) do
		if stand:GetAttribute("Stand") == standId then
			stand:Destroy()
		end
	end
end

local function nearConsole(player: Player, model: Model): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local console = model:FindFirstChild("Console")
	local button = console and console:FindFirstChild("Button") :: BasePart?
	if not root or not button then
		return false
	end
	return (root.Position - button.Position).Magnitude <= RC.MaxUseDistance
end

-- Sectores (1..n) de la rueda cuyo premio es `key`.
local function sectorsOf(model: Model, key: string): { number }
	local list = {}
	local keys = string.split((model:GetAttribute("SectorKeys") :: string?) or "", ",")
	for i, k in keys do
		if k == key then
			table.insert(list, i)
		end
	end
	return list
end

type SpinResult = {
	message: string,
	rarity: string?,
	resultText: string,
	resultItem: string?,
	resultSkin: string?,
	resultDuplicate: boolean,
}
local animateSpin: (player: Player, kind: string, model: Model, key: string, result: SpinResult) -> ()

local function spinWheel(player: Player, kind: any): (boolean, string)
	if type(kind) ~= "string" then
		return false, "Ruleta inválida"
	end
	local model = wheels[kind]
	if not model then
		return false, "Ruleta inválida"
	end
	local now = workspace:GetServerTimeNow()
	if (busyUntil[kind] or 0) > now then
		return false, "La ruleta está girando. Espera tu turno."
	end
	if not nearConsole(player, model) then
		return false, "Acércate a la consola de la ruleta."
	end

	-- Cobro y sorteo (mismas reglas que los paneles)
	local key: string?
	local message: string
	local rarity: string?
	local resultText: string
	-- Para la ventana del premio del cliente (vista 3D del objeto con su skin)
	local resultItem: string? -- objeto (skins) o clase (clases)
	local resultSkin: string?
	local resultDuplicate = false
	if kind == "Classes" then
		local ok, msg, className = ClassService.Spin(player)
		if not ok or type(className) ~= "string" then
			return false, msg
		end
		key, message = className, msg
		rarity = Config.Classes[className].Rarity
		resultText = Config.Classes[className].DisplayName
		resultItem = className
	else
		local ok, msg, itemId, skinId, duplicate = CosmeticsService.Spin(player)
		if not ok or type(skinId) ~= "string" then
			return false, msg
		end
		key, message = skinId, msg
		rarity = Config.Skins[skinId].Rarity
		resultText = string.format("%s · %s%s", Config.Cosmetics.ItemNames[itemId :: string] or "", Config.Skins[skinId].DisplayName, if duplicate then " (+💎)" else "")
		resultItem, resultSkin, resultDuplicate = itemId, skinId, duplicate == true
	end

	animateSpin(player, kind, model, key :: string, {
		message = message,
		rarity = rarity,
		resultText = resultText,
		resultItem = resultItem,
		resultSkin = resultSkin,
		resultDuplicate = resultDuplicate,
	})
	return true, ""
end

-- Hace girar la rueda `kind` hasta el premio `key` (el cobro y el sorteo ya estan hechos).
animateSpin = function(player: Player, kind: string, model: Model, key: string, result: SpinResult)
	local message = result.message
	local rarity = result.rarity
	local resultText = result.resultText
	local resultItem = result.resultItem
	local resultSkin = result.resultSkin
	local resultDuplicate = result.resultDuplicate
	local now = workspace:GetServerTimeNow()

	-- Angulo final: varias vueltas y frena dentro del sector (no siempre en su centro)
	local n = model:GetAttribute("Sectors") :: number
	local sa = 360 / n
	local options = sectorsOf(model, key :: string)
	local sector = if #options > 0 then options[rng:NextInteger(1, #options)] else 1
	local from = (model:GetAttribute("Angle") :: number?) or 0
	local jitter = (rng:NextNumber() - 0.5) * sa * 0.7
	local landing = (-(sector - 1) * sa + jitter - from) % 360
	local to = from + RC.Turns * 360 + landing
	local duration = RC.SpinSeconds
	local start = now + 0.2 -- margen para que llegue a todos

	busyUntil[kind] = start + duration + 1.2
	-- La placa sobre la cabeza y los slots del panel esperan a que se pare la rueda
	if kind == "Classes" then
		player:SetAttribute("SpinRevealAt", start + duration)
	end

	local prompt = model:FindFirstChild("SpinPrompt", true) :: ProximityPrompt?
	local luckyPrompt = model:FindFirstChild("LuckyPrompt", true) :: ProximityPrompt?
	if prompt then
		prompt.Enabled = false
	end
	if luckyPrompt then
		luckyPrompt.Enabled = false
	end
	model:SetAttribute("SpinFrom", from)
	model:SetAttribute("SpinTo", to)
	model:SetAttribute("SpinStart", start)
	model:SetAttribute("SpinDuration", duration)
	model:SetAttribute("Spinner", player.DisplayName)
	model:SetAttribute("SpinnerId", player.UserId)
	model:SetAttribute("Result", resultText)
	model:SetAttribute("ResultRarity", rarity)
	model:SetAttribute("ResultSector", sector)
	model:SetAttribute("ResultItem", resultItem)
	model:SetAttribute("ResultSkin", resultSkin)
	model:SetAttribute("ResultDuplicate", resultDuplicate)
	model:SetAttribute("SpinId", ((model:GetAttribute("SpinId") :: number?) or 0) + 1)

	task.delay(start + duration - now, function()
		-- Deja la rueda en su angulo final para quien entre despues
		model:SetAttribute("Angle", to % 360)
		RouletteBuilder.SetAngle(model, to % 360)
		-- Las skins las anuncia la ventana del premio (client/RewardPopup); las clases
		-- tambien llevan este aviso porque dice a quien reemplazo y en que slot.
		if player.Parent and kind == "Classes" then
			notify(player, message, "good")
		end
		task.wait(1.2)
		if prompt then
			prompt.Enabled = true
		end
		if luckyPrompt then
			luckyPrompt.Enabled = true
		end
	end)
end

-- Tiro afortunado comprado desde el boton 🍀 de la consola: la clase ya esta sorteada y
-- puesta en el slot (ClassService.LuckySpin); aqui solo se hace girar la rueda fisica.
-- Si la rueda esta ocupada, espera su turno (hasta un limite).
local function spinLuckyOnWheel(player: Player, className: string, message: string): boolean
	local model = wheels.Classes
	if not model then
		return false
	end
	-- Los slots y la placa no muestran la clase nueva hasta que la rueda se pare
	player:SetAttribute("SpinRevealAt", workspace:GetServerTimeNow() + 30)
	task.spawn(function()
		local deadline = os.clock() + 20
		while (busyUntil.Classes or 0) > workspace:GetServerTimeNow() and os.clock() < deadline do
			task.wait(0.25)
		end
		if not player.Parent then
			return
		end
		local class = Config.Classes[className]
		animateSpin(player, "Classes", model, className, {
			message = message,
			rarity = class.Rarity,
			resultText = "🍀 " .. class.DisplayName,
			resultItem = className,
			resultSkin = nil,
			resultDuplicate = false,
		})
	end)
	return true
end

function RouletteService.Start()
	if not Place.IsLobby then
		return
	end
	local lobby = workspace:FindFirstChild("Lobby")
	local folder = Instance.new("Folder")
	folder.Name = "Roulettes"
	folder.Parent = lobby or workspace
	for kind, def in RC.Wheels do
		removeStand(def.ReplacesStand)
		local model = RouletteBuilder.Build(kind, folder)
		if model then
			wheels[kind] = model
		end
	end

	ClassService.WheelLuckyHandler = spinLuckyOnWheel
	Remotes.func("RequestWheelSpin").OnServerInvoke = function(player: Player, kind: any)
		local t = os.clock()
		if lastRequest[player] and t - lastRequest[player] < 0.5 then
			return false, "Demasiado rápido"
		end
		lastRequest[player] = t
		return spinWheel(player, kind)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
	end)
end

return RouletteService
