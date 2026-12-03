-- PermanentPanel (solo en el lobby): puesto MEJORAS, mejoras permanentes.
--
--   Arriba   puntos de mejora (del reinicio) y el boton REINICIAR (Robux, producto
--            PermanentReset): devuelve todo lo gastado como puntos para repartir.
--   Tarjetas una por mejora (Config.PermanentUpgradeOrder), cada una con su icono y su
--            color: nivel, barra de niveles, efecto actual -> siguiente y el boton de
--            comprar (pide confirmar con un segundo toque).
--            Se paga primero con puntos y lo que falte con diamantes.
--
-- Estado en atributos del Player (DataService): Perm_<id>, UpgradePoints, Diamonds.
-- El servidor (PermanentUpgradeService) valida todo. No confundir con UpgradeUI, que son
-- las mejoras de billetes que duran una partida en el mall.

local MarketplaceService = game:GetService("MarketplaceService")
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

local PermanentPanel = {}

local player = Players.LocalPlayer
local DIAMOND = "💎"
local POINTS = "⭐" -- (el ✦ no existe en la letra de Roblox: salia un cuadro vacio)
local ACCENT = Color3.fromRGB(120, 200, 255)
local POINTS_COLOR = Color3.fromRGB(255, 205, 80)
local RESET_COLOR = Color3.fromRGB(205, 150, 30)

-- Icono y color de cada mejora (solo interfaz)
local LOOK: { [string]: { Icon: string, Color: Color3 } } = {
	Health = { Icon = "❤", Color = Color3.fromRGB(255, 90, 110) },
	Stamina = { Icon = "⚡", Color = Color3.fromRGB(255, 200, 60) },
	Battery = { Icon = "🔋", Color = Color3.fromRGB(110, 230, 140) },
	WalkSpeed = { Icon = "👟", Color = Color3.fromRGB(90, 200, 255) },
	StartCash = { Icon = "💵", Color = Color3.fromRGB(150, 220, 90) },
	StarterKit = { Icon = "🎒", Color = Color3.fromRGB(255, 150, 70) },
}
local DEFAULT_LOOK = { Icon = "⬆", Color = ACCENT }

local window: Frame
local diamondsLabel: TextLabel
local pointsLabel: TextLabel
local resetButton: TextButton
local statusLabel: TextLabel
local cards: { [string]: Frame } = {}
local confirmId: string? = nil -- compra pendiente de confirmar
local busy = false
local resetPrice = "R$"

local function levelOf(upgradeId: string): number
	local level = player:GetAttribute("Perm_" .. upgradeId)
	return if type(level) == "number" then level else 0
end

local function points(): number
	return player:GetAttribute("UpgradePoints") or 0
end

local function diamonds(): number
	return player:GetAttribute("Diamonds") or 0
end

local function spentTotal(): number
	local total = 0
	for upgradeId in Config.PermanentUpgrades do
		total += Config.getPermanentSpent(upgradeId, levelOf(upgradeId))
	end
	return total
end

local function setStatus(text: any, good: boolean?)
	statusLabel.Text = Lang.resolve(text)
	statusLabel.TextColor3 = if good == true then COLORS.Good elseif good == false then COLORS.Bad else COLORS.Dim
end

-- "180 💎", "180 ⭐" o "50 ⭐ + 130 💎" segun los puntos que tengas.
local function priceText(cost: number): string
	local fromPoints = math.min(points(), cost)
	local fromDiamonds = cost - fromPoints
	if fromPoints <= 0 then
		return string.format("%d %s", cost, DIAMOND)
	elseif fromDiamonds <= 0 then
		return string.format("%d %s", cost, POINTS)
	end
	return string.format("%d %s + %d %s", fromPoints, POINTS, fromDiamonds, DIAMOND)
end

local function hex(c: Color3): string
	return "#" .. c:ToHex()
end

----------------------------------------------------------------------
-- Refresco
----------------------------------------------------------------------

