-- MissionService: genera misiones emergentes durante la noche.
--
-- * Cada noche el equipo tiene una CUOTA de tareas (Config.getMissionGoal).
--   Al completarla, la noche se gana (NightManager lo comprueba con GetProgress).
-- * Lo que dan las tareas va a un FONDO COMUN del equipo (TakeTeamEarnings),
--   que NightManager reparte a partes iguales.
-- * Elige un tipo al azar (con pesos de Config.Missions) entre los que tengan
--   un punto libre (parte con tag MissionSpot y atributo MissionType).
-- * Cada mision tiene zona, tiempo limite y recompensa.
-- * Las misiones ignoradas disparan MissionService.Failed (EnemyService lo
--   usa para potenciar a los enemigos).
-- * Se replican al cliente en ReplicatedStorage.GameState.Missions.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Tags = require(Shared.Tags)
local Util = require(Shared.Util)
local Signal = require(Shared.Signal)
local Remotes = require(Shared.Remotes)
local GameState = require(Shared.GameState)

local DataService = require(script.Parent.DataService)
local LightService = require(script.Parent.LightService)
local SfxService = require(script.Parent.SfxService)

local MissionsFolder = script.Parent:WaitForChild("Missions")

-- Tipos implementados. Para agregar uno: crear el modulo en server/Missions
-- y registrarlo aqui (debe existir tambien en Config.Missions).
local handlers = {
	FixLights = require(MissionsFolder.FixLights),
	CleanSpill = require(MissionsFolder.CleanSpill),
	TakeOutTrash = require(MissionsFolder.TakeOutTrash),
	RestartGenerator = require(MissionsFolder.RestartGenerator),
	LockDoors = require(MissionsFolder.LockDoors),
	RestockStore = require(MissionsFolder.RestockStore),
	CheckCameras = require(MissionsFolder.CheckCameras),
	UnclogToilet = require(MissionsFolder.UnclogToilet),
	SilenceAlarm = require(MissionsFolder.SilenceAlarm),
	LostItem = require(MissionsFolder.LostItem),
	WaterPlants = require(MissionsFolder.WaterPlants),
	RefillVending = require(MissionsFolder.RefillVending),
	ResetRegisters = require(MissionsFolder.ResetRegisters),
	TurnOffDisplays = require(MissionsFolder.TurnOffDisplays),
	ClearTrays = require(MissionsFolder.ClearTrays),
	CollectCarts = require(MissionsFolder.CollectCarts),
	-- Progresivas (varios lugares en orden; fabrica Sequence)
	SecurityRound = require(MissionsFolder.SecurityRound),
	Delivery = require(MissionsFolder.Delivery),
	-- Tanda 2
	CloseFaucets = require(MissionsFolder.CloseFaucets),
	ResetArcade = require(MissionsFolder.ResetArcade),
	TurnOffProjector = require(MissionsFolder.TurnOffProjector),
	CheckExtinguishers = require(MissionsFolder.CheckExtinguishers),
	PayPhone = require(MissionsFolder.PayPhone),
	EmptyBins = require(MissionsFolder.EmptyBins),
	Inventory = require(MissionsFolder.Inventory),
	PurgeBoiler = require(MissionsFolder.PurgeBoiler),
	-- Alas nuevas: obra del Ala Sur, grandes almacenes, pasillo de servicio del Ala Norte
	UnplugTools = require(MissionsFolder.UnplugTools),
	CoverMannequins = require(MissionsFolder.CoverMannequins),
	RestoreEmergencyLights = require(MissionsFolder.RestoreEmergencyLights),
}

local MissionService = {}
MissionService.Completed = Signal.new() -- (mission, player)
MissionService.Failed = Signal.new() -- (mission)

local rng = Random.new()
local active = {} -- [id] = mission
local spotBusy = {} -- [BasePart] = true
local teamEarnings = 0 -- fondo comun del equipo esta noche
local doneCount = 0 -- tareas completadas esta noche
local failedCount = 0 -- tareas falladas esta noche (para el aviso de "Tarea fallida")
local goal = 1 -- cuota de la noche
local teamSize = 1
local running = false
local currentNight = 1
local idCounter = 0
local runToken = 0
local rewardMultiplier = 1 -- evento Hora de oro
local eventMissions = {} -- [handle] = true (misiones de evento activas)
local eventCounter = 0

