-- ClassService: ruleta de clases, slots y diamantes ganados jugando.
--
-- * La ruleta cuesta diamantes y da una clase al azar (Config.Roulette.Weights).
--   La clase que sale REEMPLAZA automaticamente a la del slot equipado,
--   sea mejor o peor.
-- * Free to play = 1 slot; mas slots se compran con Robux (MonetizationService).
--   Cada slot nuevo empieza con la clase por defecto.
-- * Antes de la partida eliges que slot usar (solo fuera de la noche).
--   Para cambiar la clase de otro slot: equipalo y gira.
-- * Politica de Roblox: si el pais del jugador restringe objetos aleatorios
--   pagados, solo puede girar con diamantes ganados jugando.
-- * Diamantes gratis: cada N noches sobrevividas y con logros.
--
-- La ruleta y los slots se usan en el LOBBY. En el mall solo se permiten en
-- Studio para probar (Config.Debug.ClassesInMallInStudio). Los diamantes por
-- noches y logros se dan en el mall.

local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Util = require(Shared.Util)
local Remotes = require(Shared.Remotes)
local GameState = require(Shared.GameState)
local Place = require(Shared.Place)

local DataService = require(script.Parent.DataService)
local PlayerStats = require(script.Parent.PlayerStats)
local PassService = require(script.Parent.PassService)
local AchievementService = require(script.Parent.AchievementService)

local ClassService = {}

local rng = Random.new()
local restricted = {} -- [Player] = boolean (PaidRandomItemsRestricted)
local lastRequest = {} -- [Player] = os.clock()
local luckyFromWheel = {} -- [Player] = os.clock() del ultimo tiro afortunado pedido en la ruleta fisica

local function notify(player: Player, message: string, kind: string?)
	Remotes.event("Notify"):FireClient(player, message, kind or "info")
end

local function isNight(): boolean
	return GameState.Folder:GetAttribute("Phase") == "Night"
end

-- Ante la duda (error consultando la politica), se trata como restringido.
local function loadPolicy(player: Player)
	local ok, info = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	local isRestricted = not ok or (info and info.ArePaidRandomItemsRestricted == true)
	restricted[player] = isRestricted
	player:SetAttribute("PaidRandomRestricted", isRestricted)
end

function ClassService.IsRestricted(player: Player): boolean
	return restricted[player] ~= false
end

-- Probabilidades en porcentaje (para mostrarlas). Ordenadas como Config.ClassOrder.
function ClassService.GetOdds(lucky: boolean?): { { Class: string, Percent: number } }
	return Config.getRouletteOdds(lucky)
end

----------------------------------------------------------------------
-- Ruleta y slots
----------------------------------------------------------------------

-- Slot bloqueado: no se puede girar sobre el (evita cambiar la clase sin querer).
function ClassService.IsSlotLocked(player: Player, slot: number?): boolean
	local data = DataService.GetData(player)
	if not data then
		return false
	end
	return (data.LockedSlots or {})[tostring(slot or data.EquippedSlot)] == true
end

local function lockedMessage(player: Player): string
	local data = DataService.GetData(player)
	return string.format("El slot %d está bloqueado. Desbloquéalo (🔒) para girar.", if data then data.EquippedSlot else 1)
end
ClassService.LockedMessage = lockedMessage

-- Pone la clase en el slot equipado (sea mejor o peor) y guarda.
-- Devuelve el mensaje para el jugador.
local function applySpinResult(player: Player, className: string): string
	local data = DataService.GetData(player)
	if not data then
		return ""
	end
	local slot = data.EquippedSlot
	local previous = data.ClassSlots[slot] or Config.DefaultClass
	-- La placa sobre la cabeza espera a que termine la animacion del cliente
	player:SetAttribute("SpinRevealAt", workspace:GetServerTimeNow() + Config.Roulette.RevealSeconds)
	DataService.Update(player, function(d)
		d.ClassSlots[slot] = className
	end)
	PlayerStats.Apply(player)
	AchievementService.Check(player) -- logros de "consigue una clase Epica/Legendaria/Mitica"
	DataService.Save(player) -- que no se pierda el giro si se cae el servidor
	return string.format(
		"¡Obtuviste %s! Reemplazó a %s en el slot %d.",
		Config.Classes[className].DisplayName,
		Config.Classes[previous].DisplayName,
		slot
	)
