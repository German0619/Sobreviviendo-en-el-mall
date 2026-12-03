-- ShopUI: ventana de la tienda del mall (Tienda del conserje, se paga con billetes). La
-- abre el servidor al usar el mostrador (OpenShop) y se cierra sola si te alejas o mueres.
--
-- Mismo estilo que la VITRINA PREMIUM (client/PremiumShopUI, NativeUI): marquesina con
-- bombillas y una tarjeta por objeto con su modelo 3D girando (HeldModels), nombre,
-- descripcion, lo que llevas, precio y boton. Colores del conserje (amarillo y azul
-- marino) para no confundirla con la premium (dorado y terciopelo). Los billetes van en
-- la pastilla de la cabecera (donde el lobby pone los diamantes).
--
-- Reglas de compra (las valida el servidor, RequestPurchase):
--   * Objetos: hasta MaxStack (o Unique: uno y no se gasta).
--   * Armas: cada una en su casilla de la mochila; la misma se recarga. El taser no se
--     recarga aqui: se vuelve a comprar cuando se acaba, cada vez mas caro
--     (Config.getShopPrice). Con un taser que se gasta: recarga con Robux (+usos).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Util = require(Shared.Util)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)
local HeldModels = require(Shared.HeldModels)
local NativeUI = require(script.Parent.NativeUI)

local COLORS = NativeUI.COLORS
local label, button, frame, corner, stroke = NativeUI.label, NativeUI.button, NativeUI.frame, NativeUI.corner, NativeUI.stroke

local ShopUI = {}

local player = Players.LocalPlayer
local ACCENT = Color3.fromRGB(250, 196, 30) -- amarillo del rotulo de la Tienda del conserje
local STAGE = Color3.fromRGB(24, 40, 64) -- azul marino del mostrador

local window: Frame
local moneyLabel: TextLabel
local statusLabel: TextLabel
local cards: { [string]: any } = {}
local counterPosition: Vector3? = nil
local busy = false

-- message: texto o mensaje traducible (Lang.msg, una tabla: el servidor lo manda asi)
local function setStatus(message: any, good: boolean?)
	local text = if message ~= nil then tostring(Lang.resolve(message)) else ""
	statusLabel.Text = (if good then "✓ " else "") .. text
	statusLabel.TextColor3 = if good then COLORS.Good else COLORS.Bad
end

----------------------------------------------------------------------
-- Estado
----------------------------------------------------------------------

-- Precio y boton de una tarjeta. full = ya no se puede comprar mas (fullText en el boton).
local function setBuy(card, price: number?, money: number, fullText: string?)
	if fullText then
		card.Price.Text = if price then Util.formatMoney(price) else ""
		card.Price.TextColor3 = COLORS.Dim
		card.Button.Text = fullText
		card.Button.BackgroundColor3 = COLORS.Off
		card.Stroke.Transparency = 0.75
		return
	end
	local affordable = money >= (price :: number)
	card.Price.Text = Util.formatMoney(price :: number)
	card.Price.TextColor3 = if affordable then COLORS.Gold else COLORS.Dim
	card.Button.Text = if affordable then Lang.tr("COMPRAR") else Lang.tr("TE FALTA ") .. Util.formatMoney((price :: number) - money)
	card.Button.BackgroundColor3 = if affordable then COLORS.Buy else COLORS.Locked
	card.Stroke.Transparency = if affordable then 0.35 else 0.7
end

