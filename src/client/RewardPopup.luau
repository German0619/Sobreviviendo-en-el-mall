-- RewardPopup (solo en el lobby): ventana "¡PREMIO!" al parar una ruleta de la plaza.
--
-- La abre LobbyRoulettes cuando la rueda que giraste se detiene (solo a quien giro).
--   Skin   el objeto en 3D con la skin que salio, girando, su rareza y si es nueva o
--          repetida (+diamantes). Si es nueva, boton EQUIPAR.
--   Clase  el busto de tu avatar, la clase que te toco, su rareza y su descripcion.
-- Detras, rayos de luz del color de la rareza; las miticas con borde arcoiris.
-- Se cierra con el boton o tocando fuera. Suena Config.Sounds.Roulette.Win al abrirse.
-- No tiene Start: se crea la primera vez.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)
local HeldModels = require(Shared.HeldModels)
local NativeUI = require(script.Parent.NativeUI)

local COLORS = NativeUI.COLORS
local label, button, frame, corner, stroke = NativeUI.label, NativeUI.button, NativeUI.frame, NativeUI.corner, NativeUI.stroke

local RewardPopup = {}

local player = Players.LocalPlayer
local DIAMOND = "💎"
local WHITE = Color3.new(1, 1, 1)
local W, H = 440, 520 -- tamano de diseno de la tarjeta (se escala a la pantalla)
local RAYS = 14

export type Reward = {
	Kind: string, -- "Skin" o "Class"
	Rarity: string?,
	ItemId: string?, -- objeto (Skin)
	SkinId: string?, -- skin (Skin)
	ClassName: string?, -- clase (Class)
	Duplicate: boolean?, -- skin repetida (se devolvieron diamantes)
}

local gui: ScreenGui
local scrim: TextButton
local holder: Frame -- tarjeta + rayos (lo que se escala)
local holderScale: UIScale
local rays: Frame
local card: Frame
local cardStroke: UIStroke
local rainbow: UIGradient
local kicker: TextLabel
local viewport: ViewportFrame
local avatar: ImageLabel
local rarityChip: Frame
local rarityText: TextLabel
local nameLabel: TextLabel
local detailLabel: TextLabel
local equipButton: TextButton
local closeButton: TextButton
local current: Reward? = nil
local mythic = false
local winSound: Sound

-- Mayusculas con tildes (string.upper solo cambia las letras ASCII)
local function upper(s: string): string
	s = string.upper(s)
	for lower, up in { ["á"] = "Á", ["é"] = "É", ["í"] = "Í", ["ó"] = "Ó", ["ú"] = "Ú", ["ñ"] = "Ñ" } do
		s = string.gsub(s, lower, up)
	end
	return s
end

-- Escala de la tarjeta: cabe en la pantalla y crece en pantallas grandes / consola
local function fitScale(): number
	local size = gui.AbsoluteSize
	local fit = math.min(size.X * 0.92 / W, size.Y * 0.92 / H)
	return math.clamp(fit, 0.5, if GuiService:IsTenFootInterface() then 1.6 else 1.25)
end

local function close()
	if not holder.Visible then
		return
	end
	current = nil
	TweenService:Create(holderScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = fitScale() * 0.85 }):Play()
	TweenService:Create(scrim, TweenInfo.new(0.15), { BackgroundTransparency = 1 }):Play()
	task.delay(0.15, function()
		if current == nil then
			holder.Visible = false
			scrim.Visible = false
			viewport:ClearAllChildren()
		end
	end)
end

