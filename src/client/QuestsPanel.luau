-- QuestsPanel (solo en el lobby): panel ENCARGOS (boton del portapapeles).
--
--   DIARIOS    Config.Quests.DailyCount encargos de hoy y cuanto falta para renovarse
--   SEMANALES  Config.Quests.WeeklyCount de esta semana (se renuevan el lunes UTC)
-- Cada uno con su barra de progreso; los completados se reclaman aqui (diamantes).
-- Estado en el atributo "Quests" del Player (JSON, server/QuestService).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)
local NativeUI = require(script.Parent.NativeUI)
local LobbyPanels = require(script.Parent.LobbyPanels)

local COLORS = NativeUI.COLORS
local label, button, frame, corner, stroke = NativeUI.label, NativeUI.button, NativeUI.frame, NativeUI.corner, NativeUI.stroke

local QuestsPanel = {}

local player = Players.LocalPlayer
local DIAMOND = "💎"
local ACCENT = Color3.fromRGB(120, 200, 255)

local window: Frame
local diamondsLabel: TextLabel
local statusLabel: TextLabel
local dailyTimer: TextLabel
local weeklyTimer: TextLabel
local cards: { [string]: Frame } = {} -- ["D1"] = tarjeta
local busy = false

----------------------------------------------------------------------
-- Estado
----------------------------------------------------------------------

local function readState()
	local raw = player:GetAttribute("Quests")
	if type(raw) ~= "string" then
		return nil
	end
	local ok, state = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	return if ok and type(state) == "table" then state else nil
end

local function defOf(kind: string, id: string)
	return if kind == "Daily" then Config.Quests.Daily[id] else Config.Quests.Weekly[id]
end

-- Hay algun encargo por reclamar: lo usa el "!" del boton ENCARGOS.
function QuestsPanel.HasClaimable(): boolean
	local state = readState()
	if not state then
		return false
	end
	for _, kind in { "Daily", "Weekly" } do
		for _, slot in state[kind] or {} do
			local def = defOf(kind, slot.Id)
			if def and not slot.Claimed and slot.Progress >= def.Goal then
				return true
			end
		end
	end
	return false
end

