--!strict
-- SheetDrape: sabana echada por encima de un maniqui (mision Tapar maniquies y los
-- maniquies tapados de decoracion de MallBuilder).
--
-- Cupula sobre la cabeza, capa que cae hasta los hombros, rodete en los hombros, falda de
-- tiras con pliegues hasta el suelo y un poco de tela arrugada en el suelo.
--   * SheetDrape.measure(model): mide el maniqui (cabeza, cuerpo con brazos y piernas) y
--     devuelve sus pies y el perfil de la sabana que lo cubre entero.
--   * SheetDrape.build(parent, base, profile): construye la sabana (Model "Sheet").
--   * SheetDrape.mannequinProfile(): el perfil del maniqui del mall (EntityModels), para
--     tapar uno de decoracion sin construir el maniqui.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SheetDrape = {}

local SHEET_COLOR = Color3.fromRGB(226, 224, 216)
local FOLD_SHADE = Color3.fromRGB(208, 205, 196) -- los pliegues hundidos, un poco mas oscuros

export type Profile = {
	Height: number, -- alto del maniqui
	HeadR: number, -- radio de la cupula
	ShoulderR: number, -- radio en los hombros (con los brazos dentro)
	HemR: number, -- radio abajo
	ShoulderY: number, -- altura de los hombros (desde los pies)
}