end

-- Tiro afortunado (compra con Robux): garantiza una clase Epica o superior.
-- (No se ofrece con el slot equipado bloqueado; si ya esta pagado, se entrega igual.)
-- Lo llama MonetizationService al procesar el recibo. false = Roblox lo reintenta
-- (p. ej. si el jugador no esta en el lobby).
function ClassService.LuckySpin(player: Player): boolean
	if not DataService.GetData(player) or not Place.ClassesEnabledHere() then
		return false
	end
	local className = Util.weightedRandom(Config.getRouletteWeights(true), rng)
	if not className then
		return false
	end
	local message = applySpinResult(player, className)
	-- Comprado desde el boton 🍀 de la ruleta fisica: gira esa rueda (RouletteService);
	-- si no, se abre el panel de clases y se anima ahi
	local fromWheel = luckyFromWheel[player]
	luckyFromWheel[player] = nil
	local handler = ClassService.WheelLuckyHandler
	if fromWheel and os.clock() - fromWheel < 300 and handler and handler(player, className, message) then
		return true
	end
	Remotes.event("SpinResult"):FireClient(player, className, message)
	return true
end

-- La siguiente compra del tiro afortunado viene del boton de la ruleta fisica
function ClassService.MarkLuckyFromWheel(player: Player)
	luckyFromWheel[player] = os.clock()
end

-- La pone RouletteService: (player, clase, mensaje) -> true si la rueda fisica lo anima
ClassService.WheelLuckyHandler = nil :: ((Player, string, string) -> boolean)?

function ClassService.Spin(player: Player): (boolean, string, string?)
	local data = DataService.GetData(player)
	if not data then
		return false, "Datos no cargados", nil
	end
	if not Place.ClassesEnabledHere() then
		return false, "La ruleta está en el lobby", nil
	end
	if isNight() then
		return false, "La ruleta no está disponible durante la noche", nil
	end
	if ClassService.IsSlotLocked(player) then
		return false, lockedMessage(player), nil
	end
	local cost = Config.getSpinCost(PassService.Owns(player, "VIP")) -- VIP: con descuento
	if not DataService.TrySpendDiamonds(player, cost, ClassService.IsRestricted(player)) then
		if ClassService.IsRestricted(player) and data.Diamonds >= cost then
			return false, "En tu país solo puedes girar con diamantes ganados jugando", nil
		end
		return false, "Diamantes insuficientes", nil
	end

	local className = Util.weightedRandom(Config.getRouletteWeights(false), rng) or Config.DefaultClass
	return true, applySpinResult(player, className), className
end

function ClassService.EquipSlot(player: Player, slot: any): (boolean, string)
	local data = DataService.GetData(player)
	if not data then
		return false, "Datos no cargados"
	end
	if not Place.ClassesEnabledHere() then
		return false, "Los slots se cambian en el lobby"
	end
	if isNight() then
		return false, "No puedes cambiar de clase durante la noche"
	end
	if type(slot) ~= "number" or not data.ClassSlots[slot] then
		return false, "Slot vacío"
	end
	DataService.Update(player, function(d)
		d.EquippedSlot = slot
	end)
	PlayerStats.Apply(player)
	return true, "Clase equipada: " .. Config.Classes[data.ClassSlots[slot]].DisplayName
end

