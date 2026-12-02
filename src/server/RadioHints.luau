--!strict
-- RadioHints (mall): pistas cripticas por radio (Config.RadioHints, 2026-11-30).
--
-- La primera vez en la partida que aparece una entidad que un jugador aun NO tiene en su
-- bestiario, "Seguridad" le dice por radio una frase que insinua la contramedida sin
-- nombrarla. Una vez por jugador y entidad en este servidor (una partida). Si salen varias
-- a la vez, las pistas van en cola separadas Config.RadioHints.Gap segundos.
--
-- La llaman EnemyService (al aparecer un enemigo) y ClawService (al empezar una noche en
-- que La Garra ya puede actuar).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)

local DataService = require(script.Parent.DataService)

local RadioHints = {}

local hinted: { [number]: { [string]: boolean } } = {} -- [UserId][entidad] = ya se le dio
local nextFree: { [number]: number } = {} -- [UserId] = os.clock() a partir del que puede oir otra

local function hintPlayer(player: Player, entityId: string, line: string)
	local data = DataService.GetData(player)
	if not data or (data.Bestiary and data.Bestiary[entityId]) then
		return -- ya la conoce
	end
	local given = hinted[player.UserId]
	if not given then
		given = {}
		hinted[player.UserId] = given
	end
	if given[entityId] then
		return
	end
	given[entityId] = true

	local cfg = Config.RadioHints
	local now = os.clock()
	local at = math.max(now + cfg.Delay, nextFree[player.UserId] or 0)
	nextFree[player.UserId] = at + cfg.Gap
	task.delay(at - now, function()
		if not player.Parent then
			return
		end
		-- Si la descubrio mientras tanto, ya no hace falta
		local d = DataService.GetData(player)
		if d and d.Bestiary and d.Bestiary[entityId] then
			return
		end
		Remotes.event("Notify"):FireClient(player, Lang.msg("radio.line", { speaker = Lang.msg("radio.speaker"), line = line }), "radio")
		if RunService:IsStudio() then
			print(string.format("[Radio] %s oye la pista de: %s", player.Name, entityId))
		end
	end)
end

-- Una entidad acaba de aparecer (o ya puede actuar). Pista a quien no la conozca.
function RadioHints.EntityAppeared(entityId: string)
	local line = Config.RadioHints.Lines[entityId]
	if not line then
		return
	end
	for _, player in Players:GetPlayers() do
		hintPlayer(player, entityId, line)
	end
end

function RadioHints.Start()
	Players.PlayerRemoving:Connect(function(player)
		hinted[player.UserId] = nil
		nextFree[player.UserId] = nil
	end)
end

return RadioHints
