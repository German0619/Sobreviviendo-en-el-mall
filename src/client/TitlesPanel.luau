-- TitlesPanel (solo en el lobby): LOGROS > TITULOS. Los titulos (Config.Titles) en una
-- lista: los desbloqueados se equipan (uno a la vez) y los demas dicen como conseguirlos.
-- Estado en atributos del Player (DataService): TitlesUnlocked y TitleId.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)
local NativeUI = require(script.Parent.NativeUI)
local LobbyPanels = require(script.Parent.LobbyPanels)

local COLORS = NativeUI.COLORS
local label, button, frame, corner, stroke = NativeUI.label, NativeUI.button, NativeUI.frame, NativeUI.corner, NativeUI.stroke

local TitlesPanel = {}

local player = Players.LocalPlayer
local T = Config.Titles

local window: Frame
local diamondsLabel: TextLabel
local statusLabel: TextLabel
local cards: { [string]: Frame } = {}
local busy = false

local function unlockedSet(): { [string]: boolean }
	local set = {}
	local raw = player:GetAttribute("TitlesUnlocked")
	if type(raw) == "string" and raw ~= "" then
		for _, id in string.split(raw, ",") do
			set[id] = true
		end
	end
	return set
end

local function setStatus(text: any, good: boolean?)
	statusLabel.Text = Lang.resolve(text)
	statusLabel.TextColor3 = if good == true then COLORS.Good elseif good == false then COLORS.Bad else COLORS.Dim
end

local function refresh()
	if not window then
		return
	end
	diamondsLabel.Text = string.format("💎 %d", player:GetAttribute("Diamonds") or 0)
	local unlocked = unlockedSet()
	local equipped = player:GetAttribute("TitleId")
	for _, id in T.Order do
		local card = cards[id]
		local has = unlocked[id] == true
		local isEquipped = has and equipped == id
		local name = card:FindFirstChild("TitleName") :: TextLabel
		name.TextColor3 = if has then T.Color else COLORS.Dim
		-- Titulos secretos: ni nombre ni pista hasta conseguirlos
		local entry = T.Entries[id]
		if entry.Secret then
			name.Text = if has then "« " .. Lang.tr(entry.Text) .. " »" else "« ??? »"
			local how = card:FindFirstChild("How") :: TextLabel
			how.Text = if has then Lang.tr(entry.How) else Lang.tr("Título secreto.")
		end
		local b = card:FindFirstChild("Equip") :: TextButton
		local s = card:FindFirstChildOfClass("UIStroke") :: UIStroke
		if isEquipped then
			b.Text = Lang.tr("✓ Equipado")
			b.BackgroundColor3 = COLORS.Off
			s.Color = T.Color
			s.Transparency = 0.1
			card.BackgroundColor3 = COLORS.RowSelected
		elseif has then
			b.Text = Lang.tr("Equipar")
			b.BackgroundColor3 = COLORS.Buy
			s.Transparency = 1
			card.BackgroundColor3 = COLORS.Row
		else
			b.Text = "🔒"
			b.BackgroundColor3 = COLORS.Locked
			s.Transparency = 1
			card.BackgroundColor3 = COLORS.Panel
		end
	end
end

local function equip(id: string)
	if busy then
		return
	end
	local unlocked = unlockedSet()
	if not unlocked[id] then
		local entry = T.Entries[id]
		setStatus(if entry.Secret then Lang.tr("Es un título secreto: sigue explorando el mall.") else Lang.tr("Aún no tienes ese título: ") .. Lang.tr(entry.How), false)
		return
	end
	-- Tocar el equipado lo quita
	local target = if player:GetAttribute("TitleId") == id then "" else id
	busy = true
	local ok, message = Remotes.func("RequestEquipTitle"):InvokeServer(target)
	busy = false
	setStatus(message or "", ok == true)
end

local function build(gui: ScreenGui)
	local close, plus
	window, diamondsLabel, close, plus = NativeUI.window(gui, Lang.tr("TÍTULOS"), T.Color, Lang.tr("Se ven en el chat y sobre tu cabeza. Toca el equipado para quitarlo."))
	close.Activated:Connect(function()
		TitlesPanel.Close()
	end)
	plus.Activated:Connect(function()
		LobbyPanels.open("Shop")
	end)

	local body = frame(window, "Body", UDim2.fromScale(1, 0.89), UDim2.fromScale(0, 0.11))
	statusLabel = label(body, "Status", UDim2.fromScale(1, 0.06), UDim2.fromScale(0, 0), 15, {
		TextColor3 = COLORS.Dim,
	})
	local columns = 4 -- (19 titulos: 5 filas)
	local rows = math.ceil(#T.Order / columns)
	-- (en movil las tarjetas no bajan de 78 px y la lista se desliza)
	local grid = NativeUI.scrollGrid(body, "Grid", UDim2.fromScale(1, 0.92), UDim2.fromScale(0, 0.08), rows, 78)
	local layout = Instance.new("UIGridLayout")
	layout.CellPadding = UDim2.fromScale(0.015, 0.03)
	layout.CellSize = UDim2.fromScale((1 - 0.015 * (columns - 1)) / columns, (1 - 0.03 * (rows - 1)) / rows)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid

	for i, id in T.Order do
		local entry = T.Entries[id]
		local card = frame(grid, id, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), COLORS.Panel)
		card.LayoutOrder = i
		corner(card, 0.12)
		stroke(card, T.Color, 1, 2)
		label(card, "TitleName", UDim2.fromScale(0.94, 0.32), UDim2.fromScale(0.03, 0.06), 22, {
			Text = "« " .. Lang.tr(entry.Text) .. " »",
			Font = Enum.Font.GothamBlack,
		})
		label(card, "How", UDim2.fromScale(0.94, 0.26), UDim2.fromScale(0.03, 0.38), 14, {
			Text = Lang.tr(entry.How),
			Font = Enum.Font.Gotham,
			TextColor3 = COLORS.Dim,
		})
		local b = button(card, "Equip", UDim2.fromScale(0.5, 0.26), UDim2.fromScale(0.25, 0.68), COLORS.Off, 16)
		b.Activated:Connect(function()
			task.spawn(equip, id)
		end)
		cards[id] = card
	end
end

function TitlesPanel.Open()
	if not window then
		return
	end
	setStatus("")
	refresh()
	window.Visible = true
end

function TitlesPanel.Close()
	if window then
		window.Visible = false
	end
end

function TitlesPanel.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "TitlesPanel"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 8 -- encima de LOGROS
	gui.Parent = player:WaitForChild("PlayerGui")
	build(gui)
	player.AttributeChanged:Connect(function(attribute: string)
		if (attribute == "TitlesUnlocked" or attribute == "TitleId" or attribute == "Diamonds") and window.Visible then
			refresh()
		end
	end)
end

return TitlesPanel