local function sheetPart(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Material = Enum.Material.Fabric
	p.Color = color
	p.Size = size
	p.CFrame = cf
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Anillo de paneles de tela entre dos alturas (de rTop arriba a rBottom abajo), como un
-- cono hecho de tiras. folds: cuanto entran y salen las tiras alternas (pliegues).
local function drape(parent: Instance, center: Vector3, yTop: number, rTop: number, yBottom: number, rBottom: number, count: number, folds: number, phase: number)
	for i = 1, count do
		local a = (i - 1) / count * math.pi * 2 + phase
		local out = if i % 2 == 0 then 1 + folds else 1 - folds * 0.5
		local dirOut = Vector3.new(math.cos(a), 0, math.sin(a))
		local top = center + Vector3.new(0, yTop, 0) + dirOut * rTop
		local bottom = center + Vector3.new(0, yBottom, 0) + dirOut * rBottom * out
		local up = (top - bottom).Unit
		local right = Vector3.new(-math.sin(a), 0, math.cos(a))
		local back = right:Cross(up).Unit
		right = up:Cross(back).Unit
		-- Ancho: el de su tramo en la parte mas ancha, con solape para que no queden huecos
		local width = 2 * math.max(rTop, rBottom * out) * math.sin(math.pi / count) * 1.25
		local length = (top - bottom).Magnitude
		local cf = CFrame.fromMatrix((top + bottom) / 2, right, up, back)
		sheetPart(parent, "Fold", Vector3.new(width, length, 0.07), cf, if i % 2 == 0 then SHEET_COLOR else FOLD_SHADE)
	end
end

-- Mide el maniqui de verdad: que lejos del centro llega cada zona. Cabeza (por encima del
-- torso: lo mas alto), cuerpo con los brazos y piernas. Las bolas se miden como bolas; el
-- resto por sus esquinas. Devuelve los pies (centro abajo) y el perfil.
function SheetDrape.measure(model: Model): (Vector3, Profile)
	local cf, size = model:GetBoundingBox()
	local height = size.Y
	local base = Vector3.new(cf.Position.X, cf.Position.Y - height / 2, cf.Position.Z)
	local headMax, bodyMax, legsMax = 0.35, 0.5, 0.4
	local bodyTop = 0 -- altura (0..1) de lo mas alto que no es la cabeza: los hombros
	local function add(r: number, h: number)
		if h > 0.86 then
			headMax = math.max(headMax, r)
		elseif h > 0.4 then
			bodyMax = math.max(bodyMax, r)
		else
			legsMax = math.max(legsMax, r)
		end
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			local c = part.Position
			local rCenter = Vector3.new(c.X - base.X, 0, c.Z - base.Z).Magnitude
			if part:IsA("Part") and part.Shape == Enum.PartType.Ball then
				add(rCenter + part.Size.X / 2, (c.Y - base.Y) / height)
			else
				local half = part.Size / 2
				for _, sx in { -1, 1 } do
					for _, sy in { -1, 1 } do
						for _, sz in { -1, 1 } do
							local p = part.CFrame:PointToWorldSpace(Vector3.new(half.X * sx, half.Y * sy, half.Z * sz))
							local h = (p.Y - base.Y) / height
							add(Vector3.new(p.X - base.X, 0, p.Z - base.Z).Magnitude, h)
							if h <= 0.9 then
								bodyTop = math.max(bodyTop, h)
							end
						end
					end
				end
			end
		end
	end
	local headR = headMax + 0.18 -- la cupula, un poco mas grande que la cabeza
	local shoulderR = math.max(bodyMax, headR + 0.2) + 0.15 -- con los brazos dentro
	return base, {
		Height = height,
		HeadR = headR,
		ShoulderR = shoulderR,
		HemR = math.max(shoulderR + 0.3, legsMax + 0.35), -- se abre un poco hasta el suelo
		ShoulderY = math.clamp(bodyTop, 0.6, 0.9) * height - 0.05, -- donde cae de los hombros
	}
end

-- Construye la sabana con los pies en `base`. Devuelve el Model "Sheet".
function SheetDrape.build(parent: Instance, base: Vector3, profile: Profile): Model
	local headR, shoulderR, hemR, shoulderY = profile.HeadR, profile.ShoulderR, profile.HemR, profile.ShoulderY
	local topY = profile.Height + 0.08 -- un poco por encima de la cabeza
	local headY = topY - headR -- centro de la cupula

	local sheet = Instance.new("Model")
	sheet.Name = "Sheet"
	-- Cupula sobre la cabeza
	sheetPart(sheet, "Head", Vector3.new(headR * 2, headR * 2, headR * 2), CFrame.new(base + Vector3.new(0, headY, 0)), SHEET_COLOR).Shape = Enum.PartType.Ball
	-- Capa de la cabeza a los hombros (lisa: la tela va tirante sobre los hombros)
	drape(sheet, base, headY + headR * 0.35, headR * 0.9, shoulderY, shoulderR, 16, 0, 0)
	-- Hombros redondeados: un rodete de tela que tapa donde se juntan capa y falda
	local rim = sheetPart(sheet, "Shoulders", Vector3.new(0.45, shoulderR * 2 + 0.12, shoulderR * 2 + 0.12), CFrame.new(base + Vector3.new(0, shoulderY - 0.12, 0)) * CFrame.Angles(0, 0, math.rad(90)), SHEET_COLOR)
	rim.Shape = Enum.PartType.Cylinder
	-- Falda con pliegues hasta el suelo (desfasada para que los pliegues no coincidan)
	drape(sheet, base, shoulderY - 0.25, shoulderR, 0.05, hemR, 16, 0.1, math.pi / 16)
	-- Tela sobrante arrugada en el suelo
	local puddle = sheetPart(sheet, "Hem", Vector3.new(0.08, hemR * 2 + 0.3, hemR * 2 + 0.3), CFrame.new(base + Vector3.new(0, 0.04, 0)) * CFrame.Angles(0, 0, math.rad(90)), FOLD_SHADE)
	puddle.Shape = Enum.PartType.Cylinder
	sheet.Parent = parent
	return sheet
end

-- Perfil del maniqui del mall (se mide una vez construyendo uno fuera del mapa).
local cachedProfile: Profile? = nil
function SheetDrape.mannequinProfile(): Profile
	if cachedProfile then
		return cachedProfile
	end
	local EntityModels = require(ReplicatedStorage:WaitForChild("Shared").EntityModels) :: any
	local model = EntityModels.mannequin()
	local _, profile = SheetDrape.measure(model)
	model:Destroy()
	cachedProfile = profile
	return profile
end

return SheetDrape
