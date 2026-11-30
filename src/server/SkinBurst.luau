--!strict
-- SkinBurst: destellos de las armas con skin (fogonazo, impacto, tajo...).
--
-- Al usar un arma, cada sistema llama a SkinBurst.Emit en el punto del efecto (la boca
-- de la pistola, donde pega el taser, la nube del extintor...). Segun la rareza de la
-- skin equipada en ese arma (atributo Skin_<arma>):
--   Comun      destello del color de efecto de la skin (Config.Skins[...].Effect).
--   Rara       + chispas de ese color.
--   Epica+     + una rafaga de las particulas propias de la skin (estrellas, llamas,
--              nebulosa...: Config.Skins[...].Particles), mas grande cuanto mas rara.
-- Sin skin no hace nada (salvo SkinBurst.Flash, que la pistola usa siempre).

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local SkinBurst = {}

local SPARK = "rbxasset://textures/particles/fire_sparks_main.dds"

-- Tamano del efecto por rareza (destello y particulas)
local SCALE = { Common = 0.8, Rare = 1, Epic = 1.15, Legendary = 1.3, Mythic = 1.5 }

local function folder(): Instance
	return Workspace:FindFirstChild("DefenseProps") or Workspace
end

local function anchor(position: Vector3, lifetime: number): BasePart
	local p = Instance.new("Part")
	p.Name = "SkinBurst"
	p.Size = Vector3.new(0.2, 0.2, 0.2)
	p.CFrame = CFrame.new(position)
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Parent = folder()
	Debris:AddItem(p, lifetime)
	return p
end

-- Destello: bola de neon que crece y se apaga, con luz. (Tambien sin skin: fogonazo.)
function SkinBurst.Flash(position: Vector3, color: Color3, size: number?)
	local s = size or 0.6
	local ball = Instance.new("Part")
	ball.Name = "Flash"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(s, s, s)
	ball.CFrame = CFrame.new(position)
	ball.Anchored = true
	ball.CanCollide = false
	ball.CanQuery = false
	ball.CanTouch = false
	ball.CastShadow = false
	ball.Material = Enum.Material.Neon
	ball.Color = color
	ball.Transparency = 0.1
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 6 + s * 4
	light.Brightness = 3
	light.Shadows = false
	light.Parent = ball
	ball.Parent = folder()
	local info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(ball, info, { Size = Vector3.new(s, s, s) * 2.4, Transparency = 1 }):Play()
	TweenService:Create(light, info, { Brightness = 0 }):Play()
	Debris:AddItem(ball, 0.2)
end

local function scaled(v: any, factor: number, default: number): NumberSequence
	if typeof(v) == "NumberSequence" then
		local keys = {}
		for _, k in v.Keypoints do
			table.insert(keys, NumberSequenceKeypoint.new(k.Time, k.Value * factor, k.Envelope * factor))
		end
		return NumberSequence.new(keys)
	end
	local n = (if type(v) == "number" then v else default) * factor
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, n), NumberSequenceKeypoint.new(1, 0) })
end

local function range(v: any, default: { number }): NumberRange
	local t = if type(v) == "table" then v else default
	return NumberRange.new(t[1], t[2] or t[1])
end

-- Rafaga de chispas o de una capa de particulas de la skin.
local function burst(at: BasePart, def: any, count: number, scale: number, direction: Vector3?)
	local e = Instance.new("ParticleEmitter")
	e.Texture = def.Texture or SPARK
	e.Color = if typeof(def.Color) == "ColorSequence" then def.Color else ColorSequence.new(def.Color or Color3.new(1, 1, 1))
	e.LightEmission = def.LightEmission or 1
	e.LightInfluence = 0
	-- Las de la skin son diminutas (flotan alrededor del arma): aqui mas grandes y rapidas
	e.Size = scaled(def.Size, 3 * scale, 0.15)
	e.Lifetime = range(def.Lifetime, { 0.3, 0.6 })
	local speed = range(def.Speed, { 0, 0.5 })
	e.Speed = NumberRange.new((4 + speed.Min * 4) * scale, (9 + speed.Max * 6) * scale)
	e.Drag = 4
	e.Acceleration = (def.Accel or Vector3.zero) * 3
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-180, 180)
	e.Transparency = if def.Transparency
		then NumberSequence.new({ NumberSequenceKeypoint.new(0, def.Transparency), NumberSequenceKeypoint.new(1, 1) })
		else NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.25), NumberSequenceKeypoint.new(1, 1) })
	if direction and direction.Magnitude > 0.01 then
		-- En cono hacia delante (fogonazo, tajo); si no, hacia todos lados
		at.CFrame = CFrame.lookAt(at.Position, at.Position + direction)
		e.EmissionDirection = Enum.NormalId.Front
		e.SpreadAngle = Vector2.new(35, 35)
	else
		e.SpreadAngle = Vector2.new(180, 180)
	end
	e.Rate = 0
	e.Parent = at
	e:Emit(count)
end

-- Destello de la skin de `itemId` que lleva `player`, en `position`.
-- direction: hacia donde sale (nil = hacia todos lados). size: tamano del destello.
-- Devuelve true si habia skin (y se emitio algo).
function SkinBurst.Emit(player: Player, itemId: string, position: Vector3, direction: Vector3?, size: number?): boolean
	local skinId = player:GetAttribute("Skin_" .. itemId)
	local skin = if type(skinId) == "string" then Config.Skins[skinId] else nil
	if not skin then
		return false
	end
	local color: Color3 = skin.Effect or Color3.new(1, 1, 1)
	local rarity: string = skin.Rarity
	local order = Config.Rarities[rarity] and Config.Rarities[rarity].Order or 1
	local scale = SCALE[rarity] or 1

	SkinBurst.Flash(position, color, (size or 0.6) * scale)
	if order < 2 then
		return true -- comun: solo el destello
	end
	local at = anchor(position, 2.5)
	burst(at, { Texture = SPARK, Color = color, Size = 0.1, Lifetime = { 0.2, 0.45 }, Speed = { 0.5, 1 } }, math.floor(8 * scale), scale, direction)
	if order >= 3 then
		for _, layer in skin.Particles or {} do
			local count = math.clamp(math.floor((layer.Rate or 8) * 0.8 * scale), 6, 26)
			burst(at, layer, count, scale, direction)
		end
	end
	return true
end

return SkinBurst
