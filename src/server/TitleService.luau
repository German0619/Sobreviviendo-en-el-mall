--!strict
-- TitleService (lobby y mall): titulos equipables (Config.Titles, 2026-11-30).
--
-- * Los desbloqueados y el equipado los publica DataService en atributos del Player:
--   TitlesUnlocked ("Veteran,Archivist"), TitleId y Title (el texto).
-- * Equipar (lobby, LOGROS > TITULOS): RequestEquipTitle(id o "" para quitarlo).
-- * Mall: el titulo sale sobre la cabeza (encima del nombre de Roblox). En el lobby lo
--   pinta la placa de PlazaService y en el chat client/VipChat.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)
local Place = require(Shared.Place)

local DataService = require(script.Parent.DataService)

local TitleService = {}

local lastRequest: { [Player]: number } = {}

local function unlocked(player: Player, titleId: string): boolean
	local data = DataService.GetData(player)
	local title = Config.Titles.Entries[titleId]
	if data and title and RunService:IsStudio() and Config.Debug.StudioTitles == "All" then
		return true -- (prueba)
	end
	return data ~= nil and title ~= nil and Config.getTitleProgress(data, title) >= title.Goal
end

function TitleService.Equip(player: Player, titleId: any): (boolean, any)
	if type(titleId) ~= "string" then
		return false, "Título inválido."
	end
	if titleId ~= "" and not unlocked(player, titleId) then
		return false, "Aún no tienes ese título."
	end
	DataService.Update(player, function(d)
		d.EquippedTitle = titleId
	end)
	if titleId == "" then
		return true, "Título quitado."
	end
	return true, Lang.msg("ret.titleEquipped", { name = Config.Titles.Entries[titleId].Text })
end

-- Mall: etiqueta con el titulo sobre la cabeza (por encima del nombre de Roblox)
local function titleTag(player: Player, character: Model)
	local head = character:WaitForChild("Head", 10)
	if not head then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "TitleTag"
	bb.Size = UDim2.fromScale(4.5, 0.55)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 3.1, 0)
	bb.MaxDistance = 45
	bb.LightInfluence = 0
	bb.Adornee = head
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Config.Titles.Color
	label.TextStrokeTransparency = 0.4
	label.Parent = bb
	local function refresh()
		local text = player:GetAttribute("Title")
		label.Text = if type(text) == "string" and text ~= "" then "« " .. text .. " »" else ""
		bb.Enabled = label.Text ~= ""
	end
	refresh()
	local conn = player:GetAttributeChangedSignal("Title"):Connect(refresh)
	bb.Destroying:Connect(function()
		conn:Disconnect()
	end)
	bb.Parent = character
end

function TitleService.Start()
	Remotes.func("RequestEquipTitle").OnServerInvoke = function(player: Player, titleId: any)
		local now = os.clock()
		if lastRequest[player] and now - lastRequest[player] < 0.4 then
			return false, "Espera un momento."
		end
		lastRequest[player] = now
		return TitleService.Equip(player, titleId)
	end

	if not Place.IsLobby then
		local function setup(player: Player)
			player.CharacterAdded:Connect(function(character)
				titleTag(player, character)
			end)
			if player.Character then
				task.spawn(titleTag, player, player.Character)
			end
		end
		for _, player in Players:GetPlayers() do
			setup(player)
		end
		Players.PlayerAdded:Connect(setup)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastRequest[player] = nil
	end)
end

return TitleService
