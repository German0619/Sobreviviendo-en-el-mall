-- Crosshair (mall): mirilla de las armas de fuego (pases Pistola y Escopeta).
--   * Con el arma en la mano aparece una mirilla en el centro de la pantalla y la
--     municion que queda. El juego va en primera persona: se apunta con la camara.
--     Pistola: la cruceta de siempre. Escopeta: un CIRCULO que marca justo el cono de
--     los perdigones (Config.Weapons.Shotgun.SpreadAngle, segun el campo de vision).
--   * Al usar la herramienta (clic / tocar) manda UseWeapon(arma, direccion de la
--     camara): el servidor dispara hacia la mirilla (sin ayuda al apuntar).
--   * Pequeño retroceso de la mirilla al disparar.
--   * Sin cursor del raton en el centro de la pantalla mientras juegas en primera persona
--     (raton bloqueado en el centro); vuelve en cuanto un menu libera el raton.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Remotes)
local Config = require(Shared.Config)
local UIKit = require(script.Parent.UIKit)

local player = Players.LocalPlayer

local Crosshair = {}

-- Armas con mirilla: [arma] = { tipo de mirilla, nombre de la municion }
local GUNS = {
	Pistol = { Reticle = "Cross", Ammo = "balas" },
	Shotgun = { Reticle = "Circle", Ammo = "cartuchos" },
}
local COLOR = Color3.fromRGB(255, 240, 220)

