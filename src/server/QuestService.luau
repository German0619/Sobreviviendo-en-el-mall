--!strict
-- QuestService (lobby y mall): encargos diarios y semanales (Config.Quests, 2026-11-30).
--
-- * Cada dia UTC se sortean Config.Quests.DailyCount diarios y cada semana (lunes UTC)
--   WeeklyCount semanales, por jugador (semilla = jugador + dia/semana: salen los mismos
--   en cualquier servidor). Lo pendiente de ayer se pierde.
-- * Avanzan en el mall: QuestService.Add(player, stat, n) y SetMax (ReachNight), que
--   llaman NightManager, MissionService (via señal), EnemyService, ReviveService,
--   DefenseService y BossService. Al completarse uno sale un aviso.
-- * Se reclaman en el panel ENCARGOS del lobby (RequestClaimQuest "D1".."D3", "W1".."W2"):
--   diamantes ganados jugando.
-- El cliente lee el atributo "Quests" del Player (JSON: { Day, Week, Daily, Weekly } con
-- Id, Progress, Claimed de cada uno).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)
local Place = require(Shared.Place)

local DataService = require(script.Parent.DataService)

local QuestService = {}

local lastRequest: { [Player]: number } = {}

local function today(): number
	return os.time() // 86400
end

-- Semanas que empiezan en lunes (el 1-1-1970 fue jueves)
local function thisWeek(): number
	return (today() + 3) // 7
end

local function sortedKeys(pool: { [string]: any }): { string }
	local keys = {}
	for id in pool do
		table.insert(keys, id)
	end
	table.sort(keys)
	return keys
end

local function draw(pool: { [string]: any }, count: number, seed: number)
	local keys = sortedKeys(pool)
	local rng = Random.new(seed)
	local slots = {}
	for _ = 1, math.min(count, #keys) do
		local id = table.remove(keys, rng:NextInteger(1, #keys))
		table.insert(slots, { Id = id, Progress = 0, Claimed = false })
	end
	return slots
end

local function publish(player: Player, data)
	player:SetAttribute("Quests", HttpService:JSONEncode(data.Quests))
end

-- Nuevos encargos si cambio el dia o la semana. true si cambio algo.
local function rollover(player: Player, data): boolean
	local quests = data.Quests
	local changed = false
	local day, week = today(), thisWeek()
	if quests.Day ~= day then
		quests.Day = day
		quests.Daily = draw(Config.Quests.Daily, Config.Quests.DailyCount, player.UserId * 1000 + day)
		changed = true
	end
	if quests.Week ~= week then
		quests.Week = week
		quests.Weekly = draw(Config.Quests.Weekly, Config.Quests.WeeklyCount, player.UserId * 7919 + week)
		changed = true
	end
	return changed
end

local function defOf(kind: string, id: string)
	return if kind == "Daily" then Config.Quests.Daily[id] else Config.Quests.Weekly[id]
end

-- Aplica fn(progreso, def) -> nuevo progreso a cada encargo de ese stat.
local function apply(player: Player, stat: string, fn: (number, any) -> number)
	local data = DataService.GetData(player)
	if not data then
		return
	end
	local finished = {}
	DataService.Update(player, function(d)
		rollover(player, d)
		for _, kind in { "Daily", "Weekly" } do
			for _, slot in (d.Quests :: any)[kind] do
				local def = defOf(kind, slot.Id)
				if def and def.Stat == stat and not slot.Claimed and slot.Progress < def.Goal then
					slot.Progress = math.min(def.Goal, fn(slot.Progress, def))
					if slot.Progress >= def.Goal then
						table.insert(finished, def.Text)
					end
				end
			end
		end
	end)
	publish(player, DataService.GetData(player))
	for _, text in finished do
		local where = Lang.msg(if Place.IsLobby then "quest.where.lobby" else "quest.where.mall")
		Remotes.event("Notify"):FireClient(player, Lang.msg("quest.done", { text = text, where = where }), "good")
		if RunService:IsStudio() then
			print(string.format("[Encargos] %s completa: %s", player.Name, text))
		end
	end
end

-- Suma n al stat (tareas, noches, muertes de enemigos...).
function QuestService.Add(player: Player, stat: string, amount: number?)
	apply(player, stat, function(progress)
		return progress + (amount or 1)
	end)
end

-- El stat es un maximo (ReachNight: noche sobrevivida en una partida).
function QuestService.SetMax(player: Player, stat: string, value: number)
	apply(player, stat, function(progress)
		return math.max(progress, value)
	end)
end

function QuestService.Claim(player: Player, key: any): (boolean, any)
	local data = DataService.GetData(player)
	if not data or type(key) ~= "string" then
		return false, "Encargo inválido."
	end
	local kind = if string.sub(key, 1, 1) == "D" then "Daily" elseif string.sub(key, 1, 1) == "W" then "Weekly" else nil
	local index = tonumber(string.sub(key, 2))
	if not kind or not index then
		return false, "Encargo inválido."
	end
	if rollover(player, data) then
		publish(player, data)
		return false, "Los encargos se renovaron. Mira los nuevos."
	end
	local slot = (data.Quests :: any)[kind][index]
	local def = slot and defOf(kind, slot.Id)
	if not slot or not def then
		return false, "Encargo inválido."
	end
	if slot.Claimed then
		return false, "Ya lo reclamaste."
	end
	if slot.Progress < def.Goal then
		return false, "Aún no lo completas."
	end
	DataService.Update(player, function(d)
		(d.Quests :: any)[kind][index].Claimed = true
	end)
	publish(player, DataService.GetData(player))
	DataService.AddDiamonds(player, def.Diamonds, false)
	DataService.Save(player)
	return true, Lang.msg("ret.diamondsFor", { n = def.Diamonds, name = def.Text })
end

function QuestService.Start()
	DataService.ProfileLoaded:Connect(function(player: Player, data)
		if rollover(player, data) then
			DataService.Update(player, function() end)
		end
		-- Prueba en el lobby de Studio: todos completados para reclamarlos
		if Place.IsLobby and RunService:IsStudio() and Config.Debug.StudioQuestsComplete then
			for _, kind in { "Daily", "Weekly" } do
				for _, slot in (data.Quests :: any)[kind] do
					local def = defOf(kind, slot.Id)
					if def then
						slot.Progress = def.Goal
					end
				end
			end
		end
		publish(player, data)
	end)

	if Place.IsLobby then
		Remotes.func("RequestClaimQuest").OnServerInvoke = function(player: Player, key: any)
			local now = os.clock()
			if lastRequest[player] and now - lastRequest[player] < 0.5 then
				return false, "Espera un momento."
			end
			lastRequest[player] = now
			return QuestService.Claim(player, key)
		end
	end

	-- Cambio de dia o de semana con la partida abierta
	task.spawn(function()
		while true do
			task.wait(60)
			for _, player in Players:GetPlayers() do
				local data = DataService.GetData(player)
				if data and rollover(player, data) then
					DataService.Update(player, function() end)
					publish(player, data)
				end
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
	end)
end

return QuestService
