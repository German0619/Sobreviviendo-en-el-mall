--!strict
-- NightRoles (mall): roles de la noche en la pantalla de victoria (Config.NightRoles,
-- 2026-11-30). Cuenta por jugador lo que hace durante la noche y, al ganarla, da cada
-- rol a quien mas destaca (empates: todos los empatados) con unos billetes de premio.
--   Worker      mas tareas completadas           (MissionService.Completed)
--   Reviver     mas compañeros revividos         (ReviveService.Revived)
--   Hunter      mas enemigos matados             (EnemyService.Killed)
--   Untouchable no cayo en toda la noche y es quien menos daño recibio
-- Solo con equipo de MinTeam o mas (Config.Debug.StudioRolesSolo: tambien solo, en Studio).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lang = require(Shared.Lang)
local Config = require(Shared.Config)
local GameState = require(Shared.GameState)

local MissionService = require(script.Parent.MissionService)
local EnemyService = require(script.Parent.EnemyService)
local ReviveService = require(script.Parent.ReviveService)

local NightRoles = {}

type Stats = { Tasks: number, Revives: number, Kills: number, Damage: number, Fell: boolean }
local stats: { [Player]: Stats } = {}

local function get(player: Player): Stats
	local s = stats[player]
	if not s then
		s = { Tasks = 0, Revives = 0, Kills = 0, Damage = 0, Fell = false }
		stats[player] = s
	end
	return s
end

local function isNight(): boolean
	return GameState.Folder:GetAttribute("Phase") == "Night"
end

-- Cayo esta noche (para el encargo "sobrevive sin caer").
function NightRoles.HasFallen(player: Player): boolean
	return get(player).Fell
end

-- Al empezar cada noche: todo a cero.
function NightRoles.ResetNight()
	table.clear(stats)
end

export type Role = { Id: string, Title: string, Names: { string }, UserIds: { number }, Detail: any }

-- Al ganar la noche: roles del equipo y premio de cada jugador ([Player] = billetes).
function NightRoles.Compute(team: { Player }): ({ Role }, { [Player]: number })
	local cfg = Config.NightRoles
	local minTeam = if RunService:IsStudio() and Config.Debug.StudioRolesSolo then 1 else cfg.MinTeam
	local roles: { Role } = {}
	local bonus: { [Player]: number } = {}
	if #team < minTeam then
		return roles, bonus
	end

	-- score(player) -> numero (mayor = mejor) o nil si no opta; detail(valor) -> texto
	local function award(id: string, score: (Player, Stats) -> number?, detail: (number) -> any)
		local best: number? = nil
		local winners: { Player } = {}
		for _, player in team do
			local value = score(player, get(player))
			if value ~= nil then
				if best == nil or value > best then
					best = value
					winners = { player }
				elseif value == best then
					table.insert(winners, player)
				end
			end
		end
		if best == nil or #winners == 0 then
			return
		end
		local def = cfg.Roles[id]
		local names, ids = {}, {}
		for _, player in winners do
			table.insert(names, player.DisplayName)
			table.insert(ids, player.UserId)
			bonus[player] = (bonus[player] or 0) + cfg.Reward
		end
		table.insert(roles, { Id = id, Title = def.Title, Names = names, UserIds = ids, Detail = detail(best) })
	end

	award("Worker", function(_, s)
		return if s.Tasks > 0 then s.Tasks else nil
	end, function(v)
		return Lang.msg(if v == 1 then "role.tasks.one" else "role.tasks.many", { n = v })
	end)
	award("Reviver", function(_, s)
		return if s.Revives > 0 then s.Revives else nil
	end, function(v)
		return Lang.msg(if v == 1 then "role.revives.one" else "role.revives.many", { n = v })
	end)
	award("Hunter", function(_, s)
		return if s.Kills > 0 then s.Kills else nil
	end, function(v)
		return Lang.msg(if v == 1 then "role.kills.one" else "role.kills.many", { n = v })
	end)
	award("Untouchable", function(_, s)
		-- (menos daño = mejor: se compara el negativo)
		return if s.Fell then nil else -math.floor(s.Damage)
	end, function(v)
		return if v == 0 then Lang.msg("role.damage.none") else Lang.msg("role.damage.some", { n = -v })
	end)

	if RunService:IsStudio() then
		for _, role in roles do
			print(string.format("[Roles] %s: %s (%s)", role.Id, table.concat(role.Names, ", "), Lang.tIn("es", role.Detail.Key, role.Detail.Args)))
		end
	end
	return roles, bonus
end

local function watchCharacter(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	if not humanoid then
		return
	end
	local last = humanoid.Health
	humanoid.HealthChanged:Connect(function(health)
		if health < last and isNight() then
			get(player).Damage += last - health
		end
		last = health
	end)
end

function NightRoles.Start()
	MissionService.Completed:Connect(function(_mission, player: Player?)
		if player then
			get(player).Tasks += 1
		end
	end)
	EnemyService.Killed:Connect(function(_enemyType: string, killer: Player?)
		if killer then
			get(killer).Kills += 1
		end
	end)
	ReviveService.Revived:Connect(function(player: Player, by: Player)
		if by ~= player then
			get(by).Revives += 1
		end
	end)
	ReviveService.Downed:Connect(function(player: Player)
		get(player).Fell = true
	end)

	local function setup(player: Player)
		player.CharacterAdded:Connect(function(character)
			watchCharacter(player, character)
		end)
		if player.Character then
			task.spawn(watchCharacter, player, player.Character)
		end
	end
	for _, player in Players:GetPlayers() do
		setup(player)
	end
	Players.PlayerAdded:Connect(setup)
	Players.PlayerRemoving:Connect(function(player)
		stats[player] = nil
	end)
end

return NightRoles
