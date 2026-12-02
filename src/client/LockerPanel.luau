-- LockerPanel (solo en el lobby): puesto TAQUILLA, la taquilla del conserje.
--
-- Una tarjeta por objeto (Config.Locker.Order), dibujada como la puerta de una taquilla
-- metalica: el objeto girando en 3D tras un cristal, su numero de taquilla,
-- cuantos tienes guardados (barra por unidades) y el boton de comprar uno
-- con diamantes. Al empezar cada partida se entrega 1 de cada objeto guardado.
--
-- Estado en atributos del Player (DataService): Locker_<objeto>, Diamonds.
-- El servidor (LockerService) valida todo.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)
local HeldModels = require(Shared.HeldModels)
local NativeUI = require(script.Parent.NativeUI)
local LobbyPanels = require(script.Parent.LobbyPanels)

local COLORS = NativeUI.COLORS
local label, button, frame, corner, stroke = NativeUI.label, NativeUI.button, NativeUI.frame, NativeUI.corner, NativeUI.stroke

local LockerPanel = {}

local player = Players.LocalPlayer
local DIAMOND = "💎"
local ACCENT = Color3.fromRGB(255, 170, 70)
local STEEL_TOP = Color3.fromRGB(62, 68, 86)
local STEEL_BOTTOM = Color3.fromRGB(34, 38, 52)
local BRASS = Color3.fromRGB(215, 170, 90)
local L = Config.Locker

local window: Frame
local diamondsLabel: TextLabel
local statusLabel: TextLabel
local cards: { [string]: Frame } = {}
local previewsBuilt = false
local busy = false

local function storedOf(itemId: string): number
	local n = player:GetAttribute("Locker_" .. itemId)
	return if type(n) == "number" then n else 0
end

local function setStatus(text: any, good: boolean?)
	statusLabel.Text = Lang.resolve(text)
	statusLabel.TextColor3 = if good == true then COLORS.Good elseif good == false then COLORS.Bad else COLORS.Dim
end

local function refresh()
	if not window then
		return
	end
	local diamonds = player:GetAttribute("Diamonds") or 0
	diamondsLabel.Text = string.format("%s %d", DIAMOND, diamonds)
	for _, itemId in L.Order do
		local entry = L.Items[itemId]
		local card = cards[itemId]
		local stored = storedOf(itemId)
		local info = (card:FindFirstChild("Top") :: Frame):FindFirstChild("Info") :: Frame
		local count = info:FindFirstChild("Count") :: TextLabel
		count.Text = string.format("%d / %d", stored, entry.Max)
		count.TextColor3 = if stored >= entry.Max then COLORS.Gold elseif stored > 0 then COLORS.Good else COLORS.Dim
		NativeUI.setMeter(info:FindFirstChild("Stock") :: Frame, stored, if stored >= entry.Max then COLORS.Gold else ACCENT)
		local b = card:FindFirstChild("Buy") :: TextButton
		if stored >= entry.Max then
			b.Text = Lang.tr("🔒 Taquilla llena")
			b.BackgroundColor3 = COLORS.Off
		else
			b.Text = string.format(Lang.tr("GUARDAR UNO  ·  %d %s"), entry.Price, DIAMOND)
			b.BackgroundColor3 = if diamonds >= entry.Price then COLORS.Buy else COLORS.Locked
		end
	end
end

local function onBuy(itemId: string)
	if busy then
		return
	end
	busy = true
	local ok, success, message = pcall(function()
		return Remotes.func("RequestBuyLocker"):InvokeServer(itemId)
	end)
	busy = false
	setStatus(if ok then message else Lang.tr("Error, inténtalo de nuevo"), ok and success == true)
	refresh()
end