local function build()
	gui = Instance.new("ScreenGui")
	gui.Name = "RewardPopup"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 30 -- por encima de los paneles del lobby
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Sonido de exito (2D: solo lo oye quien gano)
	local def = Config.Sounds.Roulette.Win
	winSound = Instance.new("Sound")
	winSound.Name = "RewardWin"
	winSound.SoundId = def.Id
	winSound.Volume = def.Volume
	winSound.PlaybackSpeed = def.Pitch or 1
	winSound.Parent = gui

	scrim = Instance.new("TextButton")
	scrim.Name = "Scrim"
	scrim.Text = ""
	scrim.AutoButtonColor = false
	scrim.BackgroundColor3 = Color3.new(0, 0, 0)
	scrim.BackgroundTransparency = 1
	scrim.BorderSizePixel = 0
	scrim.Size = UDim2.fromScale(1, 1)
	scrim.Visible = false
	scrim.Parent = gui
	scrim.Activated:Connect(close)

	holder = frame(gui, "Holder", UDim2.fromOffset(W, H), UDim2.fromScale(0.5, 0.5))
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Visible = false
	holderScale = Instance.new("UIScale")
	holderScale.Parent = holder

	-- Rayos de luz detras de la tarjeta (giran despacio)
	rays = frame(holder, "Rays", UDim2.fromOffset(W * 1.9, W * 1.9), UDim2.fromScale(0.5, 0.36))
	rays.AnchorPoint = Vector2.new(0.5, 0.5)
	for i = 1, RAYS do
		local ray = frame(rays, "Ray" .. i, UDim2.new(0, 34, 1, 0), UDim2.fromScale(0.5, 0.5), WHITE)
		ray.AnchorPoint = Vector2.new(0.5, 0.5)
		ray.Rotation = (i - 1) * 180 / RAYS
		local fade = Instance.new("UIGradient")
		fade.Rotation = 90
		fade.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.75),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(0.7, 0.75),
			NumberSequenceKeypoint.new(1, 1),
		})
		fade.Parent = ray
	end

	-- Tarjeta
	card = frame(holder, "Card", UDim2.fromScale(1, 1), UDim2.new(), WHITE)
	NativeUI.cornerPx(card, 18)
	cardStroke = stroke(card, WHITE, 0, 3)
	rainbow = Instance.new("UIGradient")
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 0.75, 1)))
	end
	rainbow.Color = ColorSequence.new(keys)
	rainbow.Enabled = false
	rainbow.Parent = cardStroke

	local title = label(card, "Title", UDim2.new(1, -40, 0, 50), UDim2.fromOffset(20, 14), 44, {
		Text = Lang.tr("¡PREMIO!"),
		FontFace = NativeUI.TITLE_FONT,
	})
	local titleStroke = Instance.new("UIStroke")
	titleStroke.Color = COLORS.Ink
	titleStroke.Thickness = 2.5
	titleStroke.Parent = title
	NativeUI.gradient(title, WHITE, COLORS.Gold)
	kicker = label(card, "Kicker", UDim2.new(1, -40, 0, 20), UDim2.fromOffset(20, 64), 16, {
		TextColor3 = COLORS.Dim,
	})

	-- Escaparate: el objeto en 3D (skins) o el busto del avatar (clases)
	local stage = frame(card, "Stage", UDim2.fromOffset(W - 80, 220), UDim2.fromOffset(40, 94), COLORS.Ink)
	NativeUI.cornerPx(stage, 14)
	stroke(stage, WHITE, 0.85, 1.5)
	viewport = NativeUI.viewport(stage, UDim2.fromScale(1, 1), UDim2.new())
	avatar = Instance.new("ImageLabel")
	avatar.Name = "Avatar"
	avatar.BackgroundTransparency = 1
	avatar.Size = UDim2.fromScale(1, 1)
	avatar.ScaleType = Enum.ScaleType.Fit
	avatar.Parent = stage

	rarityChip, rarityText = NativeUI.chip(card, "Rarity", UDim2.fromOffset(190, 32), UDim2.new(0.5, 0, 0, 298), WHITE, 18)
	rarityChip.AnchorPoint = Vector2.new(0.5, 0)
	rarityChip.ZIndex = 2

	nameLabel = label(card, "Name", UDim2.new(1, -40, 0, 44), UDim2.fromOffset(20, 340), 34, {
		Font = Enum.Font.GothamBlack,
	})
	local nameStroke = Instance.new("UIStroke")
	nameStroke.Color = COLORS.Ink
	nameStroke.Thickness = 2
	nameStroke.Parent = nameLabel
	detailLabel = label(card, "Detail", UDim2.new(1, -60, 0, 44), UDim2.fromOffset(30, 386), 17, {
		Font = Enum.Font.GothamBold,
		RichText = true,
		TextWrapped = true,
	})

	equipButton = button(card, "Equip", UDim2.new(0.5, -28, 0, 56), UDim2.new(0, 20, 1, -76), COLORS.Buy, 24)
	equipButton.Activated:Connect(function()
		local r = current
		if r and r.Kind == "Skin" and r.ItemId and r.SkinId then
			Remotes.event("RequestEquipSkin"):FireServer(r.ItemId, r.SkinId)
			equipButton.Text = Lang.tr("✓ EQUIPADA")
			equipButton.BackgroundColor3 = COLORS.Good:Lerp(COLORS.Window, 0.3)
			task.delay(0.6, close)
		end
	end)
	closeButton = button(card, "Close", UDim2.new(0.5, -28, 0, 56), UDim2.new(0.5, 8, 1, -76), COLORS.Off, 24)
	closeButton.Activated:Connect(close)

	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if holder.Visible then
			holderScale.Scale = fitScale()
		end
	end)

	-- Rayos girando y borde arcoiris (solo con la ventana abierta)
	RunService.RenderStepped:Connect(function(dt)
		if not holder.Visible then
			return
		end
		rays.Rotation = (rays.Rotation + dt * 14) % 360
		if mythic then
			rainbow.Rotation = (rainbow.Rotation + dt * 120) % 360
		end
	end)
end