function ClassService.LockSlot(player: Player, slot: any, locked: any): (boolean, string)
	local data = DataService.GetData(player)
	if not data then
		return false, "Datos no cargados"
	end
	if type(slot) ~= "number" or not data.ClassSlots[slot] or type(locked) ~= "boolean" then
		return false, "Slot vacío"
	end
	DataService.Update(player, function(d)
		d.LockedSlots = d.LockedSlots or {}
		d.LockedSlots[tostring(slot)] = if locked then true else nil
	end)
	local className = Config.Classes[data.ClassSlots[slot]].DisplayName
	return true,
		if locked
			then string.format("Slot %d bloqueado: %s no se puede reemplazar al girar.", slot, className)
			else string.format("Slot %d desbloqueado: ya puedes girar sobre %s.", slot, className)
end

----------------------------------------------------------------------
-- Diamantes ganados jugando
----------------------------------------------------------------------

-- Los logros los lleva AchievementService (se desbloquean aqui, se reclaman en el lobby).
function ClassService.CheckAchievements(player: Player)
	AchievementService.Check(player)
end

-- Maestria: +1 noche a la clase equipada. Al subir de nivel se avisa y se aplica ya.
local function addMastery(player: Player)
	local className = DataService.GetEquippedClass(player)
	local before = 0
	DataService.Update(player, function(d)
		d.ClassMastery = d.ClassMastery or {}
		before = d.ClassMastery[className] or 0
		d.ClassMastery[className] = before + 1
	end)
	local oldLevel = Config.getMasteryLevel(before)
	local newLevel = Config.getMasteryLevel(before + 1)
	if newLevel > oldLevel then
		PlayerStats.Apply(player)
		notify(
			player,
			string.format("¡Maestría de %s: nivel %d! Su bonificación mejora.", Config.Classes[className].DisplayName, newLevel),
			"good"
		)
	end
	if game:GetService("RunService"):IsStudio() then
		print(string.format("[Maestría] %s: %s %d noches (nivel %d)", player.Name, className, before + 1, newLevel))
	end
end

-- Llamar cuando el jugador sobrevive una noche (despues de sumar NightsSurvived).
function ClassService.OnNightSurvived(player: Player)
	local data = DataService.GetData(player)
	if not data then
		return
	end
	addMastery(player)
	local every = Config.Diamonds.MilestoneNights
	if every > 0 and data.Lifetime.NightsSurvived % every == 0 then
		local nightmare = GameState.Folder:GetAttribute("Nightmare") == true
		local amount = Config.runDiamonds(Config.Diamonds.MilestoneReward, nightmare)
		DataService.AddDiamonds(player, amount, false)
		notify(
			player,
			string.format("¡%d noches sobrevividas! +%d diamantes%s", data.Lifetime.NightsSurvived, amount, if nightmare then " (☠ x2)" else ""),
			"good"
		)
	end
	ClassService.CheckAchievements(player)
end

----------------------------------------------------------------------
-- Arranque
----------------------------------------------------------------------

local function throttled(player: Player): boolean
	local now = os.clock()
	if lastRequest[player] and now - lastRequest[player] < 0.4 then
		return true
	end
	lastRequest[player] = now
	return false
end

function ClassService.Start()
	Remotes.func("RequestSpin").OnServerInvoke = function(player: Player)
		if throttled(player) then
			return false, "Demasiado rápido", nil
		end
		return ClassService.Spin(player)
	end
	Remotes.func("RequestEquipSlot").OnServerInvoke = function(player: Player, slot: any)
		if throttled(player) then
			return false, "Demasiado rápido"
		end
		return ClassService.EquipSlot(player, slot)
	end
	Remotes.func("RequestLockSlot").OnServerInvoke = function(player: Player, slot: any, locked: any)
		if throttled(player) then
			return false, "Demasiado rápido"
		end
		return ClassService.LockSlot(player, slot, locked)
	end

	Players.PlayerAdded:Connect(loadPolicy)
	for _, player in Players:GetPlayers() do
		task.spawn(loadPolicy, player)
	end
	DataService.ProfileLoaded:Connect(ClassService.CheckAchievements)

	Players.PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
		restricted[player] = nil
		luckyFromWheel[player] = nil
	end)
end

return ClassService
