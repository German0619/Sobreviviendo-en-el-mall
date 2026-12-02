-- NoteReader (lobby y mall): muestra una nota del antiguo vigilante (Config.Notes) como
-- una pagina vieja: papel amarillento con bordes oscurecidos, renglones gastados, manchas
-- de cafe, cinta adhesiva, letra a mano con la fecha (1997-98) y, en algunas, lo que
-- anoto en el margen otro que la encontro años despues, con otro boligrafo.
-- No tiene Start: lo usan client/NotesFX (al recogerla en el mall) y client/NotesBook
-- (BESTIARIO > NOTAS en el lobby). Se cierra tocando fuera o el boton.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Lang = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Lang)
local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local player = Players.LocalPlayer

local NoteReader = {}

local PAPER_LIGHT = Color3.fromRGB(236, 222, 182)
local PAPER_DARK = Color3.fromRGB(198, 172, 118)
local INK = Color3.fromRGB(44, 36, 58) -- tinta azul-negra vieja
local MARGIN_INK = Color3.fromRGB(150, 32, 30) -- el boligrafo rojo de otro
local STAIN = Color3.fromRGB(120, 82, 40)
local LINE = Color3.fromRGB(110, 128, 160)

local gui: ScreenGui? = nil
local token = 0

local function make(className: string, props: { [string]: any }, parent: Instance?): any
	local inst = Instance.new(className)
	for k, v in props do
		(inst :: any)[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function text(parent: Instance, props: { [string]: any }, maxSize: number): TextLabel
	local l = make("TextLabel", {
		BackgroundTransparency = 1,
		TextScaled = true,
		TextWrapped = true,
		TextColor3 = INK,
		Font = Enum.Font.IndieFlower,
	}, parent)
	for k, v in props do
		(l :: any)[k] = v
	end
	make("UITextSizeConstraint", { MaxTextSize = maxSize, MinTextSize = 8 }, l)
	return l
end

-- Numero estable por nota (para que cada pagina tenga siempre sus mismas manchas)
local function seedOf(id: string): number
	local n = 0
	for i = 1, #id do
		n = (n * 31 + string.byte(id, i)) % 100000
	end
	return n
end

local function close()
	token += 1
	local current = gui
	gui = nil
	if current then
		local page = current:FindFirstChild("Page", true) :: Frame?
		if page then
			TweenService:Create(page, TweenInfo.new(0.2), { Position = UDim2.fromScale(0.5, 0.56) }):Play()
		end
		task.delay(0.2, function()
			current:Destroy()
		end)
	end
end

function NoteReader.IsOpen(): boolean
	return gui ~= nil
end

function NoteReader.Close()
	close()
end

-- Abre la nota id. pageNumber: su numero en el diario (1..12).
function NoteReader.Show(id: string)
	local entry = Config.Notes.Entries[id]
	if not entry then
		return
	end
	close()
	token += 1
	local pageNumber = table.find(Config.Notes.Order, id) or 0
	local rng = Random.new(seedOf(id))

	local screen = make("ScreenGui", {
		Name = "NoteReader",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 20,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	gui = screen

	-- Fondo oscuro: tocarlo cierra
	local scrim = make("TextButton", {
		Name = "Scrim",
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.4,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	}, screen)
	scrim.Activated:Connect(close)

	-- La pagina
	local page = make("Frame", {
		Name = "Page",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromScale(0.5, 0.84),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Rotation = rng:NextNumber(-2.5, 2.5),
		Active = true,
	}, screen)
	make("UIAspectRatioConstraint", { AspectRatio = 0.74 }, page)
	make("UISizeConstraint", { MaxSize = Vector2.new(520, 700) }, page)
	make("UICorner", { CornerRadius = UDim.new(0.012, 0) }, page)
	make("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, PAPER_LIGHT),
			ColorSequenceKeypoint.new(0.6, PAPER_LIGHT:Lerp(PAPER_DARK, 0.35)),
			ColorSequenceKeypoint.new(1, PAPER_DARK),
		}),
	}, page)

	-- Bordes quemados por los años (oscurecido hacia los cuatro lados)
	for _, rotation in { 0, 90 } do
		local edge = make("Frame", {
			Name = "Aged",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.fromRGB(110, 76, 36),
			BorderSizePixel = 0,
			ZIndex = 2,
		}, page)
		make("UICorner", { CornerRadius = UDim.new(0.012, 0) }, edge)
		make("UIGradient", {
			Rotation = rotation,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.45),
				NumberSequenceKeypoint.new(0.12, 0.92),
				NumberSequenceKeypoint.new(0.88, 0.92),
				NumberSequenceKeypoint.new(1, 0.45),
			}),
		}, edge)
	end

	-- Renglones gastados y la linea roja del margen
	for i = 1, 15 do
		make("Frame", {
			Name = "Rule",
			Position = UDim2.fromScale(0.04, 0.2 + (i - 1) * 0.048),
			Size = UDim2.new(0.92, 0, 0, 1),
			BackgroundColor3 = LINE,
			BackgroundTransparency = 0.72 + rng:NextNumber(0, 0.15),
			BorderSizePixel = 0,
			ZIndex = 2,
		}, page)
	end
	make("Frame", {
		Name = "MarginLine",
		Position = UDim2.fromScale(0.12, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = Color3.fromRGB(190, 80, 80),
		BackgroundTransparency = 0.6,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, page)

	-- Manchas de cafe (aros y gotas), siempre las mismas en cada nota
	for _ = 1, 2 do
		local size = rng:NextNumber(0.16, 0.26)
		local ring = make("Frame", {
			Name = "CoffeeRing",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(rng:NextNumber(0.2, 0.85), rng:NextNumber(0.25, 0.9)),
			Size = UDim2.fromScale(size, size * 0.74),
			BackgroundColor3 = STAIN,
			BackgroundTransparency = 0.9,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, page)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, ring)
		make("UIStroke", { Color = STAIN, Thickness = 2.5, Transparency = 0.72 }, ring)
	end
	for _ = 1, 3 do
		local s = rng:NextNumber(0.02, 0.05)
		local drop = make("Frame", {
			Name = "Drop",
			Position = UDim2.fromScale(rng:NextNumber(0.1, 0.9), rng:NextNumber(0.1, 0.95)),
			Size = UDim2.fromScale(s, s * 0.74),
			BackgroundColor3 = STAIN,
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, page)
		make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, drop)
	end

	-- Cinta adhesiva amarillenta arriba
	make("Frame", {
		Name = "Tape",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.005),
		Size = UDim2.fromScale(0.28, 0.06),
		Rotation = rng:NextNumber(-6, 6),
		BackgroundColor3 = Color3.fromRGB(240, 232, 190),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ZIndex = 6,
	}, page)

	-- Texto: fecha, titulo y la nota
	text(page, {
		Name = "Date",
		Position = UDim2.fromScale(0.5, 0.06),
		Size = UDim2.fromScale(0.45, 0.05),
		Text = Lang.tr(entry.Date),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTransparency = 0.25,
		ZIndex = 5,
	}, 22)
	text(page, {
		Name = "Title",
		Position = UDim2.fromScale(0.15, 0.115),
		Size = UDim2.fromScale(0.75, 0.07),
		Text = Lang.tr(entry.Title),
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.PermanentMarker,
		TextTransparency = 0.12,
		ZIndex = 5,
	}, 30)
	text(page, {
		Name = "Body",
		Position = UDim2.fromScale(0.15, 0.2),
		Size = UDim2.fromScale(0.78, 0.6),
		Text = Lang.tr(entry.Text),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextTransparency = 0.08,
		LineHeight = 1.15,
		ZIndex = 5,
	}, 28)
	if entry.Margin then
		text(page, {
			Name = "Margin",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.62, 0.86),
			Size = UDim2.fromScale(0.62, 0.08),
			Rotation = rng:NextNumber(-9, -4),
			Text = Lang.tr(entry.Margin),
			TextColor3 = MARGIN_INK,
			Font = Enum.Font.PatrickHand,
			TextTransparency = 0.05,
			ZIndex = 5,
		}, 26)
	end
	text(page, {
		Name = "PageNumber",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.fromScale(0.5, 0.975),
		Size = UDim2.fromScale(0.3, 0.04),
		-- (la secreta no es del diario: sin numero)
		Text = if pageNumber > 0 then string.format("— %d —", pageNumber) else "",
		TextTransparency = 0.4,
		ZIndex = 5,
	}, 18)

	-- Boton de cerrar bajo la pagina
	local closeButton = make("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 10),
		Size = UDim2.fromScale(0.36, 0.07),
		BackgroundColor3 = Color3.fromRGB(28, 30, 46),
		BackgroundTransparency = 0.1,
		Font = Enum.Font.GothamBold,
		Text = Lang.tr("Cerrar"),
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		ZIndex = 7,
	}, page)
	make("UICorner", { CornerRadius = UDim.new(0.3, 0) }, closeButton)
	make("UITextSizeConstraint", { MaxTextSize = 20 }, closeButton)
	make("UIPadding", { PaddingTop = UDim.new(0.2, 0), PaddingBottom = UDim.new(0.2, 0) }, closeButton)
	closeButton.Activated:Connect(close)

	screen.Parent = player:WaitForChild("PlayerGui")
	-- Entra desde abajo
	page.Position = UDim2.fromScale(0.5, 0.6)
	TweenService:Create(page, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.fromScale(0.5, 0.5),
	}):Play()
end

return NoteReader
