-- NativeUI: piezas de interfaz del lobby (paneles de clases, tienda...).
--
-- Todo se dimensiona en Scale con limites (UITextSizeConstraint,
-- UISizeConstraint), asi que los paneles se ven proporcionados igual en PC,
-- telefono, tableta y consola. No tiene Start: lo usan otros modulos.
--
-- Estilo "escaparate del mall": las ventanas llevan una marquesina arriba (banda del
-- color del puesto con bombillas que titilan, titulo en cursiva como los letreros de
-- la plaza), fondo oscurecido detras y una pequena animacion al abrirse.

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local NativeUI = {}

NativeUI.COLORS = {
	Window = Color3.fromRGB(16, 17, 28),
	Panel = Color3.fromRGB(28, 30, 46),
	Row = Color3.fromRGB(34, 36, 54),
	RowSelected = Color3.fromRGB(58, 60, 92),
	Text = Color3.fromRGB(255, 255, 255),
	Dim = Color3.fromRGB(170, 174, 200),
	Good = Color3.fromRGB(110, 230, 140),
	Bad = Color3.fromRGB(255, 120, 120),
	Buy = Color3.fromRGB(60, 170, 90),
	Off = Color3.fromRGB(70, 72, 90),
	Gold = Color3.fromRGB(255, 205, 80),
	Diamond = Color3.fromRGB(120, 220, 255),
	Ink = Color3.fromRGB(8, 9, 16), -- contornos de texto y huecos hundidos
	Locked = Color3.fromRGB(45, 48, 70), -- boton de algo que no te alcanza
	Close = Color3.fromRGB(190, 55, 70),
}
local COLORS = NativeUI.COLORS

-- Titulos: la misma letra gruesa de los letreros de la plaza, en cursiva
NativeUI.TITLE_FONT = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)

local WHITE = Color3.new(1, 1, 1)

