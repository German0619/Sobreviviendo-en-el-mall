--!strict
-- NoteService (mall): notas del antiguo vigilante (Config.Notes, 2026-11-30).
--
-- Al empezar cada noche, a cada jugador vivo que aun le falten notas se le coloca la
-- siguiente (en orden) en un punto al azar del suelo del mall, entre MinDistance y
-- MaxDistance de los jugadores. Solo la ve el: el servidor pone en su Player NoteId y
-- NotePos y client/NotesFX dibuja la pagina. Al cogerla (remote PickNote) el servidor
-- comprueba la distancia, la guarda en data.Notes y la muestra (remote ShowNote).
-- Si no la coge, al acabar la noche desaparece y la noche siguiente sale en otro sitio.
-- Config.Debug.StudioNoteNear: en Studio sale cerca (10-25 studs) para probar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local GameState = require(Shared.GameState)

local DataService = require(script.Parent.DataService)
local EventUtil = require(script.Parent:WaitForChild("Events"):WaitForChild("EventUtil"))

local NoteService = {}

local IS_STUDIO = RunService:IsStudio()

local pending: { [Player]: { Id: string, Position: Vector3 } } = {}

local function nextNote(player: Player): string?
	local data = DataService.GetData(player)
	if not data then
		return nil
	end
	-- Pagina secreta (Config.Notes.Secret): a veces, si aun no la tiene y ya conoce las notas
	local secret = Config.Notes.Secret
	local found = 0
	for _, id in Config.Notes.Order do
		if data.Notes[id] then
			found += 1
		end
	end
	local forceSecret = IS_STUDIO and Config.Debug.StudioSecretNote == true
	if not data.Notes[secret.Id] and (forceSecret or (found >= secret.MinFound and math.random() < secret.Chance)) then
		return secret.Id
	end
	for _, id in Config.Notes.Order do
		if not data.Notes[id] then
			return id
		end
	end
	return nil
end

local function clear(player: Player)
	pending[player] = nil
	if player.Parent then
		player:SetAttribute("NoteId", nil)
		player:SetAttribute("NotePos", nil)
	end
end

-- Prueba: un punto del suelo a 10-25 studs del jugador, en su misma planta
local function pointNear(player: Player): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character :: Instance }
	local rng = Random.new()
	for _ = 1, 40 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local origin = root.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * rng:NextNumber(10, 25)
		-- sin paredes entre medias y suelo debajo a la altura de sus pies
		if not workspace:Raycast(root.Position, origin - root.Position, params) then
			local hit = workspace:Raycast(origin, Vector3.new(0, -12, 0), params)
			if hit and hit.Normal.Y > 0.8 and math.abs(hit.Position.Y - (root.Position.Y - 3)) < 3 then
				return hit.Position
			end
		end
	end
	return nil
end

local function placeFor(player: Player)
	local id = nextNote(player)
	if not id then
		return
	end
	local point = if IS_STUDIO and Config.Debug.StudioNoteNear
		then pointNear(player)
		else EventUtil.pointOnFloor(nil, Config.Notes.MinDistance, Config.Notes.MaxDistance)
	if not point then
		return
	end
	pending[player] = { Id = id, Position = point }
	player:SetAttribute("NoteId", id)
	player:SetAttribute("NotePos", point)
	if IS_STUDIO then
		print(string.format("[Notas] %s: %s en %s", player.Name, id, tostring(point)))
	end
end

local function pick(player: Player)
	local entry = pending[player]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not entry or not root or player:GetAttribute("Alive") ~= true then
		return
	end
	if (root.Position - entry.Position).Magnitude > Config.Notes.PickDistance + 6 then
		return
	end
	local id = entry.Id
	clear(player)
	DataService.Update(player, function(d)
		d.Notes[id] = true
	end)
	Remotes.event("ShowNote"):FireClient(player, id)
	if id == Config.Notes.Secret.Id then
		Remotes.event("Notify"):FireClient(player, "📜 Esta página no es del vigilante... Nuevo título: «Vida tranquila».", "good")
		return
	end
	local found, total = 0, #Config.Notes.Order
	local data = DataService.GetData(player)
	for _, noteId in Config.Notes.Order do
		if data and data.Notes[noteId] then
			found += 1
		end
	end
	Remotes.event("Notify"):FireClient(
		player,
		string.format("📜 Encontraste una página vieja (%d/%d). Puedes releerla en el lobby: BESTIARIO > NOTAS.", found, total),
		"info"
	)
end

function NoteService.Start()
	Remotes.event("PickNote").OnServerEvent:Connect(pick)

	GameState.Folder:GetAttributeChangedSignal("Phase"):Connect(function()
		if GameState.Folder:GetAttribute("Phase") == "Night" then
			task.delay(3, function()
				if GameState.Folder:GetAttribute("Phase") ~= "Night" then
					return
				end
				for _, player in EventUtil.alivePlayers() do
					placeFor(player)
				end
			end)
		else
			for player in pending do
				clear(player)
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		pending[player] = nil
	end)
end

return NoteService