local function refresh()
	if not window then
		return
	end
	diamondsLabel.Text = string.format("%s %d", DIAMOND, diamonds())
	pointsLabel.Text = tostring(points())
	pointsLabel.TextColor3 = if points() > 0 then POINTS_COLOR else COLORS.Dim

	local spent = spentTotal()
	resetButton.Text = if spent > 0
		then Lang.t("perm.resetPaid", { n = spent, points = POINTS, price = resetPrice })
		else Lang.tr("🔄 Reiniciar · nada que devolver")
	resetButton.BackgroundColor3 = if spent > 0 then RESET_COLOR else COLORS.Off

	for _, upgradeId in Config.PermanentUpgradeOrder do
		local upgrade = Config.PermanentUpgrades[upgradeId]
		local look = LOOK[upgradeId] or DEFAULT_LOOK
		local card = cards[upgradeId]
		local level = levelOf(upgradeId)
		local maxLevel = #upgrade.Costs
		local cost = Config.getPermanentCost(upgradeId, level)

		local top = card:FindFirstChild("Top") :: Frame
		local info = top:FindFirstChild("Info") :: Frame
		;((info:FindFirstChild("Level") :: Frame):FindFirstChild("Text") :: TextLabel).Text = Lang.t("perm.levelShort", { level = level, max = maxLevel })
		NativeUI.setMeter(info:FindFirstChild("Pips") :: Frame, level, look.Color)

		-- Efecto: ahora (apagado) -> siguiente (del color de la mejora)
		local effect = info:FindFirstChild("Effect") :: TextLabel
		if cost then
			effect.Text = string.format(
				'<font color="%s">%s</font>  →  <font color="%s">%s</font>',
				hex(COLORS.Dim),
				Lang.resolve(Lang.msg("perm.effect", { id = upgradeId, level = level })),
				hex(look.Color:Lerp(Color3.new(1, 1, 1), 0.3)),
				Lang.resolve(Lang.msg("perm.effect", { id = upgradeId, level = level + 1 }))
			)
		else
			effect.Text = string.format('<font color="%s">%s</font>', hex(COLORS.Gold), Lang.resolve(Lang.msg("perm.effect", { id = upgradeId, level = level })))
		end

		local b = card:FindFirstChild("Buy") :: TextButton
		local s = card:FindFirstChild("Border") :: UIStroke
		if not cost then
			b.Text = Lang.tr("✓ NIVEL MÁXIMO")
			b.BackgroundColor3 = COLORS.Gold:Lerp(COLORS.Window, 0.45)
			s.Color = COLORS.Gold
			s.Transparency = 0.25
		elseif confirmId == upgradeId then
			b.Text = Lang.tr("¿Confirmar?  ") .. priceText(cost)
			b.BackgroundColor3 = COLORS.Buy
			s.Color = Color3.new(1, 1, 1)
			s.Transparency = 0
		else
			local affordable = points() + diamonds() >= cost
			b.Text = Lang.tr("MEJORAR  ·  ") .. priceText(cost)
			b.BackgroundColor3 = if affordable then COLORS.Buy else COLORS.Locked
			s.Color = look.Color
			s.Transparency = 0.7
		end
	end
end

----------------------------------------------------------------------
-- Acciones
----------------------------------------------------------------------

local function onBuy(upgradeId: string)
	if busy or not Config.getPermanentCost(upgradeId, levelOf(upgradeId)) then
		return
	end
	if confirmId ~= upgradeId then
		-- Primer toque: pedir confirmacion (3 s)
		confirmId = upgradeId
		refresh()
		task.delay(3, function()
			if confirmId == upgradeId then
				confirmId = nil
				refresh()
			end
		end)
		return
	end
	confirmId = nil
	busy = true
	local ok, success, message = pcall(function()
		return Remotes.func("RequestBuyPermanent"):InvokeServer(upgradeId)
	end)
	busy = false
	setStatus(if ok then message else Lang.tr("Error, inténtalo de nuevo"), ok and success == true)
	refresh()
end

----------------------------------------------------------------------
-- Construccion
----------------------------------------------------------------------