function NativeUI.corner(parent: Instance, scale: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(scale, 0)
	c.Parent = parent
end

-- Esquina en pixeles (para que dos piezas encajen con el mismo radio)
function NativeUI.cornerPx(parent: Instance, px: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = parent
end

function NativeUI.stroke(parent: Instance, color: Color3, transparency: number, thickness: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Transparency = transparency
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

-- Degradado de dos colores (rotation 90 = de arriba a abajo)
function NativeUI.gradient(parent: Instance, from: Color3, to: Color3, rotation: number?): UIGradient
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(from, to)
	g.Rotation = rotation or 90
	g.Parent = parent
	return g
end

-- Texto escalado con tope de tamano. props: propiedades extra del TextLabel.
function NativeUI.label(parent: Instance, name: string, size: UDim2, position: UDim2, maxSize: number, props: { [string]: any }?): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Size = size
	l.Position = position
	l.Font = Enum.Font.GothamBold
	l.TextColor3 = COLORS.Text
	l.TextScaled = true
	l.Text = ""
	for k, v in props or {} do
		(l :: any)[k] = v
	end
	l.Parent = parent
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = maxSize
	limit.MinTextSize = 9
	limit.Parent = l
	-- Minimo adaptado a la caja: en el movil hay cajas de menos de 9 px de alto (todo va
	-- en escala) y con minimo 9 el texto se desbordaba encima de lo de al lado. El minimo
	-- baja hasta el alto de la caja y, si aun asi no cabe a lo ancho, un punto mas (nunca
	-- menos de 6). En PC las cajas son grandes y se queda en 9.
	local function fitMin()
		local h = l.AbsoluteSize.Y
		if h > 0 then
			limit.MinTextSize = math.clamp(math.floor(h), 6, 9)
		end
	end
	l:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitMin)
	l:GetPropertyChangedSignal("Text"):Connect(fitMin)
	l:GetPropertyChangedSignal("TextFits"):Connect(function()
		if not l.TextFits and limit.MinTextSize > 6 then
			limit.MinTextSize -= 1
		end
	end)
	return l
end

-- Contenedor de una cuadricula de tarjetas que se desliza cuando no cabe: en pantallas
-- bajas (movil tumbado) cada fila mide al menos minRow px y la lista se desplaza; si cabe,
-- no se mueve. Los hijos (y su UIGridLayout en escala) se miden contra el lienzo.
function NativeUI.scrollGrid(parent: Instance, name: string, size: UDim2, position: UDim2, rows: number, minRow: number?): ScrollingFrame
	local grid = Instance.new("ScrollingFrame")
	grid.Name = name
	grid.Size = size
	grid.Position = position
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ScrollBarThickness = 0
	grid.ScrollBarImageColor3 = COLORS.Dim
	grid.ScrollingDirection = Enum.ScrollingDirection.Y
	grid.CanvasSize = UDim2.fromScale(0, 1)
	grid.Parent = parent
	local min = minRow or 46
	local function fitCanvas()
		local height = grid.AbsoluteSize.Y
		if height <= 0 then
			return
		end
		local factor = math.max(1, min * rows * 1.1 / height)
		grid.CanvasSize = UDim2.fromScale(0, factor)
		grid.ScrollBarThickness = if factor > 1 then 4 else 0
	end
	fitCanvas()
	grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitCanvas)
	return grid
end

-- Al pasar el raton crece un poco y al pulsar se hunde (en tactil solo lo segundo).
local function pressFeedback(b: GuiButton)
	local scale = Instance.new("UIScale")
	scale.Parent = b
	local info = TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local hovered = false
	local function to(value: number)
		TweenService:Create(scale, info, { Scale = value }):Play()
	end
	b.MouseEnter:Connect(function()
		hovered = true
		to(1.03)
	end)
	b.MouseLeave:Connect(function()
		hovered = false
		to(1)
	end)
	b.MouseButton1Down:Connect(function()
		to(0.95)
	end)
	b.MouseButton1Up:Connect(function()
		to(if hovered then 1.03 else 1)
	end)
end

function NativeUI.button(parent: Instance, name: string, size: UDim2, position: UDim2, color: Color3, maxSize: number): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size = size
	b.Position = position
	b.BackgroundColor3 = color
	b.AutoButtonColor = true
	b.Font = Enum.Font.GothamBlack
	b.TextColor3 = COLORS.Text
	b.TextScaled = true
	b.Text = ""
	b.Parent = parent
	NativeUI.corner(b, 0.22)
	-- Luz de arriba: el color del boton (que cambian los paneles) queda con volumen
	NativeUI.gradient(b, WHITE, Color3.fromRGB(185, 188, 200))
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = maxSize
	limit.MinTextSize = 9
	limit.Parent = b
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0.16, 0)
	padding.PaddingBottom = UDim.new(0.16, 0)
	padding.PaddingLeft = UDim.new(0.04, 0)
	padding.PaddingRight = UDim.new(0.04, 0)
	padding.Parent = b
	pressFeedback(b)
	return b
end

-- Frame transparente, o con fondo si se pasa color.
function NativeUI.frame(parent: Instance, name: string, size: UDim2, position: UDim2, color: Color3?): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.Size = size
	f.Position = position
	f.BackgroundColor3 = color or COLORS.Panel
	f.BackgroundTransparency = if color then 0 else 1
	f.BorderSizePixel = 0
	f.Parent = parent
	return f
end

-- Medallon con un emoji (icono de mejora, de seccion...). Cuadrado: se ajusta al alto.
function NativeUI.medallion(parent: Instance, name: string, size: UDim2, position: UDim2, icon: string, color: Color3): Frame
	local m = NativeUI.frame(parent, name, size, position, WHITE)
	NativeUI.corner(m, 0.3)
	NativeUI.gradient(m, color:Lerp(COLORS.Window, 0.35), color:Lerp(COLORS.Window, 0.75), 135)
	NativeUI.stroke(m, color, 0.25, 2)
	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.DominantAxis = Enum.DominantAxis.Height
	aspect.Parent = m
	NativeUI.label(m, "Icon", UDim2.fromScale(0.66, 0.66), UDim2.fromScale(0.17, 0.17), 60, { Text = icon })
	return m