local function refresh()
	if not window then
		return
	end
	local money = player:GetAttribute("Money") or 0
	moneyLabel.Text = Util.formatMoney(money)
	for itemId, card in cards do
		local item = Config.ShopItems[itemId]
		if item.Weapon then
			local def = Config.Weapons[itemId]
			local usesAttr = player:GetAttribute("WeaponUses_" .. itemId)
			local carried = type(usesAttr) == "number"
			local uses = if carried then usesAttr else 0
			local infinite = carried and uses < 0
			local full = carried and (def.Uses == nil or infinite or uses >= def.Uses or itemId == "Taser")
			local price = Config.getShopPrice(itemId, player:GetAttribute(itemId .. "Buys") or 0)
			if infinite and def.Uses then
				card.Owned.Text = Lang.tr("La llevas · usos infinitos (pase)")
			elseif carried then
				card.Owned.Text = if def.Uses then string.format(Lang.tr("La llevas · %d/%d usos"), uses, def.Uses) else Lang.tr("La llevas")
			elseif price > item.Price then
				card.Owned.Text = Lang.tr("Arma · vuelve a comprarla (más cara cada vez)")
			else
				card.Owned.Text = Lang.tr("Arma · va a su casilla de la mochila")
			end
			if card.Recharge then
				card.Recharge.Visible = carried and not infinite
			end
			setBuy(card, price, money, if full then Lang.tr("LA LLEVAS") else nil)
			continue
		end
		local owned = player:GetAttribute("Item_" .. itemId) or 0
		local byPass = itemId == "FlashlightPro" and player:GetAttribute("Pass_PremiumFlashlight") == true
		if byPass then
			owned = 1
		end
		local full = (item.Unique and owned >= 1) or (item.MaxStack ~= nil and owned >= item.MaxStack)
		if byPass then
			card.Owned.Text = Lang.tr("Incluida en tu pase Linterna Premium")
		elseif item.Unique then
			card.Owned.Text = if owned >= 1 then Lang.tr("Equipada") else Lang.tr("No se gasta")
		else
			card.Owned.Text = string.format(Lang.tr("Tienes %d / %d"), owned, item.MaxStack or 99)
		end
		setBuy(card, item.Price, money, if full then (if item.Unique then Lang.tr("TUYA") else Lang.tr("LLENO")) else nil)
	end
end

local function buy(itemId: string)
	if busy then
		return
	end
	busy = true
	local ok, result, message = pcall(function()
		return Remotes.func("RequestPurchase"):InvokeServer(itemId)
	end)
	busy = false
	if not ok then
		warn("[ShopUI] RequestPurchase fallo:", result)
		setStatus(Lang.tr("Error: ") .. tostring(result))
	else
		setStatus(message, result == true)
		local card = cards[itemId]
		if result == true and card then
			-- Destello de la tarjeta comprada
			card.Frame.BackgroundColor3 = ACCENT:Lerp(COLORS.Panel, 0.55)
			TweenService:Create(card.Frame, TweenInfo.new(0.6), { BackgroundColor3 = COLORS.Panel }):Play()
		end
	end
	refresh()
end

----------------------------------------------------------------------
-- Construccion
----------------------------------------------------------------------