-- Puerta de taquilla:
--  ┌────────┐  Nombre
--  │  3D    │  Descripcion
--  │ [N.º1] │  EN TAQUILLA      3 / 10
--  └────────┘  ▰▰▰▱▱▱▱▱▱▱
--  [========= GUARDAR UNO · 15 💎 =========]
local function buildCard(grid: ScrollingFrame, itemId: string, order: number)
	local item = Config.ShopItems[itemId]
	local entry = L.Items[itemId]
	local card = frame(grid, itemId, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), Color3.new(1, 1, 1))
	card.LayoutOrder = order
	NativeUI.cornerPx(card, 12)
	NativeUI.gradient(card, STEEL_TOP, STEEL_BOTTOM)
	stroke(card, COLORS.Ink, 0.2, 2)
	-- Brillo del metal: una franja clara en diagonal
	local sheen = frame(card, "Sheen", UDim2.fromScale(1, 1), UDim2.new(), Color3.new(1, 1, 1))
	NativeUI.cornerPx(sheen, 12)
	local sheenFade = Instance.new("UIGradient")
	sheenFade.Rotation = 30
	sheenFade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.35, 1),
		NumberSequenceKeypoint.new(0.42, 0.93),
		NumberSequenceKeypoint.new(0.5, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	sheenFade.Parent = sheen

	local top = frame(card, "Top", UDim2.fromScale(0.94, 0.66), UDim2.fromScale(0.03, 0.06))
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.Padding = UDim.new(0, 12)
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Parent = top

	-- Cristal con el objeto girando
	local glass = frame(top, "Glass", UDim2.fromScale(0.4, 1), UDim2.new(), COLORS.Ink)
	glass.LayoutOrder = 1
	NativeUI.cornerPx(glass, 10)
	NativeUI.gradient(glass, ACCENT:Lerp(COLORS.Ink, 0.75), COLORS.Ink)
	stroke(glass, Color3.fromRGB(120, 128, 150), 0.4, 2)
	local glassAspect = Instance.new("UIAspectRatioConstraint")
	glassAspect.DominantAxis = Enum.DominantAxis.Height
	glassAspect.Parent = glass
	NativeUI.viewport(glass, UDim2.fromScale(0.9, 0.9), UDim2.fromScale(0.05, 0.02))
	-- Placa con el numero de taquilla
	local plate, plateText = NativeUI.chip(glass, "Plate", UDim2.fromScale(0.5, 0.2), UDim2.fromScale(0.5, 0.97), BRASS, 13)
	plate.AnchorPoint = Vector2.new(0.5, 1)
	plateText.Text = string.format("N.º %02d", order)

	local info = frame(top, "Info", UDim2.fromScale(0, 1), UDim2.new())
	info.LayoutOrder = 2
	local fill = Instance.new("UIFlexItem")
	fill.FlexMode = Enum.UIFlexMode.Fill
	fill.Parent = info
	label(info, "Name", UDim2.fromScale(1, 0.26), UDim2.fromScale(0, 0), 24, {
		Text = Lang.tr(item.DisplayName),
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	label(info, "Description", UDim2.fromScale(1, 0.26), UDim2.fromScale(0, 0.29), 15, {
		Text = Lang.tr(item.Description),
		Font = Enum.Font.Gotham,
		TextColor3 = Color3.fromRGB(200, 204, 222),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	label(info, "StockTitle", UDim2.fromScale(0.6, 0.15), UDim2.fromScale(0, 0.6), 13, {
		Text = Lang.tr("EN TAQUILLA"),
		TextColor3 = COLORS.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	label(info, "Count", UDim2.fromScale(0.4, 0.17), UDim2.fromScale(1, 0.59), 17, {
		AnchorPoint = Vector2.new(1, 0),
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Right,
	})
	NativeUI.meter(info, "Stock", UDim2.fromScale(1, 0.15), UDim2.fromScale(0, 0.82), entry.Max)

	local b = button(card, "Buy", UDim2.fromScale(0.94, 0.2), UDim2.fromScale(0.03, 0.76), COLORS.Off, 20)
	b.Activated:Connect(function()
		task.spawn(onBuy, itemId)
	end)
	cards[itemId] = card
end

local function build(gui: ScreenGui)
	local close, plus
	window, diamondsLabel, close, plus = NativeUI.window(gui, Lang.tr("TAQUILLA DEL CONSERJE"), ACCENT, Lang.tr("Consumibles que te esperan en el mall"))
	close.Activated:Connect(function()
		LockerPanel.Close()
	end)
	plus.Activated:Connect(function()
		LobbyPanels.open("Shop")
	end)

	local body = frame(window, "Body", UDim2.fromScale(1, 0.89), UDim2.fromScale(0, 0.11))

	-- Aviso del conserje, con cinta de precaucion debajo
	local info = frame(body, "Info", UDim2.fromScale(1, 0.13), UDim2.fromScale(0, 0), COLORS.Ink)
	info.BackgroundTransparency = 0.3
	corner(info, 0.25)
	stroke(info, ACCENT, 0.7, 1.5)
	NativeUI.medallion(info, "Icon", UDim2.fromScale(0.3, 0.76), UDim2.fromScale(0.012, 0.12), "🧹", ACCENT)
	label(info, "Text", UDim2.fromScale(0.9, 0.7), UDim2.fromScale(0.08, 0.15), 17, {
		Text = string.format(
			Lang.tr("Lo que guardes te espera en el mall: recibes <b>%d de cada objeto</b> al empezar cada partida."),
			L.PerRun
		),
		Font = Enum.Font.Gotham,
		RichText = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	NativeUI.hazard(body, "Tape", UDim2.new(1, 0, 0, 10), UDim2.fromScale(0, 0.15))
	statusLabel = label(body, "Status", UDim2.fromScale(1, 0.045), UDim2.new(0, 0, 0.15, 14), 15, {
		TextColor3 = COLORS.Dim,
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	-- Tarjetas en dos columnas (una si la pantalla es estrecha); si no caben a un
	-- tamano comodo, la cuadricula se desplaza
	local grid = NativeUI.cardGrid(body, "Grid", UDim2.fromScale(1, 0.75), UDim2.fromScale(0, 0.25), {
		Columns = 2,
		MinWidth = 300,
		MinHeight = 170,
		Gap = 14,
	})

	for i, itemId in L.Order do
		buildCard(grid, itemId, i)
	end
end

-- Modelos 3D de los objetos (la primera vez que se abre: no gastar al entrar)
local function buildPreviews()
	previewsBuilt = true
	for itemId, card in cards do
		local glass = (card:FindFirstChild("Top") :: Frame):FindFirstChild("Glass") :: Frame
		local viewport = glass:FindFirstChild("Preview") :: ViewportFrame
		local model = HeldModels.build(itemId)
		if model then
			NativeUI.showModel(viewport, model, window, 1)
		end
	end
end

function LockerPanel.Open()
	if not window then
		return
	end
	if not previewsBuilt then
		buildPreviews()
	end
	setStatus("")
	refresh()
	window.Visible = true
end

function LockerPanel.Close()
	if window then
		window.Visible = false
	end
end

function LockerPanel.IsOpen(): boolean
	return window ~= nil and window.Visible
end

function LockerPanel.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "LockerPanel"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 7
	gui.Parent = player:WaitForChild("PlayerGui")
	build(gui)

	player.AttributeChanged:Connect(function(name: string)
		if window.Visible and (name == "Diamonds" or string.sub(name, 1, 7) == "Locker_") then
			refresh()
		end
	end)
end

return LockerPanel