end

-- Pastilla pequena con texto (nivel, etiqueta...). Devuelve el marco y su texto.
function NativeUI.chip(parent: Instance, name: string, size: UDim2, position: UDim2, color: Color3, maxSize: number): (Frame, TextLabel)
	local c = NativeUI.frame(parent, name, size, position, color:Lerp(COLORS.Window, 0.7))
	NativeUI.corner(c, 0.5)
	NativeUI.stroke(c, color, 0.45, 1.5)
	local t = NativeUI.label(c, "Text", UDim2.fromScale(0.86, 0.72), UDim2.fromScale(0.07, 0.14), maxSize, {
		Font = Enum.Font.GothamBlack,
		TextColor3 = color:Lerp(WHITE, 0.25),
	})
	return c, t
end

-- Barra por segmentos (niveles, unidades guardadas). Se pinta con NativeUI.setMeter.
function NativeUI.meter(parent: Instance, name: string, size: UDim2, position: UDim2, segments: number): Frame
	local m = NativeUI.frame(parent, name, size, position)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Padding = UDim.new(0, 3)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = m
	for n = 1, segments do
		local seg = NativeUI.frame(m, tostring(n), UDim2.new(1 / segments, -3, 1, 0), UDim2.new(), COLORS.Ink)
		seg.LayoutOrder = n
		NativeUI.corner(seg, 0.35)
		NativeUI.stroke(seg, WHITE, 0.92, 1)
		local glow = NativeUI.gradient(seg, WHITE, Color3.fromRGB(170, 170, 170))
		glow.Enabled = false
	end
	return m
end

function NativeUI.setMeter(m: Frame, filled: number, color: Color3)
	for _, seg in m:GetChildren() do
		local n = tonumber(seg.Name)
		if n and seg:IsA("Frame") then
			local on = n <= filled
			seg.BackgroundColor3 = if on then color else COLORS.Ink
			local s = seg:FindFirstChildOfClass("UIStroke")
			if s then
				s.Color = if on then color:Lerp(WHITE, 0.5) else WHITE
				s.Transparency = if on then 0.3 else 0.92
			end
			local g = seg:FindFirstChildOfClass("UIGradient")
			if g then
				g.Enabled = on
			end
		end
	end
end

-- Cinta de precaucion amarilla y negra (rayas a 45 grados con baldosas de degradado).
function NativeUI.hazard(parent: Instance, name: string, size: UDim2, position: UDim2): Frame
	local strip = NativeUI.frame(parent, name, size, position)
	strip.ClipsDescendants = true
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.Parent = strip
	local Y, K = Color3.fromRGB(255, 190, 40), Color3.fromRGB(20, 20, 24)
	-- Dos franjas de cada color por baldosa: asi las rayas siguen de una baldosa a otra
	local seq = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Y),
		ColorSequenceKeypoint.new(0.25, Y),
		ColorSequenceKeypoint.new(0.2501, K),
		ColorSequenceKeypoint.new(0.5, K),
		ColorSequenceKeypoint.new(0.5001, Y),
		ColorSequenceKeypoint.new(0.75, Y),
		ColorSequenceKeypoint.new(0.7501, K),
		ColorSequenceKeypoint.new(1, K),
	})
	for i = 1, 150 do -- de sobra para el ancho maximo; lo que sobra se recorta
		local tile = NativeUI.frame(strip, "T" .. i, UDim2.fromScale(1, 1), UDim2.new(), WHITE)
		local aspect = Instance.new("UIAspectRatioConstraint")
		aspect.DominantAxis = Enum.DominantAxis.Height
		aspect.Parent = tile
		local g = Instance.new("UIGradient")
		g.Color = seq
		g.Rotation = 45
		g.Parent = tile
	end
	return strip
end

----------------------------------------------------------------------
-- Cuadricula de tarjetas que no se aprieta
----------------------------------------------------------------------

