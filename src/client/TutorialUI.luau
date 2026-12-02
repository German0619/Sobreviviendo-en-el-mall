-- TutorialUI (mall): tarjeta de la primera noche guiada (server/Tutorial, Config.Tutorial).
--
-- El servidor pone en tu Player el atributo TutorialStep (Id del paso) y, al cumplirlo,
-- TutorialStepDone. Aqui se pinta la tarjeta a la izquierda (contador, titulo, texto con
-- la tecla de tu dispositivo, check verde al cumplirlo) y el boton "Saltar tutorial".
-- Se oculta mientras estas caido.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Lang = require(Shared.Lang)
local Remotes = require(Shared.Remotes)

local NativeUI = require(script.Parent.NativeUI)
local InputHints = require(script.Parent.InputHints)

local COLORS = NativeUI.COLORS
local ACCENT = Color3.fromRGB(255, 205, 80)
local HOME = UDim2.fromScale(0.015, 0.3) -- a la izquierda (la lista de tareas va a la derecha)

local player = Players.LocalPlayer

local TutorialUI = {}

local gui: ScreenGui
local card: Frame
local counterLabel: TextLabel
local titleLabel: TextLabel
local bodyLabel: TextLabel
local checkLabel: TextLabel
local skipButton: TextButton

local function findStep(id: string?): (any, number)
	for i, step in Config.Tutorial.Steps do
		if step.Id == id then
			return step, i
		end
	end
	return nil, 0
end

-- "{Flashlight}" -> "[F]" / "(R1)" / "(con su botón)" en tactil
local function fillKeys(text: string): string
	return (string.gsub(text, "{(%w+)}", function(action)
		local tag = InputHints.Tag(action)
		return if tag == "" then Lang.t("tutorial.touchKey") else tag
	end))
end

local function build()
	gui = Instance.new("ScreenGui")
	gui.Name = "TutorialUI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = 6
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	card = NativeUI.frame(gui, "Card", UDim2.fromScale(0.27, 0.22), HOME, COLORS.Window)
	card.BackgroundTransparency = 0.12
	NativeUI.cornerPx(card, 12)
	NativeUI.stroke(card, ACCENT, 0.35, 2)
	local limit = Instance.new("UISizeConstraint")
	limit.MinSize = Vector2.new(230, 112)
	limit.MaxSize = Vector2.new(380, 175)
	limit.Parent = card

	-- Franja de color a la izquierda
	local strip = NativeUI.frame(card, "Strip", UDim2.new(0, 5, 1, -16), UDim2.fromOffset(8, 8), ACCENT)
	NativeUI.cornerPx(strip, 3)

	counterLabel = NativeUI.label(card, "Counter", UDim2.new(0.62, 0, 0.13, 0), UDim2.new(0, 22, 0.07, 0), 13, {
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = ACCENT,
		Font = Enum.Font.GothamBold,
	})
	checkLabel = NativeUI.label(card, "Check", UDim2.new(0.14, 0, 0.26, 0), UDim2.new(0.84, -6, 0.04, 0), 30, {
		Text = "✓",
		TextColor3 = COLORS.Good,
		Font = Enum.Font.GothamBlack,
		Visible = false,
	})
	titleLabel = NativeUI.label(card, "Title", UDim2.new(0.8, -22, 0.2, 0), UDim2.new(0, 22, 0.2, 0), 22, {
		TextXAlignment = Enum.TextXAlignment.Left,
		FontFace = NativeUI.TITLE_FONT,
	})
	bodyLabel = NativeUI.label(card, "Body", UDim2.new(1, -34, 0.38, 0), UDim2.new(0, 22, 0.42, 0), 16, {
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
		Font = Enum.Font.Gotham,
		TextColor3 = COLORS.Dim,
	})

	skipButton = NativeUI.button(card, "Skip", UDim2.new(0.36, 0, 0.17, 0), UDim2.new(0.62, -8, 0.8, -6), COLORS.Off, 13)
	skipButton.Text = Lang.t("tutorial.skip")
	skipButton.Activated:Connect(function()
		Remotes.event("TutorialSkip"):FireServer()
		gui.Enabled = false
	end)
end

local function refresh()
	local stepId = player:GetAttribute("TutorialStep")
	local step, index = findStep(stepId)
	local downed = player:GetAttribute("Downed") == true
	if not step or downed then
		gui.Enabled = false
		return
	end
	local wasHidden = not gui.Enabled
	gui.Enabled = true
	counterLabel.Text = Lang.t("tutorial.counter", { n = index, total = #Config.Tutorial.Steps })
	titleLabel.Text = Lang.t("tutorial." .. step.Id .. ".title")
	bodyLabel.Text = fillKeys(Lang.t("tutorial." .. step.Id .. ".text"))
	checkLabel.Visible = player:GetAttribute("TutorialStepDone") == stepId
	skipButton.Visible = index < #Config.Tutorial.Steps -- (el ultimo se va solo)
	if wasHidden then
		-- Entra desde la izquierda
		card.Position = HOME - UDim2.fromScale(0.3, 0)
		TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = HOME }):Play()
	end
end

function TutorialUI.Start()
	build()
	player:GetAttributeChangedSignal("TutorialStep"):Connect(refresh)
	player:GetAttributeChangedSignal("TutorialStepDone"):Connect(refresh)
	player:GetAttributeChangedSignal("Downed"):Connect(refresh)
	InputHints.Changed.Event:Connect(refresh)
	refresh()
end

return TutorialUI
