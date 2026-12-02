-- NotesFX (mall): la pagina vieja de esta noche (server/NoteService, Config.Notes).
--
-- El servidor pone en tu Player NotePos (y NoteId); aqui se crea SOLO en tu cliente una
-- hoja amarillenta tirada en el suelo, con un brillo calido que late, y su ProximityPrompt
-- "Leer". Al usarlo se pide al servidor (PickNote), que la guarda y responde con ShowNote:
-- entonces se abre la pagina (client/NoteReader).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)
local NoteReader = require(script.Parent.NoteReader)

local player = Players.LocalPlayer

local NotesFX = {}

local page: Part? = nil
local pulse: RBXScriptConnection? = nil

local function removePage()
	if pulse then
		pulse:Disconnect()
		pulse = nil
	end
	if page then
		page:Destroy()
		page = nil
	end
end

local function makePage(position: Vector3)
	removePage()
	local rng = Random.new()
	local part = Instance.new("Part")
	part.Name = "OldNotePage"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Size = Vector3.new(1.3, 0.04, 1.75)
	part.Color = Color3.fromRGB(222, 204, 156)
	part.Material = Enum.Material.SmoothPlastic
	part.CFrame = CFrame.new(position + Vector3.new(0, 0.04, 0))
		* CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
		* CFrame.Angles(math.rad(rng:NextNumber(-4, 4)), 0, math.rad(rng:NextNumber(-4, 4)))

	-- Letra borrosa por encima (renglones de tinta)
	local ink = Instance.new("SurfaceGui")
	ink.Face = Enum.NormalId.Top
	ink.LightInfluence = 1
	ink.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	ink.PixelsPerStud = 60
	ink.Parent = part
	for i = 1, 8 do
		local line = Instance.new("Frame")
		line.BorderSizePixel = 0
		line.BackgroundColor3 = Color3.fromRGB(50, 40, 60)
		line.BackgroundTransparency = 0.55
		line.Position = UDim2.fromScale(0.12, 0.14 + i * 0.085)
		line.Size = UDim2.new(rng:NextNumber(0.45, 0.76), 0, 0, 2)
		line.Parent = ink
	end

	-- Brillo calido que late (para que se vea en la oscuridad sin delatar demasiado)
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 214, 140)
	light.Range = 7
	light.Brightness = 0.8
	light.Shadows = false
	light.Parent = part

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = Lang.tr("Leer")
	prompt.ObjectText = Lang.tr("Página vieja")
	prompt.HoldDuration = 0.3
	prompt.MaxActivationDistance = Config.Notes.PickDistance
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = part
	prompt.Triggered:Connect(function()
		Remotes.event("PickNote"):FireServer()
	end)

	part.Parent = Workspace
	page = part
	local t0 = os.clock()
	pulse = RunService.Heartbeat:Connect(function()
		light.Brightness = 0.55 + 0.45 * (0.5 + 0.5 * math.sin((os.clock() - t0) * 2.2))
	end)
end

local function refresh()
	local position = player:GetAttribute("NotePos")
	if typeof(position) == "Vector3" then
		makePage(position)
	else
		removePage()
	end
end

function NotesFX.Start()
	player:GetAttributeChangedSignal("NotePos"):Connect(refresh)
	refresh()
	Remotes.event("ShowNote").OnClientEvent:Connect(function(id: string)
		NoteReader.Show(id)
	end)
end

return NotesFX
