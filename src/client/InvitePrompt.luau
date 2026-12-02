-- InvitePrompt (solo en el lobby): boton 👥 INVITAR del lateral (LobbyHUD -> LobbyPanels
-- "Invite"). Abre la invitacion nativa de Roblox (SocialService) con tu UserId como
-- LaunchData; si el amigo entra por ella y sobrevive su primera noche, los dos ganan
-- Config.Invites.Diamonds (server/InviteService).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local Lang = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Lang)
local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local LobbyPanels = require(script.Parent.LobbyPanels)

local player = Players.LocalPlayer

local InvitePrompt = {}

local busy = false

function InvitePrompt.Open()
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		local okCheck, canSend = pcall(function()
			return SocialService:CanSendGameInviteAsync(player)
		end)
		if not okCheck or not canSend then
			busy = false
			LobbyPanels.notify(Lang.tr("Invitar"), Lang.tr("Ahora no puedes enviar invitaciones (en Studio no funcionan)."), 5)
			return
		end
		local options = Instance.new("ExperienceInviteOptions")
		options.PromptMessage = Lang.tr(Config.Invites.Message)
		options.LaunchData = tostring(player.UserId)
		local ok, err = pcall(function()
			SocialService:PromptGameInvite(player, options)
		end)
		busy = false
		if not ok then
			warn("[InvitePrompt]", err)
		end
	end)
end

function InvitePrompt.Start()
	LobbyPanels.register("Invite", InvitePrompt.Open)
	-- Recordatorio del premio la primera vez que lo ve
	local count = player:GetAttribute("InvitesCount") or 0
	if count == 0 then
		task.delay(25, function()
			LobbyPanels.notify(
				Lang.tr("Invita a tus amigos"),
				string.format(Lang.tr("Si un amigo entra con tu invitación (👥 INVITAR) y sobrevive su primera noche, los dos ganan %d 💎."), Config.Invites.Diamonds),
				8
			)
		end)
	end
end

return InvitePrompt