local function formatLeft(seconds: number): string
	seconds = math.max(0, seconds)
	local days = math.floor(seconds / 86400)
	local hours = math.floor((seconds % 86400) / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	if days > 0 then
		return string.format("%dd %dh", days, hours)
	end
	return string.format("%dh %02dm", hours, minutes)
end

local function setStatus(text: any, good: boolean?)
	statusLabel.Text = Lang.resolve(text)
	statusLabel.TextColor3 = if good == true then COLORS.Good elseif good == false then COLORS.Bad else COLORS.Dim
end

----------------------------------------------------------------------
-- Refresco
----------------------------------------------------------------------

local function refreshCard(key: string, kind: string, slot)
	local card = cards[key]
	if not card then
		return
	end
	local def = slot and defOf(kind, slot.Id)
	card.Visible = def ~= nil
	if not def then
		return
	end
	local progress = math.min(slot.Progress or 0, def.Goal)
	local done = progress >= def.Goal
	;(card:FindFirstChild("Name") :: TextLabel).Text = Lang.tr(def.Text)
	;(card:FindFirstChild("Progress") :: TextLabel).Text = string.format("%d / %d", progress, def.Goal)
	local fill = card.Bar.Fill :: Frame
	fill.Size = UDim2.fromScale(progress / def.Goal, 1)
	fill.BackgroundColor3 = if done then COLORS.Good else ACCENT
	local b = card:FindFirstChild("Claim") :: TextButton
	local s = card:FindFirstChildOfClass("UIStroke") :: UIStroke
	if slot.Claimed then
		b.Text = Lang.tr("✓ Reclamado")
		b.BackgroundColor3 = COLORS.Off
		s.Transparency = 1
		card.BackgroundColor3 = COLORS.Row
	elseif done then
		b.Text = string.format(Lang.tr("Reclamar %d %s"), def.Diamonds, DIAMOND)
		b.BackgroundColor3 = COLORS.Buy
		s.Color = COLORS.Good
		s.Transparency = 0.1
		card.BackgroundColor3 = COLORS.RowSelected
	else
		b.Text = string.format("%d %s", def.Diamonds, DIAMOND)
		b.BackgroundColor3 = COLORS.Locked
		s.Transparency = 1
		card.BackgroundColor3 = COLORS.Panel
	end
end

local function refresh()
	if not window then
		return
	end
	diamondsLabel.Text = string.format("%s %d", DIAMOND, player:GetAttribute("Diamonds") or 0)
	local state = readState() or { Daily = {}, Weekly = {} }
	for i = 1, Config.Quests.DailyCount do
		refreshCard("D" .. i, "Daily", (state.Daily or {})[i])
	end
	for i = 1, Config.Quests.WeeklyCount do
		refreshCard("W" .. i, "Weekly", (state.Weekly or {})[i])
	end
	local now = Workspace:GetServerTimeNow()
	local day = math.floor(now / 86400)
	local week = math.floor((day + 3) / 7)
	dailyTimer.Text = Lang.tr("se renuevan en ") .. formatLeft((day + 1) * 86400 - now)
	weeklyTimer.Text = Lang.tr("se renuevan en ") .. formatLeft((week + 1) * 7 * 86400 - 3 * 86400 - now)
end

----------------------------------------------------------------------
-- Construccion
----------------------------------------------------------------------

local function claim(key: string)
	if busy then
		return
	end
	busy = true
	local ok, message = Remotes.func("RequestClaimQuest"):InvokeServer(key)
	busy = false
	setStatus(message or "", ok == true)
end

local function section(body: Frame, title: string, y: number): TextLabel
	label(body, title, UDim2.fromScale(0.5, 0.055), UDim2.fromScale(0, y), 18, {
		Text = title,
		TextColor3 = ACCENT,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	return label(body, title .. "Timer", UDim2.fromScale(0.45, 0.045), UDim2.fromScale(0.55, y + 0.005), 14, {
		TextColor3 = COLORS.Dim,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
end

local GAP = 0.04 -- hueco entre tarjetas (fraccion del alto de la lista)

local function makeCard(parent: Instance, key: string, order: number, count: number)
	local card = frame(parent, key, UDim2.fromScale(1, (1 - GAP * (count - 1)) / count), UDim2.fromScale(0, 0), COLORS.Panel)
	card.LayoutOrder = order
	corner(card, 0.14)
	stroke(card, COLORS.Good, 1, 1.5)
	label(card, "Name", UDim2.fromScale(0.62, 0.42), UDim2.fromScale(0.03, 0.1), 18, {
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local bar = frame(card, "Bar", UDim2.fromScale(0.45, 0.14), UDim2.fromScale(0.03, 0.66), Color3.fromRGB(20, 22, 34))
	corner(bar, 0.5)
	local fill = frame(bar, "Fill", UDim2.fromScale(0, 1), UDim2.fromScale(0, 0), ACCENT)
	corner(fill, 0.5)
	label(card, "Progress", UDim2.fromScale(0.14, 0.24), UDim2.fromScale(0.5, 0.61), 13, {
		TextColor3 = COLORS.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local b = button(card, "Claim", UDim2.fromScale(0.3, 0.62), UDim2.fromScale(0.67, 0.19), COLORS.Off, 16)
	b.Activated:Connect(function()
		task.spawn(claim, key)
	end)
	cards[key] = card
end

local function list(body: Frame, name: string, y: number, height: number): Frame
	local g = frame(body, name, UDim2.fromScale(1, height), UDim2.fromScale(0, y))
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(GAP, 0)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = g
	return g
end

local function build(gui: ScreenGui)
	local close, plus
	window, diamondsLabel, close, plus = NativeUI.window(gui, Lang.tr("ENCARGOS"), ACCENT)
	close.Activated:Connect(function()
		QuestsPanel.Close()
	end)
	plus.Activated:Connect(function()
		LobbyPanels.open("Shop")
	end)

	local body = frame(window, "Body", UDim2.fromScale(1, 0.89), UDim2.fromScale(0, 0.11))
	statusLabel = label(body, "Status", UDim2.fromScale(1, 0.05), UDim2.fromScale(0, 0.95), 15, {
		TextColor3 = COLORS.Dim,
	})

	local daily, weekly = Config.Quests.DailyCount, Config.Quests.WeeklyCount
	dailyTimer = section(body, Lang.tr("📋 DIARIOS"), 0)
	local dailyList = list(body, "Daily", 0.07, 0.45)
	weeklyTimer = section(body, Lang.tr("🗓️ SEMANALES"), 0.55)
	local weeklyList = list(body, "Weekly", 0.62, 0.31)
	for i = 1, daily do
		makeCard(dailyList, "D" .. i, i, daily)
	end
	for i = 1, weekly do
		makeCard(weeklyList, "W" .. i, i, weekly)
	end
end

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------

function QuestsPanel.Open()
	if not window then
		return
	end
	setStatus("")
	refresh()
	window.Visible = true
end

function QuestsPanel.Close()
	if window then
		window.Visible = false
	end
end

QuestsPanel.Changed = Instance.new("BindableEvent")

function QuestsPanel.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "QuestsPanel"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 7
	gui.Parent = player:WaitForChild("PlayerGui")
	build(gui)

	local function onChange()
		if window.Visible then
			refresh()
		end
		QuestsPanel.Changed:Fire()
	end
	player:GetAttributeChangedSignal("Quests"):Connect(onChange)
	player:GetAttributeChangedSignal("Diamonds"):Connect(onChange)
	task.spawn(function()
		while gui.Parent do
			task.wait(30)
			onChange()
		end
	end)
end

return QuestsPanel