local function notifyAll(text: string, kind: string)
	Remotes.event("Notify"):FireAllClients(text, kind)
end

local function zoneForSpot(spot: BasePart): string
	local z = spot:GetAttribute("Zone")
	if type(z) == "string" and z ~= "" then
		return z
	end
	return LightService.GetZoneAt(spot.Position) or "Mall"
end

local function getFreeSpots(missionType: string): { BasePart }
	local handler = handlers[missionType]
	local result = {}
	for _, inst in CollectionService:GetTagged(Tags.MissionSpot) do
		if inst:IsA("BasePart") and inst:GetAttribute("MissionType") == missionType and not spotBusy[inst] then
			if not handler.CanStart or handler.CanStart(inst, zoneForSpot(inst)) then
				table.insert(result, inst)
			end
		end
	end
	return result
end

local function addMarker(mission, part: BasePart)
	local gui = Instance.new("BillboardGui")
	gui.Name = "MissionMarker"
	gui.Size = UDim2.fromOffset(36, 36)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = math.huge -- se ve desde cualquier punto del mapa
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "!"
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 200, 60)
	label.TextStrokeTransparency = 0.3
	label.Parent = gui
	gui.Parent = part
	mission.MarkerGui = gui
end

local function endMission(mission, player: Player?, silent: boolean?)
	if mission.Done then
		return
	end
	mission.Done = true
	active[mission.Id] = nil
	spotBusy[mission.Spot] = nil
	if mission.Value then
		mission.Value:Destroy()
	end
	if mission.MarkerGui then
		mission.MarkerGui:Destroy()
	end
	if mission.Handle then
		-- (silent: se retira sin fallar, p. ej. al acabar la noche o si sobran tareas)
		local ok, err = pcall(mission.Handle.Cleanup, player ~= nil, silent == true)
		if not ok then
			warn("[MissionService] Error limpiando", mission.Type, err)
		end
	end

	if player then
		local reward = math.floor(mission.Reward * rewardMultiplier)
		teamEarnings += reward
		doneCount += 1
		GameState.Folder:SetAttribute("MissionsDone", doneCount)
		SfxService.PlayForAll("MissionDone")
		DataService.Update(player, function(d)
			d.Lifetime.MissionsCompleted += 1
		end)
		notifyAll(
			string.format(
				"%s completó: %s (+%s para el equipo)  ·  %d/%d",
				player.DisplayName,
				mission.DisplayName,
				Util.formatMoney(reward),
				math.min(doneCount, goal),
				goal
			),
			"good"
		)
		MissionService.Completed:Fire(mission, player)
	elseif not silent then
		-- Aviso concreto: cuanto se aceleran DE VERDAD los enemigos (con el tope de
		-- Config.EnemySpeed) y el efecto propio. Primero se dispara Failed: EnemyService
		-- recalcula la velocidad al momento y deja FailSpeedBonus / EnemySpeedCapped.
		failedCount += 1
		local folder = GameState.Folder
		local before = folder:GetAttribute("FailSpeedBonus") or 0
		MissionService.Failed:Fire(mission)
		local after = folder:GetAttribute("FailSpeedBonus") or 0
		local added = math.floor((after - before) * 100 + 0.5)
		local total = math.floor(after * 100 + 0.5)
		local speedText
		if added >= 1 and folder:GetAttribute("EnemySpeedCapped") == true then
			speedText = string.format("Los enemigos van un %d %% más rápido y ya están a su velocidad máxima (total esta noche: +%d %%).", added, total)
		elseif added >= 1 then
			speedText = string.format("Los enemigos van un %d %% más rápido (total esta noche: +%d %%).", added, total)
		elseif folder:GetAttribute("EnemySpeedCapped") == true then
			speedText = "Los enemigos ya van a su velocidad máxima."
		else
			speedText = "Los enemigos se impacientan."
		end
		local text = string.format("Tarea fallida: %s. %s", mission.DisplayName, speedText)
		local extra = Config.MissionFailEffects and Config.MissionFailEffects[mission.Type]
		if extra then
			text ..= " " .. extra
		end
		notifyAll(text, "bad")
	end