function Crosshair.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Crosshair"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 6
	gui.Parent = player:WaitForChild("PlayerGui")
	UIKit.adapt(gui)
	-- Toda la pantalla (sin el area segura de UIKit.adapt): si no, el centro de la mirilla
	-- quedaba unos pixeles por debajo del centro de la camara, que es por donde sale el tiro
	gui.ScreenInsets = Enum.ScreenInsets.None

	local center = Instance.new("Frame")
	center.AnchorPoint = Vector2.new(0.5, 0.5)
	center.Position = UDim2.fromScale(0.5, 0.5)
	center.Size = UDim2.fromOffset(40, 40)
	center.BackgroundTransparency = 1
	center.Visible = false
	center.Parent = gui
	local function line(size: UDim2, pos: UDim2)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Size = size
		f.Position = pos
		f.BackgroundColor3 = COLOR
		f.BorderSizePixel = 0
		f.Parent = center
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.new(0, 0, 0)
		stroke.Thickness = 1
		stroke.Transparency = 0.3
		stroke.Parent = f
		return f
	end
	line(UDim2.fromOffset(2, 9), UDim2.new(0.5, 0, 0.5, -10))
	line(UDim2.fromOffset(2, 9), UDim2.new(0.5, 0, 0.5, 10))
	line(UDim2.fromOffset(9, 2), UDim2.new(0.5, -10, 0.5, 0))
	line(UDim2.fromOffset(9, 2), UDim2.new(0.5, 10, 0.5, 0))
	local dot = line(UDim2.fromOffset(3, 3), UDim2.fromScale(0.5, 0.5))
	UIKit.make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = dot })
	local scale = Instance.new("UIScale")
	scale.Parent = center

	local ammo = UIKit.text({
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0.5, 30, 0.5, 18),
		Size = UDim2.fromOffset(80, 20),
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = COLOR,
		TextStrokeTransparency = 0.4,
		Text = "",
		Visible = false,
		Parent = gui,
	})

	-- Mirilla circular de la escopeta: en su propia pantalla, sin margenes ni escala, para
	-- que su centro sea el de la camara y su tamano en pixeles el del cono de verdad
	local circleGui = Instance.new("ScreenGui")
	circleGui.Name = "CrosshairCircle"
	circleGui.ResetOnSpawn = false
	circleGui.IgnoreGuiInset = true
	circleGui.ScreenInsets = Enum.ScreenInsets.None
	circleGui.DisplayOrder = 6
	circleGui.Parent = player:WaitForChild("PlayerGui")
	local circle = Instance.new("Frame")
	circle.Name = "Circle"
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.fromScale(0.5, 0.5)
	circle.Size = UDim2.fromOffset(120, 120)
	circle.BackgroundTransparency = 1
	circle.Visible = false
	circle.Parent = circleGui
	UIKit.make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = circle })
	local ring = Instance.new("UIStroke")
	ring.Color = COLOR
	ring.Thickness = 2
	ring.Transparency = 0.15
	ring.Parent = circle
	local ringShadow = Instance.new("Frame") -- borde oscuro por fuera (se ve sobre fondos claros)
	ringShadow.AnchorPoint = Vector2.new(0.5, 0.5)
	ringShadow.Position = UDim2.fromScale(0.5, 0.5)
	ringShadow.Size = UDim2.new(1, 4, 1, 4)
	ringShadow.BackgroundTransparency = 1
	ringShadow.Parent = circle
	UIKit.make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ringShadow })
	local shadowStroke = Instance.new("UIStroke")
	shadowStroke.Color = Color3.new(0, 0, 0)
	shadowStroke.Thickness = 1
	shadowStroke.Transparency = 0.5
	shadowStroke.Parent = ringShadow
	local centerDot = Instance.new("Frame")
	centerDot.AnchorPoint = Vector2.new(0.5, 0.5)
	centerDot.Position = UDim2.fromScale(0.5, 0.5)
	centerDot.Size = UDim2.fromOffset(4, 4)
	centerDot.BackgroundColor3 = COLOR
	centerDot.BorderSizePixel = 0
	centerDot.Parent = circle
	UIKit.make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = centerDot })
	local circleKick = 1 -- retroceso (se agranda al disparar)

	-- Radio en pixeles del cono de los perdigones con el campo de vision actual
	local function circlePixels(): number
		local camera = Workspace.CurrentCamera
		if not camera then
			return 60
		end
		local spread = math.rad(Config.Weapons.Shotgun.SpreadAngle)
		local halfFov = math.rad(camera.FieldOfView / 2)
		return math.tan(spread) / math.tan(halfFov) * (camera.ViewportSize.Y / 2)
	end

	local gunId: string? = nil
	local function refreshAmmo()
		if not gunId then
			ammo.Text = ""
			return
		end
		local uses = player:GetAttribute("WeaponUses_" .. gunId)
		ammo.Text = if type(uses) == "number" and uses >= 0 then string.format("%d %s", uses, GUNS[gunId].Ammo) else ""
	end
	for id in GUNS do
		player:GetAttributeChangedSignal("WeaponUses_" .. id):Connect(refreshAmmo)
	end

	local toolConn: RBXScriptConnection? = nil
	local function setGun(tool: Tool?, id: string?)
		if toolConn then
			toolConn:Disconnect()
			toolConn = nil
		end
		gunId = if tool then id else nil
		local reticle = gunId and GUNS[gunId].Reticle
		center.Visible = reticle == "Cross"
		circle.Visible = reticle == "Circle"
		ammo.Visible = gunId ~= nil
		if not tool or not id then
			return
		end
		refreshAmmo()
		toolConn = tool.Activated:Connect(function()
			local camera = Workspace.CurrentCamera
			if not camera then
				return
			end
			-- Direccion y punto de la camara: el tiro sale de la camara, por el centro exacto
			Remotes.event("UseWeapon"):FireServer(id, camera.CFrame.LookVector, camera.CFrame.Position)
			-- Retroceso de la mirilla
			if GUNS[id].Reticle == "Circle" then
				circleKick = 1.35
			else
				scale.Scale = 1.6
				TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Scale = 1 }):Play()
			end
		end)
	end

	-- El circulo sigue al campo de vision (y vuelve despacio tras el retroceso)
	RunService.RenderStepped:Connect(function(dt)
		if circle.Visible then
			circleKick = 1 + (circleKick - 1) * math.exp(-dt * 9)
			local d = math.floor(circlePixels() * 2 * circleKick + 0.5)
			circle.Size = UDim2.fromOffset(d, d)
		end
	end)

	-- Mirar que herramienta lleva en la mano el personaje
	local function watchCharacter(character: Model)
		local function check()
			local tool = character:FindFirstChildOfClass("Tool")
			local id = tool and tool:GetAttribute("ModelId")
			if tool and type(id) == "string" and GUNS[id] then
				setGun(tool, id)
			else
				setGun(nil, nil)
			end
		end
		character.ChildAdded:Connect(check)
		character.ChildRemoved:Connect(check)
		check()
	end
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		watchCharacter(player.Character)
	end

	-- Cursor: oculto con el raton bloqueado en el centro (primera persona); visible con
	-- un menu abierto. Los menus liberan el raton con un boton Modal (el de cerrar de
	-- UIKit.window, revivir, espectador...), pero MouseBehavior sigue diciendo LockCenter:
	-- por eso se miran los botones Modal que esten a la vista.
	local modalButtons: { [GuiButton]: boolean } = {}
	local playerGui = player:WaitForChild("PlayerGui")
	local function track(inst: Instance)
		if inst:IsA("GuiButton") then
			modalButtons[inst] = true
			inst.Destroying:Connect(function()
				modalButtons[inst] = nil
			end)
		end
	end
	for _, d in playerGui:GetDescendants() do
		track(d)
	end
	playerGui.DescendantAdded:Connect(track)

	local function shown(button: GuiButton): boolean
		if not button.Modal or not button.Visible then
			return false
		end
		local node = button.Parent
		while node and node ~= playerGui do
			if node:IsA("GuiObject") and not node.Visible then
				return false
			elseif node:IsA("ScreenGui") then
				return node.Enabled
			end
			node = node.Parent
		end
		return false
	end

	RunService.RenderStepped:Connect(function()
		local menuOpen = false
		for button in modalButtons do
			if button.Parent and shown(button) then
				menuOpen = true
				break
			end
		end
		local hide = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter and not menuOpen
		if UserInputService.MouseIconEnabled == hide then
			UserInputService.MouseIconEnabled = not hide
		end
	end)
end

return Crosshair
