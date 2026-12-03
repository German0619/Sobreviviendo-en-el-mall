-- PremiumShopUI (solo en el mall): VITRINA PREMIUM del conserje.
--
-- La abre el servidor (PassService, aviso de la vitrina de la Tienda del conserje, tag
-- PremiumCounter) y se cierra sola si te alejas o mueres, como la tienda del mall.
-- Vende los pases de Config.PremiumShop (pistola, escopeta, fumigador, taser infinito):
-- una tarjeta por pase con su modelo 3D girando (HeldModels), el precio REAL en Robux
-- (GetProductInfo) y Comprar / Lo tienes. La compra es la de la tienda del lobby
-- (RequestBuyPass); PassService la activa al momento.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)
local HeldModels = require(Shared.HeldModels)
local NativeUI = require(script.Parent.NativeUI)

local COLORS = NativeUI.COLORS
local label, button, frame, corner, stroke = NativeUI.label, NativeUI.button, NativeUI.frame, NativeUI.corner, NativeUI.stroke

local PremiumShopUI = {}

local player = Players.LocalPlayer
local ACCENT = Color3.fromRGB(232, 182, 60) -- dorado (el de la vitrina)

local window: Frame
local counterPosition: Vector3? = nil
local buyButtons: { [string]: TextButton } = {}
local ownedBadges: { [string]: GuiObject } = {}

----------------------------------------------------------------------
-- Precio real
----------------------------------------------------------------------

local priceCache: { [number]: number | false } = {}

local function showPrice(target: TextLabel, passId: number)
	if passId == 0 then
		target.Text = Lang.tr("Sin configurar")
		return
	end
	task.spawn(function()
		if priceCache[passId] == nil then
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfo(passId, Enum.InfoType.GamePass)
			end)
			priceCache[passId] = if ok and info and type(info.PriceInRobux) == "number" then info.PriceInRobux else false
		end
		local price = priceCache[passId]
		target.Text = if price then "R$ " .. tostring(price) else "R$ ?"
	end)
end

----------------------------------------------------------------------
-- Estado
----------------------------------------------------------------------

local function refresh()
	for passName, b in buyButtons do
		local has = player:GetAttribute("Pass_" .. passName) == true
		b.Text = if has then Lang.tr("Lo tienes") else Lang.tr("Comprar")
		b.BackgroundColor3 = if has then COLORS.Off else COLORS.Buy
		ownedBadges[passName].Visible = has
	end
end

----------------------------------------------------------------------
-- Construccion
----------------------------------------------------------------------

local function card(parent: Instance, index: number, count: number, entry)
	local passName = entry.Pass
	local info = Config.GamePassInfo[passName]
	local gap = 0.018
	local width = (1 - gap * (count - 1)) / count
	local c = frame(parent, "Card_" .. passName, UDim2.fromScale(width, 1), UDim2.fromScale((width + gap) * (index - 1), 0), COLORS.Panel)
	corner(c, 0.07)
	stroke(c, ACCENT, 0.45, 1.5)

	-- Modelo 3D girando sobre un "terciopelo" oscuro
	local stage = frame(c, "Stage", UDim2.fromScale(0.92, 0.44), UDim2.fromScale(0.04, 0.03), Color3.fromRGB(58, 16, 26))
	corner(stage, 0.1)
	local viewport = NativeUI.viewport(stage, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0))
	local model = HeldModels.build(entry.ModelId)
	if model then
		NativeUI.showModel(viewport, model, window, 1.05)
	end
	-- "Lo tienes": sello en la esquina del escenario
	local badge = label(stage, "Owned", UDim2.fromScale(0.42, 0.2), UDim2.fromScale(0.56, 0.04), 14, {
		Text = "✓ " .. Lang.tr("Lo tienes"),
		TextColor3 = COLORS.Good,
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Right,
		Visible = false,
	})
	ownedBadges[passName] = badge

	label(c, "Name", UDim2.fromScale(0.92, 0.09), UDim2.fromScale(0.04, 0.49), 22, {
		Text = Lang.tr(info.DisplayName),
		TextColor3 = COLORS.Gold,
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	label(c, "Description", UDim2.fromScale(0.92, 0.25), UDim2.fromScale(0.04, 0.59), 14, {
		Text = Lang.tr(info.Description),
		Font = Enum.Font.Gotham,
		TextColor3 = COLORS.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
	})
	local price = label(c, "Price", UDim2.fromScale(0.4, 0.1), UDim2.fromScale(0.04, 0.86), 20, {
		TextColor3 = COLORS.Gold,
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	showPrice(price, Config.GamePasses[passName] or 0)
	local b = button(c, "Buy", UDim2.fromScale(0.5, 0.11), UDim2.fromScale(0.46, 0.855), COLORS.Buy, 18)
	b.Activated:Connect(function()
		if player:GetAttribute("Pass_" .. passName) ~= true then
			Remotes.event("RequestBuyPass"):FireServer(passName)
		end
	end)
	buyButtons[passName] = b
end

local function build(gui: ScreenGui)
	local w, _diamonds, close, plus = NativeUI.window(gui, Lang.tr("VITRINA PREMIUM"), ACCENT, Lang.tr("Del conserje · se paga con Robux · para siempre"))
	window = w
	close.Activated:Connect(function()
		PremiumShopUI.Close()
	end)
	-- En el mall la camara va en primera persona con el raton bloqueado: un boton Modal
	-- visible lo suelta mientras la ventana esta abierta (si no, en PC no se puede comprar)
	close.Modal = true
	-- (aqui no se venden diamantes: sin la pastilla del lobby)
	local wallet = plus.Parent
	if wallet and wallet:IsA("GuiObject") then
		wallet.Visible = false
	end

	local passes = Config.PremiumShop.Passes
	local row = frame(window, "Cards", UDim2.fromScale(1, 0.74), UDim2.fromScale(0, 0.12))
	for i, entry in passes do
		card(row, i, #passes, entry)
	end
	label(window, "Note", UDim2.fromScale(1, 0.1), UDim2.fromScale(0, 0.885), 15, {
		Text = Lang.tr("Es para siempre, en todas tus partidas. La pistola y la escopeta llegan al momento si es de noche; si no, al empezar la noche."),
		Font = Enum.Font.GothamBold,
		TextColor3 = COLORS.Dim,
		TextWrapped = true,
	})
end

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------

function PremiumShopUI.Open(position: Vector3?)
	if not window then
		return
	end
	counterPosition = position
	refresh()
	window.Visible = true
end

function PremiumShopUI.Close()
	if window then
		window.Visible = false
	end
	counterPosition = nil
end

function PremiumShopUI.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "PremiumShopUI"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 7
	gui.Parent = player:WaitForChild("PlayerGui")
	build(gui)

	Remotes.event("OpenPremiumShop").OnClientEvent:Connect(PremiumShopUI.Open)
	for _, entry in Config.PremiumShop.Passes do
		player:GetAttributeChangedSignal("Pass_" .. entry.Pass):Connect(function()
			if window.Visible then
				refresh()
			end
		end)
	end

	-- Cerrar si te alejas de la vitrina o mueres
	RunService.Heartbeat:Connect(function()
		if not window.Visible or not counterPosition then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not humanoid or humanoid.Health <= 0
			or (root.Position - counterPosition).Magnitude > Config.ShopRange + 2 then
			PremiumShopUI.Close()
		end
	end)
end

return PremiumShopUI