--  [icono]  Nombre ................ [NV 2/5]
--           Descripcion
--           ▰▰▱▱▱            ahora → siguiente
--  [=============== MEJORAR · 90 💎 ===============]
local function buildCard(grid: ScrollingFrame, upgradeId: string, order: number)
	local upgrade = Config.PermanentUpgrades[upgradeId]
	local look = LOOK[upgradeId] or DEFAULT_LOOK
	local card = frame(grid, upgradeId, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), Color3.new(1, 1, 1))
	card.LayoutOrder = order
	NativeUI.cornerPx(card, 12)
	NativeUI.gradient(card, look.Color:Lerp(COLORS.Panel, 0.86), COLORS.Panel:Lerp(COLORS.Window, 0.5))
	local border = stroke(card, look.Color, 0.7, 1.5)
	border.Name = "Border"
	-- Filo de color a la izquierda
	local edge = frame(card, "Edge", UDim2.new(0, 4, 0.7, 0), UDim2.fromScale(0, 0.15), look.Color)
	corner(edge, 0.5)

	local top = frame(card, "Top", UDim2.fromScale(0.95, 0.6), UDim2.fromScale(0.03, 0.07))
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.Padding = UDim.new(0, 10)
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Parent = top
	local icon = NativeUI.medallion(top, "Icon", UDim2.fromScale(0.3, 0.92), UDim2.new(), look.Icon, look.Color)
	icon.LayoutOrder = 1

	local info = frame(top, "Info", UDim2.fromScale(0, 1), UDim2.new())
	info.LayoutOrder = 2
	local fill = Instance.new("UIFlexItem")
	fill.FlexMode = Enum.UIFlexMode.Fill
	fill.Parent = info
	label(info, "Name", UDim2.fromScale(0.74, 0.36), UDim2.fromScale(0, 0), 20, {
		Text = Lang.tr(upgrade.DisplayName),
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local levelChip = NativeUI.chip(info, "Level", UDim2.fromScale(0.24, 0.3), UDim2.fromScale(1, 0.03), look.Color, 14)
	levelChip.AnchorPoint = Vector2.new(1, 0)
	label(info, "Description", UDim2.fromScale(1, 0.24), UDim2.fromScale(0, 0.4), 14, {
		Text = Lang.tr(upgrade.Description),
		Font = Enum.Font.Gotham,
		TextColor3 = COLORS.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	})
	NativeUI.meter(info, "Pips", UDim2.fromScale(0.36, 0.17), UDim2.fromScale(0, 0.78), #upgrade.Costs)
	label(info, "Effect", UDim2.fromScale(0.62, 0.26), UDim2.fromScale(1, 0.73), 14, {
		AnchorPoint = Vector2.new(1, 0),
		Font = Enum.Font.GothamBold,
		RichText = true,
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	local b = button(card, "Buy", UDim2.fromScale(0.94, 0.22), UDim2.fromScale(0.03, 0.72), COLORS.Off, 18)
	b.Activated:Connect(function()
		task.spawn(onBuy, upgradeId)
	end)
	cards[upgradeId] = card
end

local function build(gui: ScreenGui)
	local close, plus
	window, diamondsLabel, close, plus = NativeUI.window(gui, Lang.tr("MEJORAS"), ACCENT, Lang.tr("Permanentes · valen en todas tus partidas"))
	close.Activated:Connect(function()
		PermanentPanel.Close()
	end)
	plus.Activated:Connect(function()
		LobbyPanels.open("Shop")
	end)

	local body = frame(window, "Body", UDim2.fromScale(1, 0.89), UDim2.fromScale(0, 0.11))

	-- Barra de arriba: puntos de mejora y reinicio
	local top = frame(body, "Top", UDim2.fromScale(1, 0.12), UDim2.fromScale(0, 0), COLORS.Ink)
	top.BackgroundTransparency = 0.3
	corner(top, 0.25)
	stroke(top, POINTS_COLOR, 0.75, 1.5)
	local star = NativeUI.medallion(top, "Star", UDim2.fromScale(0.3, 0.78), UDim2.fromScale(0.012, 0.11), POINTS, POINTS_COLOR)
	star.LayoutOrder = 0
	pointsLabel = label(top, "Points", UDim2.fromScale(0.12, 0.62), UDim2.fromScale(0.075, 0.08), 26, {
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	label(top, "PointsCaption", UDim2.fromScale(0.4, 0.3), UDim2.fromScale(0.075, 0.64), 12, {
		Text = Lang.tr("PUNTOS DE MEJORA (se gastan antes que los 💎)"),
		TextColor3 = COLORS.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	resetButton = button(top, "Reset", UDim2.fromScale(0.42, 0.76), UDim2.fromScale(0.57, 0.12), COLORS.Off, 17)
	resetButton.Activated:Connect(function()
		if spentTotal() <= 0 then
			setStatus(Lang.tr("Aún no has comprado mejoras."))
			return
		end
		Remotes.event("RequestBuyProduct"):FireServer("PermanentReset")
	end)

	label(body, "Section", UDim2.fromScale(0.55, 0.045), UDim2.fromScale(0, 0.14), 14, {
		Text = Lang.tr("Toca dos veces para comprar"),
		TextColor3 = COLORS.Dim,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	statusLabel = label(body, "Status", UDim2.fromScale(0.44, 0.045), UDim2.fromScale(0.56, 0.14), 15, {
		TextColor3 = COLORS.Dim,
		TextXAlignment = Enum.TextXAlignment.Right,
	})

	-- Tarjetas en dos columnas (una si la pantalla es estrecha); si no caben a un
	-- tamano comodo, la cuadricula se desplaza
	local grid = NativeUI.cardGrid(body, "Grid", UDim2.fromScale(1, 0.8), UDim2.fromScale(0, 0.2), {
		Columns = 2,
		MinWidth = 300,
		MinHeight = 124, -- 3 filas caben justas en la ventana de 600 (PC y consola) sin desplazar
		Gap = 12,
	})
	for i, upgradeId in Config.PermanentUpgradeOrder do
		buildCard(grid, upgradeId, i)
	end

	-- Precio real del reinicio (sale del producto de Roblox)
	task.spawn(function()
		if Config.DevProducts.PermanentReset == 0 then
			return
		end
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfo(Config.DevProducts.PermanentReset, Enum.InfoType.Product)
		end)
		if ok and info and type(info.PriceInRobux) == "number" then
			resetPrice = "R$ " .. info.PriceInRobux
			refresh()
		end
	end)
end

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------

function PermanentPanel.Open()
	if not window then
		return
	end
	confirmId = nil
	setStatus("")
	refresh()
	window.Visible = true
end

function PermanentPanel.Close()
	if window then
		window.Visible = false
	end
end

function PermanentPanel.IsOpen(): boolean
	return window ~= nil and window.Visible
end

function PermanentPanel.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "PermanentPanel"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 7
	gui.Parent = player:WaitForChild("PlayerGui")
	build(gui)

	player.AttributeChanged:Connect(function(name: string)
		if window.Visible and (name == "Diamonds" or name == "UpgradePoints" or string.sub(name, 1, 5) == "Perm_") then
			refresh()
		end
	end)
end

return PermanentPanel
