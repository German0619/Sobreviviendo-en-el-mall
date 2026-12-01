--!strict
-- InviteService (lobby y mall): premio por invitar amigos (Config.Invites, 2026-11-30).
--
-- 1. Lobby: quien entra por una invitacion (Player:GetJoinData().ReferredByPlayerId, o el
--    LaunchData que pone client/InvitePrompt) y aun no ha sobrevivido ninguna noche queda
--    apuntado como invitado: data.InvitedBy = UserId de quien le invito.
-- 2. Mall: al sobrevivir su primera noche (NightManager -> OnNightSurvived) cobra
--    Config.Invites.Diamonds y se apunta el premio para quien le invito:
--      - si esta en este servidor, se le da al momento;
--      - si no, va a un DataStore (Config.Invites.Store, clave = UserId) y lo cobra al
--        entrar en cualquier servidor (o en el siguiente repaso, cada 5 minutos).
-- 3. Cada jugador cobra como mucho MaxRewarded amigos (data.Invites); con 3, el titulo
--    Reclutador (Config.Titles).
-- En Studio no se toca el DataStore de premios pendientes (solo se imprime).
-- Config.Debug.StudioInvitedBy: en Studio entras como invitado por ese UserId.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local Place = require(Shared.Place)

local DataService = require(script.Parent.DataService)

local InviteService = {}

local IS_STUDIO = RunService:IsStudio()
local C = Config.Invites

local store: DataStore? = nil
if not IS_STUDIO then
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(C.Store)
	end)
	store = if ok then result else nil
end

local function notify(player: Player, message: string, kind: string?)
	Remotes.event("Notify"):FireClient(player, message, kind or "info")
end

local function debugPrint(text: string)
	if IS_STUDIO then
		print("[Invitar] " .. text)
	end
end

-- Quien invito a este jugador (0 = nadie)
local function referrerOf(player: Player): number
	if IS_STUDIO and type(Config.Debug.StudioInvitedBy) == "number" then
		return Config.Debug.StudioInvitedBy
	end
	local ok, joinData = pcall(function()
		return player:GetJoinData()
	end)
	if not ok or type(joinData) ~= "table" then
		return 0
	end
	local referrer = tonumber(joinData.ReferredByPlayerId) or tonumber(joinData.LaunchData) or 0
	return if referrer and referrer > 0 and referrer ~= player.UserId then math.floor(referrer) else 0
end

-- Premio para quien invito por un amigo (si no lo cobro ya y no paso del maximo)
local function grantInviter(inviter: Player, inviteeId: number, inviteeName: string?)
	local data = DataService.GetData(inviter)
	if not data then
		return false
	end
	local key = tostring(inviteeId)
	if data.Invites.Rewarded[key] or data.Invites.Count >= C.MaxRewarded then
		return true -- (ya cobrado o sin hueco: se da por gestionado)
	end
	DataService.Update(inviter, function(d)
		d.Invites.Rewarded[key] = true
		d.Invites.Count += 1
	end)
	DataService.AddDiamonds(inviter, C.Diamonds, false)
	DataService.Save(inviter)
	notify(
		inviter,
		string.format("👥 %s sobrevivió su primera noche: +%d 💎 por invitarle (%d/%d).", inviteeName or "Tu amigo", C.Diamonds, data.Invites.Count, C.MaxRewarded),
		"good"
	)
	debugPrint(string.format("%s cobra por invitar a %d", inviter.Name, inviteeId))
	return true
end

-- Recoge los premios pendientes del DataStore (amigos que sobrevivieron estando el fuera)
local function claimPending(player: Player)
	if not store or not DataService.GetData(player) then
		return
	end
	local pending: { number } = {}
	local ok, err = pcall(function()
		(store :: DataStore):UpdateAsync(tostring(player.UserId), function(old)
			pending = if type(old) == "table" then old else {}
			if #pending == 0 then
				return nil
			end
			return {} -- se vacia: los premios se dan ahora
		end)
	end)
	if not ok then
		warn("[InviteService] No se pudieron leer los premios pendientes:", err)
		return
	end
	for _, inviteeId in pending do
		if type(inviteeId) == "number" then
			grantInviter(player, inviteeId, nil)
		end
	end
end

-- Apunta el premio para quien invito, que no esta en este servidor
local function queueForInviter(inviterId: number, inviteeId: number)
	if not store then
		debugPrint(string.format("(Studio) premio pendiente para %d por %d: no se guarda", inviterId, inviteeId))
		return
	end
	local ok, err = pcall(function()
		(store :: DataStore):UpdateAsync(tostring(inviterId), function(old)
			local list = if type(old) == "table" then old else {}
			if table.find(list, inviteeId) or #list >= C.MaxRewarded then
				return nil
			end
			table.insert(list, inviteeId)
			return list
		end)
	end)
	if not ok then
		warn("[InviteService] No se pudo apuntar el premio de invitacion:", err)
	end
end

-- NightManager: el jugador acaba de sobrevivir una noche.
function InviteService.OnNightSurvived(player: Player)
	local data = DataService.GetData(player)
	if not data or data.InvitedBy == 0 or data.InviteRewarded then
		return
	end
	local inviterId = data.InvitedBy
	DataService.Update(player, function(d)
		d.InviteRewarded = true
	end)
	DataService.AddDiamonds(player, C.Diamonds, false)
	notify(player, string.format("👥 ¡Primera noche superada! +%d 💎 por venir invitado por un amigo.", C.Diamonds), "good")
	debugPrint(string.format("%s cobra por venir invitado por %d", player.Name, inviterId))

	local inviter = Players:GetPlayerByUserId(inviterId)
	if inviter then
		grantInviter(inviter, player.UserId, player.DisplayName)
	else
		task.spawn(queueForInviter, inviterId, player.UserId)
	end
end

function InviteService.Start()
	DataService.ProfileLoaded:Connect(function(player: Player, data)
		-- Apuntar como invitado (solo jugadores que aun no han sobrevivido ninguna noche)
		-- (en Studio tambien en el mall: alli los datos no pasan del lobby)
		-- (y en Studio aunque tu cuenta ya haya jugado, para poder probarlo)
		if (Place.IsLobby or IS_STUDIO) and data.InvitedBy == 0 and (data.Lifetime.NightsSurvived == 0 or IS_STUDIO) then
			local referrer = referrerOf(player)
			if referrer > 0 then
				DataService.Update(player, function(d)
					d.InvitedBy = referrer
				end)
				notify(
					player,
					string.format("👥 Vienes invitado por un amigo: si sobrevives tu primera noche, los dos ganan %d 💎.", C.Diamonds),
					"good"
				)
				debugPrint(string.format("%s viene invitado por %d", player.Name, referrer))
			end
		end
		task.spawn(claimPending, player)
	end)

	-- Repaso cada 5 minutos (premios de amigos que juegan en otro servidor ahora mismo)
	task.spawn(function()
		while true do
			task.wait(300)
			for _, player in Players:GetPlayers() do
				task.spawn(claimPending, player)
			end
		end
	end)
end

return InviteService
