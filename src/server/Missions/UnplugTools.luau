-- Mision: Desenchufar herramientas.
-- En la obra del Ala Sur (a oscuras) se encienden solas 3 herramientas (tag PowerTool,
-- atributo Zone): ruido de obra, chispas y un foco de trabajo que parpadea. Mientras
-- suenan ATRAEN a los enemigos cercanos. Hay que desenchufarlas una a una.

local ServerScriptService = game:GetService("ServerScriptService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Tags = require(Shared.Tags)
local DefenseService = require(ServerScriptService:WaitForChild("Server"):WaitForChild("DefenseService"))
local Multi = require(script.Parent.Multi)
local Common = require(script.Parent.Common)

local SPARK_TEXTURE = "rbxasset://textures/particles/sparkles_main.dds"

return Multi.new({
	Type = "UnplugTools",
	TargetTag = Tags.PowerTool,
	TargetAttribute = "Zone",
	ActionText = "Desenchufar",
	ObjectText = "Herramienta",
	OnActivate = function(tool: BasePart)
		local light = Instance.new("PointLight")
		light.Name = "WorkLight"
		light.Color = Color3.fromRGB(255, 190, 110)
		light.Range = 16
		light.Brightness = 1.4
		light.Shadows = true
		light.Parent = tool
		local sparks = Instance.new("ParticleEmitter")
		sparks.Name = "Sparks"
		sparks.Texture = SPARK_TEXTURE
		sparks.Color = ColorSequence.new(Color3.fromRGB(255, 200, 90))
		sparks.LightEmission = 1
		sparks.Size = NumberSequence.new(0.25, 0)
		sparks.Lifetime = NumberRange.new(0.2, 0.5)
		sparks.Speed = NumberRange.new(8, 14)
		sparks.SpreadAngle = Vector2.new(60, 60)
		sparks.Acceleration = Vector3.new(0, -30, 0)
		sparks.Rate = 25
		sparks.Parent = tool
		local sound = Common.loopSound(tool, "PowerTool", 70)
		local removeLure = DefenseService.AddLure(
			tool.Position,
			Config.Missions.UnplugTools.TimeLimit + 5,
			Config.MissionDetails.UnplugTools.LureRadius
		)
		-- El foco de obra falla (mal enchufado)
		local running = true
		task.spawn(function()
			while running and light.Parent do
				light.Enabled = math.random() > 0.15
				task.wait(math.random(5, 30) / 100)
			end
		end)

		-- La maquina en marcha (MallBuilder.powerTool): piloto en verde y lo que gira
		-- (tambor de la hormigonera, disco de la sierra) dando vueltas.
		-- (la pieza principal puede estar dentro de un grupo que gira: se sube hasta el Model
		-- de la maquina, "PowerTool_<tipo>")
		local machine: Instance? = tool.Parent
		while machine and not (machine:IsA("Model") and machine.Name:sub(1, 10) == "PowerTool_") do
			machine = machine.Parent
		end
		local runLights: { [BasePart]: { Color3 | Enum.Material } } = {}
		local spinners: { Model } = {}
		if machine then
			for _, d in machine:GetDescendants() do
				if d:IsA("BasePart") and d:GetAttribute("RunLight") then
					runLights[d] = { d.Color, d.Material }
					d.Color = Color3.fromRGB(90, 255, 110)
					d.Material = Enum.Material.Neon
				elseif d:IsA("Model") and type(d:GetAttribute("Spin")) == "number" then
					table.insert(spinners, d)
				end
			end
		end
		if #spinners > 0 then
			task.spawn(function()
				local step = 1 / 20 -- (lo que replica el servidor: mas seria trabajo en balde)
				while running do
					local dt = task.wait(step)
					for _, group in spinners do
						if group.Parent then
							group:PivotTo(group:GetPivot() * CFrame.Angles(math.rad(group:GetAttribute("Spin") * dt), 0, 0))
						end
					end
				end
			end)
		end

		return function()
			running = false
			for part, saved in runLights do
				if part.Parent then
					part.Color = saved[1] :: Color3
					part.Material = saved[2] :: Enum.Material
				end
			end
			light:Destroy()
			sparks:Destroy()
			removeLure()
			if sound then
				sound:Destroy()
			end
		end
	end,
})
