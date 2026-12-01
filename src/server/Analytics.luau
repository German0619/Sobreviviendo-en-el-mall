--!strict
-- Analytics (lobby y mall): eventos para el panel de Analiticas del Creator Dashboard
-- (AnalyticsService, 2026-11-30). Solo cuentan en el juego PUBLICADO: en Studio Roblox
-- los descarta, asi que aqui solo se imprime "[Analytics] ..." para comprobarlos.
--
-- 1. Embudo de entrada (onboarding, una vez por jugador). Solo para jugadores NUEVOS:
--    el paso 1 se registra al cargar el perfil en el lobby si nunca ha sobrevivido una
--    noche, y desde entonces data.OnboardingTracked = true (los veteranos no lo ensucian).
--      1 Entró al juego        (lobby: perfil cargado)
--      2 Entró en una sala     (lobby: LobbyService.setParty)
--      3 Empezó una noche      (mall: NightManager, al empezar la noche)
--      4 Primera tarea         (mall: MissionService.Completed)
--      5-7 Sobrevivió la noche 1 / 3 / 5 (mall: NightManager.payout)
-- 2. Eventos propios (Custom):
--      NightEnd     al acabar cada noche, por participante: Resultado, Noche, Equipo
--      PlayerDowned al caer en la noche: Causa (entidad que dio el ultimo golpe), Noche
--      TutorialSkipped al saltar la primera noche guiada: Paso

local AnalyticsService = game:GetService("AnalyticsService")
local RunService = game:GetService("RunService")

local DataService = require(script.Parent.DataService)

local Analytics = {}

local IS_STUDIO = RunService:IsStudio()

local ONBOARDING_STEPS = {
	[1] = "Entró al juego",
	[2] = "Entró en una sala",
	[3] = "Empezó una noche",
	[4] = "Primera tarea",
	[5] = "Sobrevivió la noche 1",
	[6] = "Sobrevivió la noche 3",
	[7] = "Sobrevivió la noche 5",
}
Analytics.Step = {
	Joined = 1,
	JoinedRoom = 2,
	NightStarted = 3,
	FirstTask = 4,
	Night1 = 5,
	Night3 = 6,
	Night5 = 7,
}

local F1 = Enum.AnalyticsCustomFieldKeys.CustomField01.Name
local F2 = Enum.AnalyticsCustomFieldKeys.CustomField02.Name
local F3 = Enum.AnalyticsCustomFieldKeys.CustomField03.Name

local function debugPrint(text: string)
	if IS_STUDIO then
		print("[Analytics] " .. text)
	end
end

-- Noches altas agrupadas para no gastar combinaciones de campos
local function nightBucket(night: number): string
	if night <= 15 then
		return tostring(night)
	elseif night <= 24 then
		return "16-24"
	end
	return "25+"
end

local function safe(fn: () -> ())
	local ok, err = pcall(fn)
	if not ok then
		warn("[Analytics] " .. tostring(err))
	end
end

-- Paso del embudo de entrada. El 1 solo para quien nunca ha sobrevivido una noche;
-- los demas solo si su paso 1 se registro (data.OnboardingTracked).
function Analytics.Onboarding(player: Player, step: number)
	local name = ONBOARDING_STEPS[step]
	local data = DataService.GetData(player)
	if not name or not data then
		return
	end
	if step == Analytics.Step.Joined then
		if data.OnboardingTracked or data.Lifetime.NightsSurvived > 0 then
			return
		end
		DataService.Update(player, function(d)
			d.OnboardingTracked = true
		end)
	elseif not data.OnboardingTracked then
		return
	end
	debugPrint(string.format("%s: embudo paso %d (%s)", player.Name, step, name))
	safe(function()
		AnalyticsService:LogOnboardingFunnelStepEvent(player, step, name)
	end)
end

-- Fin de una noche para un participante.
function Analytics.NightEnd(player: Player, night: number, won: boolean, teamSize: number)
	local result = if won then "Ganada" else "Perdida"
	debugPrint(string.format("%s: NightEnd %s noche %d equipo %d", player.Name, result, night, teamSize))
	safe(function()
		AnalyticsService:LogCustomEvent(player, "NightEnd", 1, {
			[F1] = "Resultado - " .. result,
			[F2] = "Noche - " .. nightBucket(night),
			[F3] = "Equipo - " .. tostring(teamSize),
		})
	end)
end

-- Un jugador cae durante la noche. cause = entidad del ultimo golpe ("Mannequin", "Claw"...)
function Analytics.PlayerDowned(player: Player, night: number, cause: string)
	debugPrint(string.format("%s: PlayerDowned por %s (noche %d)", player.Name, cause, night))
	safe(function()
		AnalyticsService:LogCustomEvent(player, "PlayerDowned", 1, {
			[F1] = "Causa - " .. cause,
			[F2] = "Noche - " .. nightBucket(night),
		})
	end)
end

-- Salto la primera noche guiada en el paso stepId.
function Analytics.TutorialSkipped(player: Player, stepId: string)
	debugPrint(string.format("%s: TutorialSkipped en %s", player.Name, stepId))
	safe(function()
		AnalyticsService:LogCustomEvent(player, "TutorialSkipped", 1, {
			[F1] = "Paso - " .. stepId,
		})
	end)
end

function Analytics.Start()
	-- Paso 1 del embudo: al cargar el perfil en el lobby (el place de inicio)
	local Place = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Place"))
	if Place.IsLobby then
		DataService.ProfileLoaded:Connect(function(player: Player)
			Analytics.Onboarding(player, Analytics.Step.Joined)
		end)
	end
end

return Analytics