local function buildCard(parent: Instance, index: number, itemId: string)
	local item = Config.ShopItems[itemId]
	local c = frame(parent, "Card_" .. itemId, UDim2.fromScale(1, 1), UDim2.new(), COLORS.Panel)
	c.LayoutOrder = index
	corner(c, 0.07)
	local cardStroke = stroke(c, ACCENT, 0.35, 1.5)

	-- Modelo 3D girando sobre el azul del mostrador
	local stage = frame(c, "Stage", UDim2.fromScale(0.92, 0.4), UDim2.fromScale(0.04, 0.03), STAGE)
	corner(stage, 0.1)
	local viewport = NativeUI.viewport(stage, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0))
	local model = HeldModels.build(itemId)
	if model then
		NativeUI.showModel(viewport, model, window, 1.05)
	end

	label(c, "Name", UDim2.fromScale(0.92, 0.09), UDim2.fromScale(0.04, 0.45), 20, {
		Text = Lang.tr(item.DisplayName),
		TextColor3 = ACCENT,
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	label(c, "Description", UDim2.fromScale(0.92, 0.19), UDim2.fromScale(0.04, 0.545), 13, {
		Text = Lang.tr(item.Description),
		Font = Enum.Font.Gotham,
		TextColor3 = COLORS.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
	})
	local owned = label(c, "Owned", UDim2.fromScale(0.92, 0.07), UDim2.fromScale(0.04, 0.745), 13, {
		TextColor3 = COLORS.Gold,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local price = label(c, "Price", UDim2.fromScale(0.36, 0.1), UDim2.fromScale(0.04, 0.85), 20, {
		TextColor3 = COLORS.Gold,
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local b = button(c, "Buy", UDim2.fromScale(0.54, 0.115), UDim2.fromScale(0.42, 0.845), COLORS.Buy, 15)
	b.Activated:Connect(function()
		buy(itemId)
	end)

	-- Taser: recarga con Robux (producto TaserRecharge), en la esquina del escenario
	local recharge = nil
	if itemId == "Taser" and Config.DevProducts.TaserRecharge ~= 0 then
		recharge = button(stage, "Recharge", UDim2.fromScale(0.52, 0.24), UDim2.fromScale(0.46, 0.72), Color3.fromRGB(40, 130, 70), 13)
		recharge.Text = string.format(Lang.tr("+%d usos R$"), Config.DevProducts.TaserRechargeUses)
		recharge.Visible = false
		recharge.Activated:Connect(function()
			Remotes.event("RequestBuyProduct"):FireServer("TaserRecharge")
		end)
	end

	cards[itemId] = {
		Frame = c,
		Stroke = cardStroke,
		Owned = owned,
		Price = price,
		Button = b,
		Recharge = recharge,
	}
end

local function build(gui: ScreenGui)
	local w, money, close, plus = NativeUI.window(gui, Lang.tr("TIENDA DEL MALL"), ACCENT, Lang.tr("Los objetos se pierden si mueres."))
	window = w
	close.Activated:Connect(function()
		ShopUI.Close()
	end)
	-- En el mall la camara va en primera persona con el raton bloqueado: un boton Modal
	-- visible lo suelta mientras la ventana esta abierta (si no, en PC no se puede comprar)
	close.Modal = true

	-- La pastilla de la cabecera muestra los billetes (no hay "+": no se compran)
	plus.Visible = false
	moneyLabel = money
	moneyLabel.TextColor3 = COLORS.Gold
	local pill = money.Parent
	local pillStroke = pill and pill:FindFirstChildOfClass("UIStroke")
	if pillStroke then
		pillStroke.Color = ACCENT
	end

	-- Tarjetas: hasta 4 por fila; si no caben, la cuadricula se desplaza. En pantallas
	-- bajas (telefono tumbado) las tarjetas son mas bajas: si no, solo se veia la imagen
	-- y habia que bajar en cada una para llegar al precio y al boton.
	local camera = workspace.CurrentCamera
	local short = camera ~= nil and camera.ViewportSize.Y < 500
	local grid = NativeUI.cardGrid(window, "Cards", UDim2.fromScale(1, 0.8), UDim2.fromScale(0, 0.115), {
		Columns = 4,
		MinWidth = if short then 160 else 210,
		MinHeight = if short then 175 else 290,
		Gap = if short then 8 else 12,
	})
	grid.ScrollBarImageColor3 = ACCENT
	for i, itemId in Config.ShopOrder do
		buildCard(grid, i, itemId)
	end

	-- Mensaje de la ultima compra
	statusLabel = label(window, "Status", UDim2.fromScale(1, 0.06), UDim2.fromScale(0, 0.935), 16, {
		Text = "",
	})
end

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------

function ShopUI.Open(position: Vector3)
	counterPosition = position
	statusLabel.Text = ""
	refresh()
	window.Visible = true
end

function ShopUI.Close()
	window.Visible = false
	counterPosition = nil
end

function ShopUI.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "ShopUI"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 5
	gui.Parent = player:WaitForChild("PlayerGui")
	build(gui)

	Remotes.event("OpenShop").OnClientEvent:Connect(ShopUI.Open)
	player:GetAttributeChangedSignal("Money"):Connect(refresh)
	player:GetAttributeChangedSignal("Pass_PremiumFlashlight"):Connect(refresh)
	for itemId in Config.ShopItems do
		player:GetAttributeChangedSignal("Item_" .. itemId):Connect(refresh)
	end
	for weaponId in Config.Weapons do
		player:GetAttributeChangedSignal("WeaponUses_" .. weaponId):Connect(refresh)
		player:GetAttributeChangedSignal(weaponId .. "Buys"):Connect(refresh)
	end

	-- Cerrar si te alejas del mostrador o mueres
	RunService.Heartbeat:Connect(function()
		if not window.Visible or not counterPosition then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid or humanoid.Health <= 0
			or (root.Position - counterPosition).Magnitude > Config.ShopRange + 2 then
			ShopUI.Close()
		end
	end)
end

return ShopUI