-- Escala total de los UIScale por encima (la ventana crece en pantallas grandes).
-- Sirve para pasar AbsoluteSize (pixeles de pantalla) a unidades de diseno.
function NativeUI.scaleOf(inst: Instance): number
	local s = 1
	local node: Instance? = inst
	while node do
		local ui = node:FindFirstChildOfClass("UIScale")
		if ui then
			s *= ui.Scale
		end
		node = node.Parent
	end
	return s
end

-- Cuadricula con desplazamiento: cada tarjeta mide al menos MinWidth x MinHeight
-- (unidades de diseno). Si caben todas, se estiran para llenar el hueco; si no, la
-- cuadricula se desplaza en vertical en vez de aplastarlas (telefonos pequenos).
-- opts: Columns (maximo de columnas), MinWidth, MinHeight, Gap.
function NativeUI.cardGrid(parent: Instance, name: string, size: UDim2, position: UDim2, opts: { [string]: number }): ScrollingFrame
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = name
	scroll.Size = size
	scroll.Position = position
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 6
	scroll.ScrollBarImageColor3 = Color3.fromRGB(200, 204, 222)
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new()
	scroll.Parent = parent
	local layout = Instance.new("UIGridLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll
	local gap = opts.Gap or 12
	layout.CellPadding = UDim2.fromOffset(gap, gap)

	local function relayout()
		local s = NativeUI.scaleOf(scroll)
		local w, h = scroll.AbsoluteSize.X / s, scroll.AbsoluteSize.Y / s
		if w <= 0 or h <= 0 then
			return
		end
		local count = 0
		for _, c in scroll:GetChildren() do
			if c:IsA("GuiObject") then
				count += 1
			end
		end
		count = math.max(count, 1)
		local cols = math.clamp(math.floor((w + gap) / ((opts.MinWidth or 260) + gap)), 1, opts.Columns or 2)
		local rows = math.ceil(count / cols)
		local cellH = (h - gap * (rows - 1)) / rows
		local scrolls = cellH < (opts.MinHeight or 120)
		if scrolls then
			cellH = opts.MinHeight or 120
			w -= 10 -- sitio para la barra
		end
		local cellW = (w - gap * (cols - 1)) / cols
		layout.CellSize = UDim2.fromOffset(math.floor(cellW), math.floor(cellH))
	end
	scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
	scroll.ChildAdded:Connect(function()
		task.defer(relayout)
	end)
	task.defer(relayout)
	return scroll
end

----------------------------------------------------------------------
-- Vista previa 3D que gira (objetos de la taquilla...)
----------------------------------------------------------------------

type Spinner = { Window: GuiObject, Model: Model, Center: Vector3 }
local spinners: { [ViewportFrame]: Spinner } = {}
local spinLoop: RBXScriptConnection? = nil

function NativeUI.viewport(parent: Instance, size: UDim2, position: UDim2): ViewportFrame
	local v = Instance.new("ViewportFrame")
	v.Name = "Preview"
	v.Size = size
	v.Position = position
	v.BackgroundTransparency = 1
	v.Ambient = Color3.fromRGB(170, 170, 185)
	v.LightColor = Color3.fromRGB(255, 250, 240)
	v.LightDirection = Vector3.new(-0.6, -1, -0.5)
	v.Parent = parent
	return v
end

-- Pone el modelo en el ViewportFrame, encuadrado, y lo hace girar mientras la
-- ventana `window` este visible. zoom > 1 lo aleja (por defecto 1.15).
function NativeUI.showModel(viewport: ViewportFrame, model: Model, window: GuiObject, zoom: number?)
	spinners[viewport] = nil
	viewport:ClearAllChildren()
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CastShadow = false
		end
	end
	model:PivotTo(CFrame.identity)
	local cf, size = model:GetBoundingBox()
	local radius = math.max(size.Magnitude / 2, 0.5)
	model.Parent = viewport
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	local distance = radius / math.tan(math.rad(15)) * (zoom or 1.15)
	camera.CFrame = CFrame.lookAt(Vector3.new(0, radius * 0.45, distance), Vector3.zero)
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	spinners[viewport] = { Window = window, Model = model, Center = cf.Position }

	if not spinLoop then
		spinLoop = RunService.RenderStepped:Connect(function()
			local t = os.clock()
			for _, s in spinners do
				if s.Window.Visible then
					s.Model:PivotTo(CFrame.Angles(0, t * 0.8, 0) * CFrame.Angles(math.rad(-12), 0, 0) * CFrame.new(-s.Center))
				end
			end
		end)
	end
end

----------------------------------------------------------------------
-- Ventana
----------------------------------------------------------------------

local PAD_X, PAD_Y = 0.018, 0.025 -- relleno de la ventana (escala de su tamano)
local RADIUS = 16 -- radio de las esquinas de la ventana, en pixeles
local BULBS = 34

-- Bombillas de las marquesinas: se alternan como las de un letrero de feria
local marquees: { { Window: GuiObject, Bulbs: { Frame } } } = {}
task.spawn(function()
	local phase = 0
	while true do
		task.wait(0.45)
		phase = 1 - phase
		for _, m in marquees do
			if m.Window.Visible then
				for i, bulb in m.Bulbs do
					bulb.BackgroundTransparency = if i % 2 == phase then 0 else 0.65
				end
			end
		end
	end
end)

-- Ventana centrada (oculta) con marquesina: titulo, subtitulo opcional, diamantes y X.
-- Devuelve window, diamondsLabel, closeButton, plusButton.
function NativeUI.window(gui: ScreenGui, title: string, accent: Color3, subtitle: string?)
	-- Fondo oscurecido: centra la atencion y tocarlo cierra la ventana
	local scrim = Instance.new("TextButton")
	scrim.Name = "Scrim"
	scrim.Text = ""
	scrim.AutoButtonColor = false
	scrim.BackgroundColor3 = Color3.new(0, 0, 0)
	scrim.BackgroundTransparency = 1
	scrim.BorderSizePixel = 0
	scrim.Position = UDim2.fromScale(-0.25, -0.25) -- cubre tambien la franja de los botones de Roblox
	scrim.Size = UDim2.fromScale(1.5, 1.5)
	scrim.ZIndex = 0
	scrim.Visible = false
	scrim.Parent = gui

	local window = Instance.new("Frame")
	window.Name = "Window"
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromScale(0.97, 0.94)
	window.BackgroundColor3 = WHITE
	window.BackgroundTransparency = 0.02
	window.Visible = false
	window.Active = true
	window.Parent = gui
	NativeUI.cornerPx(window, RADIUS)
	NativeUI.gradient(window, accent:Lerp(COLORS.Window, 0.88), COLORS.Window)
	local border = NativeUI.stroke(window, WHITE, 0, 2.5)
	local borderGlow = Instance.new("UIGradient")
	borderGlow.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, accent),
		ColorSequenceKeypoint.new(0.5, accent:Lerp(WHITE, 0.45)),
		ColorSequenceKeypoint.new(1, accent:Lerp(COLORS.Window, 0.5)),
	})
	borderGlow.Rotation = 90
	borderGlow.Parent = border
	local limits = Instance.new("UISizeConstraint")
	limits.MaxSize = Vector2.new(980, 600)
	limits.Parent = window
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(PAD_Y, 0)
	padding.PaddingBottom = UDim.new(PAD_Y, 0)
	padding.PaddingLeft = UDim.new(PAD_X, 0)
	padding.PaddingRight = UDim.new(PAD_X, 0)
	padding.Parent = window
	-- Escala: en pantallas grandes la ventana (disenada a 980x600) crece entera, texto
	-- incluido; en consola/TV mas, porque se mira desde el sofa. En telefonos se queda
	-- en 1 y son las cuadriculas las que se desplazan.
	local pop = Instance.new("UIScale")
	pop.Parent = window
	local function baseScale(): number
		local size = gui.AbsoluteSize
		local fit = math.min(size.X * 0.97 / 980, size.Y * 0.94 / 600)
		return math.clamp(fit, 1, if GuiService:IsTenFootInterface() then 1.7 else 1.35)
	end
	pop.Scale = baseScale()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		pop.Scale = baseScale()
	end)

	-- Marquesina: banda del color del puesto que llega a los bordes de la ventana
	-- (se sale del relleno) y termina en una fila de bombillas.
	local contentW, contentH = 1 - 2 * PAD_X, 1 - 2 * PAD_Y
	local bandColor = accent:Lerp(COLORS.Window, 0.74)
	local band = NativeUI.frame(window, "Marquee", UDim2.fromScale(1 / contentW, (PAD_Y + 0.1 * contentH) / contentH), UDim2.fromScale(-PAD_X / contentW, -PAD_Y / contentH), bandColor)
	NativeUI.cornerPx(band, RADIUS)
	-- (tapa las esquinas redondeadas de abajo de la banda)
	NativeUI.frame(band, "Square", UDim2.fromScale(1, 0.5), UDim2.fromScale(0, 0.5), bandColor)
	local rail = NativeUI.frame(band, "Rail", UDim2.new(1, 0, 0, 2), UDim2.new(0, 0, 1, -1), accent)
	rail.AnchorPoint = Vector2.new(0, 0.5)
	local bulbRow = NativeUI.frame(band, "Bulbs", UDim2.new(0.96, 0, 0, 7), UDim2.new(0.02, 0, 1, -1))
	bulbRow.AnchorPoint = Vector2.new(0, 0.5)
	local bulbLayout = Instance.new("UIListLayout")
	bulbLayout.FillDirection = Enum.FillDirection.Horizontal
	bulbLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	bulbLayout.HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly
	bulbLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	bulbLayout.Parent = bulbRow
	local bulbs = {}
	for i = 1, BULBS do
		local bulb = NativeUI.frame(bulbRow, "Bulb" .. i, UDim2.fromOffset(7, 7), UDim2.new(), accent:Lerp(WHITE, 0.55))
		bulb.LayoutOrder = i
		NativeUI.corner(bulb, 0.5)
		NativeUI.stroke(bulb, accent, 0.2, 1)
		table.insert(bulbs, bulb)
	end
	table.insert(marquees, { Window = window, Bulbs = bulbs })

	local header = NativeUI.frame(window, "Header", UDim2.fromScale(1, 0.09), UDim2.fromScale(0, -0.005))
	local titleLabel = NativeUI.label(header, "Title", UDim2.fromScale(0.62, if subtitle then 0.68 else 0.9), UDim2.fromScale(0.005, if subtitle then 0 else 0.05), 34, {
		Text = title,
		FontFace = NativeUI.TITLE_FONT,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local titleStroke = Instance.new("UIStroke")
	titleStroke.Color = COLORS.Ink
	titleStroke.Thickness = 2
	titleStroke.Parent = titleLabel
	NativeUI.gradient(titleLabel, WHITE, accent:Lerp(WHITE, 0.45))
	local subtitleLabel: TextLabel? = nil
	if subtitle then
		subtitleLabel = NativeUI.label(header, "Subtitle", UDim2.fromScale(0.62, 0.3), UDim2.fromScale(0.008, 0.68), 15, {
			Text = subtitle,
			Font = Enum.Font.GothamBold,
			TextColor3 = accent:Lerp(WHITE, 0.55),
			TextXAlignment = Enum.TextXAlignment.Left,
		})
	end

	-- Cabecera baja (telefono tumbado: ~27 px): el subtitulo no cabia en su franja (le
	-- tocaban ~8 px para un texto de 9 como minimo) y se desbordaba sobre las bombillas,
	-- y las bombillas (7 px, centradas en la linea de la marquesina) asomaban sobre la
	-- primera fila del contenido. En compacto: titulo y subtitulo a medias y bombillas de
	-- 4 px. En PC (cabecera de 50 px o mas) no cambia nada.
	local function applyCompact()
		local h = header.AbsoluteSize.Y
		if h <= 0 then
			return
		end
		local compact = h < 42
		if subtitleLabel then
			titleLabel.Size = UDim2.fromScale(0.62, if compact then 0.56 else 0.68)
			subtitleLabel.Size = UDim2.fromScale(0.62, if compact then 0.44 else 0.3)
			subtitleLabel.Position = UDim2.fromScale(0.008, if compact then 0.56 else 0.68)
		end
		local bulbSize = if compact then 4 else 7
		bulbRow.Size = UDim2.new(0.96, 0, 0, bulbSize)
		for _, bulb in bulbs do
			bulb.Size = UDim2.fromOffset(bulbSize, bulbSize)
		end
	end
	applyCompact()
	header:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyCompact)

	-- Diamantes: la misma pastilla que el contador del lobby, con su "+"
	local pill = NativeUI.frame(header, "Wallet", UDim2.fromScale(0.21, 0.78), UDim2.fromScale(0.925, 0.5), COLORS.Ink)
	pill.AnchorPoint = Vector2.new(1, 0.5)
	pill.BackgroundTransparency = 0.15
	NativeUI.corner(pill, 0.5)
	NativeUI.stroke(pill, COLORS.Diamond, 0.55, 1.5)
	local diamonds = NativeUI.label(pill, "Diamonds", UDim2.fromScale(0.66, 0.7), UDim2.fromScale(0.06, 0.15), 24, {
		TextColor3 = COLORS.Diamond,
		Font = Enum.Font.GothamBlack,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local plus = NativeUI.button(pill, "Plus", UDim2.fromScale(0.3, 0.84), UDim2.fromScale(0.97, 0.5), COLORS.Buy, 24)
	plus.AnchorPoint = Vector2.new(1, 0.5)
	plus.Text = "+"
	NativeUI.corner(plus, 0.5)
	local plusAspect = Instance.new("UIAspectRatioConstraint")
	plusAspect.AspectRatio = 1
	plusAspect.DominantAxis = Enum.DominantAxis.Height
	plusAspect.Parent = plus
	-- (la tienda oculta el "+": entonces el numero ocupa toda la pastilla)
	plus:GetPropertyChangedSignal("Visible"):Connect(function()
		diamonds.Size = UDim2.fromScale(if plus.Visible then 0.66 else 0.88, 0.7)
	end)

	local close = NativeUI.button(header, "Close", UDim2.fromScale(0.07, 0.86), UDim2.fromScale(1, 0.5), COLORS.Close, 24)
	close.AnchorPoint = Vector2.new(1, 0.5)
	close.Text = "X"
	NativeUI.stroke(close, COLORS.Ink, 0.3, 2)
	local closeAspect = Instance.new("UIAspectRatioConstraint")
	closeAspect.AspectRatio = 1
	closeAspect.DominantAxis = Enum.DominantAxis.Height
	closeAspect.Parent = close
	-- Zona tactil mas grande que la X (en movil mide ~23 px): cierra igual que tocar fuera
	local closeHit = Instance.new("TextButton")
	closeHit.Name = "CloseHit"
	closeHit.Text = ""
	closeHit.BackgroundTransparency = 1
	closeHit.AnchorPoint = Vector2.new(0.5, 0.5)
	closeHit.Position = UDim2.fromScale(0.5, 0.5)
	closeHit.Size = UDim2.fromScale(1.8, 1.8)
	closeHit.ZIndex = close.ZIndex + 1
	closeHit.Parent = close
	closeHit.Activated:Connect(function()
		window.Visible = false
	end)

	-- Abrir: aparece con un pequeno rebote y oscurece el fondo. Los paneles solo
	-- cambian window.Visible, asi que todo cuelga de esa propiedad.
	scrim.Activated:Connect(function()
		window.Visible = false
	end)
	window:GetPropertyChangedSignal("Visible"):Connect(function()
		scrim.Visible = window.Visible
		if window.Visible then
			local base = baseScale()
			pop.Scale = base * 0.93
			scrim.BackgroundTransparency = 1
			TweenService:Create(pop, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = base }):Play()
			TweenService:Create(scrim, TweenInfo.new(0.2), { BackgroundTransparency = 0.5 }):Play()
		end
	end)
	return window, diamonds, close, plus
end

return NativeUI