end

local function startMission(missionType: string, spot: BasePart)
	local def = Config.Missions[missionType]
	idCounter += 1

	local mission = {
		Id = "M" .. idCounter,
		Type = missionType,
		DisplayName = def.DisplayName,
		Zone = zoneForSpot(spot),
		Spot = spot,
		ExpiresAt = Workspace:GetServerTimeNow() + def.TimeLimit,
		Reward = math.floor(def.Reward * (1 + Config.MissionSpawn.RewardPerNight * (currentNight - 1))),
		Done = false,
	}
	spotBusy[spot] = true
	active[mission.Id] = mission

	local value = Instance.new("Configuration")
	value.Name = mission.Id
	value:SetAttribute("Type", missionType)
	value:SetAttribute("DisplayName", mission.DisplayName)
	value:SetAttribute("Zone", mission.Zone)
	value:SetAttribute("ExpiresAt", mission.ExpiresAt)
	value:SetAttribute("Reward", mission.Reward)
	value.Parent = GameState.Missions
	mission.Value = value

	local function complete(player: Player): boolean
		if not running or mission.Done then
			return false
		end
		if player:GetAttribute("Alive") ~= true then
			return false
		end
		endMission(mission, player)
		return true
	end

	local ok, handle = pcall(handlers[missionType].Begin, mission, complete)
	if not ok then
		warn("[MissionService] Error iniciando", missionType, handle)
		endMission(mission, nil, true)
		return
	end
	mission.Handle = handle
	if handle.Marker then
		addMarker(mission, handle.Marker)
	end
	-- (Sin aviso de "Nueva tarea": se ve en la lista de la derecha y con su marca)
end

local function countActive(): number
	local n = 0
	for _ in active do
		n += 1
	end
	return n
end

-- Posiciones de los jugadores vivos (para sacar las tareas cerca de alguien).
local function alivePositions(): { Vector3 }
	local list = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if player:GetAttribute("Alive") == true and root and humanoid and humanoid.Health > 0 then
			table.insert(list, root.Position)
		end
	end
	return list
end

