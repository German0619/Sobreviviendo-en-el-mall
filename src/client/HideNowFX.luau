-- HideNowFX (mall): efectos del evento ¡Escondanse! (server/Events/HideNow).
--
-- * Durante el aviso (GameState.HideNowSweepAt en el futuro): sirena y marcas verdes en
--   los Config.Events.HideNow.MarkNearest escondites libres mas cercanos a ti, con la
--   distancia. Si ya estas escondido no se ven.
-- * Durante el barrido (GameState.HideNowSweeping): la pantalla se tiñe de rojo y late,
--   y suena el retumbe que pasa.
-- (Los escondites lejanos pueden no estar cargados por el streaming: se marcan los que hay.)

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lang = require(Shared.Lang)
local Config = require(Shared.Config)
local Tags = require(Shared.Tags)
local GameState = require(Shared.GameState)

local player = Players.LocalPlayer

local MARK_COLOR = Color3.fromRGB(110, 235, 150)

local HideNowFX = {}

local markers: { [BasePart]: BillboardGui } = {}
local siren: Sound? = nil
local redTint: ColorCorrectionEffect? = nil

local function makeSound(def): Sound
	local s = Instance.new("Sound")
	s.SoundId = def.Id
	s.Volume = def.Volume
	s.PlaybackSpeed = def.Pitch or 1
	s.Parent = SoundService
	return s
end

local function makeMarker(spot: BasePart): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Name = "HideNowMarker"
	gui.Size = UDim2.fromOffset(120, 44)
	gui.StudsOffsetWorldSpace = Vector3.new(0, spot.Size.Y / 2 + 2, 0)
	gui.AlwaysOnTop = true
	gui.LightInfluence = 0
	gui.MaxDistance = 400
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = MARK_COLOR
	label.TextStrokeTransparency = 0.2
	label.Text = Lang.tr("ESCONDITE")
	label.Parent = gui
	gui.Adornee = spot
	gui.Parent = player:WaitForChild("PlayerGui")
	return gui
end

local function clearMarkers()
	for _, gui in markers do
		gui:Destroy()
	end
	table.clear(markers)
end

-- Marca los escondites libres mas cercanos (o nada si ya estas escondido)
local function updateMarkers()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root or player:GetAttribute("Hidden") == true or player:GetAttribute("Alive") ~= true then
		clearMarkers()
		return
	end
	local list = {}
	for _, spot in CollectionService:GetTagged(Tags.HidingSpot) do
		if spot:IsA("BasePart") and spot:IsDescendantOf(Workspace) and spot:GetAttribute("Occupied") ~= true then
			table.insert(list, { Spot = spot, Distance = (spot.Position - root.Position).Magnitude })
		end
	end
	table.sort(list, function(a, b)
		return a.Distance < b.Distance
	end)
	local keep: { [BasePart]: boolean } = {}
	for i = 1, math.min(Config.Events.HideNow.MarkNearest, #list) do
		local entry = list[i]
		keep[entry.Spot] = true
		local gui = markers[entry.Spot] or makeMarker(entry.Spot)
		markers[entry.Spot] = gui
		local label = gui:FindFirstChild("Label") :: TextLabel
		label.Text = string.format(Lang.tr("ESCONDITE\n%d m"), math.floor(entry.Distance + 0.5))
	end
	for spot, gui in markers do
		if not keep[spot] then
			gui:Destroy()
			markers[spot] = nil
		end
	end
end

local function stopSiren()
	if siren then
		local s = siren
		siren = nil
		TweenService:Create(s, TweenInfo.new(0.6), { Volume = 0 }):Play()
		task.delay(0.7, function()
			s:Destroy()
		end)
	end
end

local function setRed(on: boolean)
	if on and not redTint then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "HideNowSweep"
		cc.TintColor = Color3.new(1, 1, 1)
		cc.Parent = Lighting
		redTint = cc
		TweenService:Create(cc, TweenInfo.new(0.4), { TintColor = Color3.fromRGB(255, 120, 120), Saturation = -0.3 }):Play()
	elseif not on and redTint then
		local cc = redTint
		redTint = nil
		TweenService:Create(cc, TweenInfo.new(0.8), { TintColor = Color3.new(1, 1, 1), Saturation = 0, Brightness = 0 }):Play()
		task.delay(0.9, function()
			cc:Destroy()
		end)
	end
end

function HideNowFX.Start()
	local folder = GameState.Folder

	-- Aviso: sirena y marcas mientras HideNowSweepAt esta en el futuro
	local warningLoop = 0
	local function onSweepAt()
		warningLoop += 1
		local myLoop = warningLoop
		local sweepAt = folder:GetAttribute("HideNowSweepAt")
		if type(sweepAt) ~= "number" then
			stopSiren()
			clearMarkers()
			return
		end
		if not siren then
			siren = makeSound(Config.Sounds.HideNow.Siren)
			siren.Looped = true
			siren:Play()
		end
		task.spawn(function()
			while warningLoop == myLoop and Workspace:GetServerTimeNow() < sweepAt do
				updateMarkers()
				task.wait(0.5)
			end
			if warningLoop == myLoop then
				clearMarkers()
			end
		end)
	end
	folder:GetAttributeChangedSignal("HideNowSweepAt"):Connect(onSweepAt)

	-- Barrido: luz roja que late y retumbe
	local sweepLoop = 0
	folder:GetAttributeChangedSignal("HideNowSweeping"):Connect(function()
		sweepLoop += 1
		local myLoop = sweepLoop
		if folder:GetAttribute("HideNowSweeping") == true then
			stopSiren()
			clearMarkers()
			setRed(true)
			local rumble = makeSound(Config.Sounds.HideNow.Sweep)
			rumble:Play()
			task.delay(8, function()
				rumble:Destroy()
			end)
			task.spawn(function()
				local t = 0
				while sweepLoop == myLoop and redTint do
					t += task.wait()
					redTint.Brightness = 0.08 * math.sin(t * 9)
				end
			end)
		else
			setRed(false)
		end
	end)
end

return HideNowFX