-- Muestra la ventana con el premio.
function RewardPopup.Show(reward: Reward)
	if not gui then
		build()
	end
	current = reward
	local rarity = if reward.Rarity then Config.Rarities[reward.Rarity] else nil
	local color = if rarity then rarity.Color else COLORS.Gold
	local order = if rarity then rarity.Order else 1
	mythic = reward.Rarity == "Mythic"

	-- Colores de la rareza
	for _, g in card:GetChildren() do
		if g:IsA("UIGradient") then
			g:Destroy()
		end
	end
	NativeUI.gradient(card, color:Lerp(COLORS.Window, 0.62), COLORS.Window)
	cardStroke.Color = if mythic then WHITE else color
	rainbow.Enabled = mythic
	for _, ray in rays:GetChildren() do
		if ray:IsA("Frame") then
			ray.BackgroundColor3 = color:Lerp(WHITE, 0.35)
		end
	end
	rays.Visible = order >= 2 -- las comunes sin rayos: que las raras se noten
	local stage = card:FindFirstChild("Stage") :: Frame
	stage.BackgroundColor3 = color:Lerp(COLORS.Ink, 0.82)
	rarityChip.BackgroundColor3 = color:Lerp(COLORS.Window, 0.7)
	;(rarityChip:FindFirstChildOfClass("UIStroke") :: UIStroke).Color = color
	rarityText.TextColor3 = color:Lerp(WHITE, 0.25)
	rarityText.Text = string.rep("★", order) .. "  " .. (if rarity then upper(Lang.tr(rarity.DisplayName)) else "")
	nameLabel.TextColor3 = color:Lerp(WHITE, 0.15)

	viewport:ClearAllChildren()
	avatar.Visible = false
	viewport.Visible = false
	if reward.Kind == "Skin" and reward.ItemId and reward.SkinId then
		local skin = Config.Skins[reward.SkinId]
		local itemName = Lang.tr(Config.Cosmetics.ItemNames[reward.ItemId] or reward.ItemId)
		kicker.Text = Lang.tr("Ruleta de skins")
		nameLabel.Text = upper(itemName .. " · " .. (if skin then Lang.tr(skin.DisplayName) else reward.SkinId))
		if reward.Duplicate then
			detailLabel.Text = string.format(
				'Ya la tenías: te devolvemos <font color="#%s">+%d %s</font>',
				COLORS.Diamond:ToHex(),
				Config.Cosmetics.DuplicateRefund,
				DIAMOND
			)
		else
			detailLabel.Text = string.format('<font color="#%s">¡Nueva!</font> Ya es tuya. Se luce en tu mano en el mall.', COLORS.Good:ToHex())
		end
		local model = HeldModels.build(reward.ItemId, reward.SkinId)
		if model then
			viewport.Visible = true
			NativeUI.showModel(viewport, model, holder, 0.95)
		end
		equipButton.Visible = not reward.Duplicate
		equipButton.Text = Lang.tr("EQUIPAR")
		equipButton.BackgroundColor3 = COLORS.Buy
		closeButton.Text = if reward.Duplicate then Lang.tr("¡GENIAL!") else Lang.tr("CERRAR")
		closeButton.Size = if reward.Duplicate then UDim2.new(1, -40, 0, 56) else UDim2.new(0.5, -28, 0, 56)
		closeButton.Position = if reward.Duplicate then UDim2.new(0, 20, 1, -76) else UDim2.new(0.5, 8, 1, -76)
		closeButton.BackgroundColor3 = if reward.Duplicate then COLORS.Buy else COLORS.Off
	else
		local class = if reward.ClassName then Config.Classes[reward.ClassName] else nil
		kicker.Text = Lang.tr("Ruleta de clases")
		nameLabel.Text = upper(Lang.tr("Ahora eres ") .. (if class then Lang.tr(class.DisplayName) else (reward.ClassName or "")))
		detailLabel.Text = if class then Lang.tr(class.Description) else ""
		avatar.Image = string.format("rbxthumb://type=AvatarBust&id=%d&w=420&h=420", player.UserId)
		avatar.Visible = true
		equipButton.Visible = false
		closeButton.Text = Lang.tr("¡GENIAL!")
		closeButton.Size = UDim2.new(1, -40, 0, 56)
		closeButton.Position = UDim2.new(0, 20, 1, -76)
		closeButton.BackgroundColor3 = COLORS.Buy
	end

	winSound.TimePosition = 0
	winSound:Play()

	-- Entrada con rebote
	local target = fitScale()
	holderScale.Scale = target * 0.4
	scrim.BackgroundTransparency = 1
	scrim.Visible = true
	holder.Visible = true
	TweenService:Create(holderScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = target }):Play()
	TweenService:Create(scrim, TweenInfo.new(0.25), { BackgroundTransparency = 0.45 }):Play()
end

function RewardPopup.IsOpen(): boolean
	return gui ~= nil and holder.Visible
end

return RewardPopup