-- Elige un punto: los que estan a NearDistance o menos de algun jugador vivo pesan 1, los
-- demas FarWeight (Config.MissionSpawn). Otra planta suma FloorPenalty a la distancia.
local function pickSpot(spots: { BasePart }): BasePart
	local s = Config.MissionSpawn
	local positions = alivePositions()
	if #positions == 0 or #spots == 1 then
		return spots[rng:NextInteger(1, #spots)]
	end
	local total = 0
	local weights = table.create(#spots, 0)
	for i, spot in spots do
		local best = math.huge
		local floor = Config.getFloor(spot.Position.Y)
		for _, pos in positions do
			local flat = Vector3.new(spot.Position.X - pos.X, 0, spot.Position.Z - pos.Z).Magnitude
			local d = flat + (if Config.getFloor(pos.Y) ~= floor then s.FloorPenalty else 0)
			best = math.min(best, d)
		end
		local w = if best <= s.NearDistance then 1 else s.FarWeight
		weights[i] = w
		total += w
	end
	local roll = rng:NextNumber() * total
	local chosen = #spots
	for i, w in weights do
		roll -= w
		if roll <= 0 then
			chosen = i
			break
		end
	end
	if RunService:IsStudio() then
		local near = 0
		for _, w in weights do
			if w == 1 then
				near += 1
			end
		end
		print(string.format("[Tareas] punto %s (%s) · %d de %d puntos libres cerca de alguien",
			if weights[chosen] == 1 then "CERCA" else "lejos", zoneForSpot(spots[chosen]), near, #spots))
	end
	return spots[chosen]
end

local function trySpawn(): boolean
	local weights = {}
	for missionType in handlers do
		local def = Config.Missions[missionType]
		if def and #getFreeSpots(missionType) > 0 then
			weights[missionType] = def.Weight
		end
	end
	local missionType = Util.weightedRandom(weights, rng)
	if not missionType then
		return false
	end
	startMission(missionType, pickSpot(getFreeSpots(missionType)))
	return true
end

-- Cuantas tareas debe haber en la lista ahora: las visibles (3-4), sin pasar de las que
-- faltan para la cuota.
local function wantedActive(): number
	return math.max(0, math.min(Config.getVisibleMissions(teamSize), goal - doneCount))
end

-- Si sobran tareas (p. ej. solo faltan 2 y hay 4), retira las que nadie ha empezado,
-- las mas nuevas primero. Sin penalizacion.
local function trimExtra()
	local extra = countActive() - wantedActive()
	if extra <= 0 then
		return
	end
	local list = {}
	for _, mission in active do
		local progress = mission.Value and mission.Value:GetAttribute("Progress")
		local started = type(progress) == "string" and string.sub(progress, 1, 2) ~= "0/"
		if not started and not mission.Carried then
			table.insert(list, mission)
		end
	end
	table.sort(list, function(a, b)
		return a.ExpiresAt > b.ExpiresAt
	end)
	for i = 1, math.min(extra, #list) do
		endMission(list[i], nil, true)
	end
end

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------

-- players = tamano del equipo esta noche (para la cuota y las misiones simultaneas)
-- goalMultiplier: noches de jefe (Config.Bosses.GoalMultiplier), al menos 1 tarea.
function MissionService.StartNight(night: number, players: number?, goalMultiplier: number?)
	currentNight = night
	teamSize = math.max(players or 1, 1)
	goal = math.max(1, math.ceil(Config.getMissionGoal(night, teamSize) * (goalMultiplier or 1)))
	doneCount = 0
	failedCount = 0
	GameState.Folder:SetAttribute("MissionGoal", goal)
	GameState.Folder:SetAttribute("MissionsDone", 0)
	running = true
	runToken += 1
	local token = runToken

	task.spawn(function()
		local nextSpawn = os.clock() + Config.MissionSpawn.FirstDelay
		while running and runToken == token do
			local now = Workspace:GetServerTimeNow()
			for _, mission in active do
				if now >= mission.ExpiresAt then
					endMission(mission, nil)
				end
			end
			-- La lista siempre con las mismas tareas: rellenar una a una al completar o fallar
			trimExtra()
			if os.clock() >= nextSpawn and countActive() < wantedActive() then
				trySpawn()
				nextSpawn = os.clock() + Config.MissionSpawn.RefillInterval
			end
			task.wait(0.5)
		end
	end)
end

-- Al terminar la noche: las misiones pendientes se retiran sin penalizacion.
function MissionService.StopNight()
	running = false
	for _, mission in active do
		endMission(mission, nil, true)
	end
	for handle in eventMissions do
		handle.Cancel()
	end
	MissionService.SetRewardMultiplier(1)
end

-- Evento Hora de oro: las tareas pagan x multiplier (el HUD lo muestra).
function MissionService.SetRewardMultiplier(multiplier: number)
	rewardMultiplier = multiplier
	GameState.Folder:SetAttribute("RewardMultiplier", if multiplier ~= 1 then multiplier else nil)
end

-- Un punto libre de un tipo de mision (para las misiones de evento: generadores,
-- monitores, paneles de alarma). floor: solo de esa planta, si la hay. near: el mas
-- cercano a ese punto (si no, uno al azar). exclude: puntos que no valen (p. ej. el
-- generador del apagon anterior de Luni).
function MissionService.GetFreeSpot(missionType: string, floor: number?, near: Vector3?, exclude: { [Instance]: boolean }?): BasePart?
	local list = {}
	for _, inst in CollectionService:GetTagged(Tags.MissionSpot) do
		if
			inst:IsA("BasePart")
			and inst:GetAttribute("MissionType") == missionType
			and not spotBusy[inst]
			and not (exclude and exclude[inst])
		then
			if not floor or Config.getFloor(inst.Position.Y) == floor then
				table.insert(list, inst)
			end
		end
	end
	if #list == 0 then
		return nil
	end
	if near then
		table.sort(list, function(a, b)
			return (a.Position - near).Magnitude < (b.Position - near).Magnitude
		end)
		return list[1]
	end
	return list[rng:NextInteger(1, #list)]
end

----------------------------------------------------------------------
-- Misiones de evento (EventDirector)
----------------------------------------------------------------------
-- No cuentan para la cuota, no pagan y no avanzan el reloj. Se ven en la lista de
-- tareas con otro color (atributo Event). Si caducan, no hay penalizacion: el evento
-- decide (normalmente sigue activo y crea otra).
--
-- opts = {
--   DisplayName: string, Spot: BasePart, ActionText: string, ObjectText: string?,
--   HoldSeconds: number?, TimeLimit: number, RepairTask: boolean?,
--   OnComplete: (player) -> (), OnExpire: () -> ()?,
--   CanTrigger: (player) -> (boolean, string?)?,  -- p. ej. solo quien lleva el maletin
--   Silent: boolean?,  -- sin el aviso "X resolvio: ..."
--   MarkerText: string?, MaxDistance: number?,
--   MarkerDistance: number?,  -- el marcador solo se ve a esta distancia (p. ej. radios del Gerente)
-- }
-- Devuelve { Cancel: () -> () }.
function MissionService.StartEventMission(opts)
	eventCounter += 1
	local spot: BasePart = opts.Spot
	local done = false
	local handle = {}
	spotBusy[spot] = true

	local value = Instance.new("Configuration")
	value.Name = "E" .. eventCounter
	value:SetAttribute("Event", true)
	value:SetAttribute("Type", "Event")
	value:SetAttribute("DisplayName", opts.DisplayName)
	value:SetAttribute("Zone", zoneForSpot(spot))
	value:SetAttribute("ExpiresAt", Workspace:GetServerTimeNow() + opts.TimeLimit)
	value:SetAttribute("Reward", 0)
	value.Parent = GameState.Missions

	local MissionsCommon = require(MissionsFolder.Common)
	local prompt = MissionsCommon.makePrompt(spot, opts.ActionText, opts.ObjectText, opts.HoldSeconds)
	if opts.RepairTask then
		prompt:SetAttribute("RepairTask", true)
	end
	if opts.MaxDistance then
		prompt.MaxActivationDistance = opts.MaxDistance
	end
	local marker = MissionsCommon.makeMarker(spot, opts.MarkerText or "!", Color3.fromRGB(190, 120, 255))
	if opts.MarkerDistance then
		marker.MaxDistance = opts.MarkerDistance
	end

	local function finish()
		if done then
			return false
		end
		done = true
		eventMissions[handle] = nil
		spotBusy[spot] = nil
		value:Destroy()
		prompt:Destroy()
		marker:Destroy()
		return true
	end
	handle.Cancel = finish

	prompt.Triggered:Connect(function(player: Player)
		if done or player:GetAttribute("Alive") ~= true then
			return
		end
		if opts.CanTrigger then
			local ok, reason = opts.CanTrigger(player)
			if not ok then
				if reason then
					Remotes.event("Notify"):FireClient(player, reason, "info")
				end
				return
			end
		end
		finish()
		if not opts.Silent then
			notifyAll(string.format("%s resolvió: %s", player.DisplayName, opts.DisplayName), "good")
		end
		task.spawn(opts.OnComplete, player)
	end)

	eventMissions[handle] = true
	task.delay(opts.TimeLimit, function()
		if finish() and opts.OnExpire then
			opts.OnExpire()
		end
	end)
	return handle
end

-- Al empezar la preparacion: quitar restos (charcos, etc.) de la noche anterior.
function MissionService.ResetNight()
	for _, handler in handlers do
		if handler.ResetNight then
			handler.ResetNight()
		end
	end
	teamEarnings = 0
	doneCount = 0
end

-- (completadas, cuota) de la noche actual.
function MissionService.GetProgress(): (number, number)
	return doneCount, goal
end

-- Suma al fondo comun de la noche (p. ej. matar enemigos, EnemyService.Kill).
function MissionService.AddTeamEarnings(amount: number)
	teamEarnings += math.max(0, math.floor(amount))
end

-- Devuelve el fondo comun de la noche y lo pone a 0.
function MissionService.TakeTeamEarnings(): number
	local amount = teamEarnings
	teamEarnings = 0
	return amount
end

function MissionService.Start()
	GameState.Folder:SetAttribute("MissionGoal", 0)
	GameState.Folder:SetAttribute("MissionsDone", 0)
end

return MissionService
