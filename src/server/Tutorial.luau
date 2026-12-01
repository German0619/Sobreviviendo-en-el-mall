--!strict
-- Tutorial (mall): primera noche guiada para jugadores nuevos (Config.Tutorial, 2026-11-30).
--
-- Para todos los que no la terminaron ni la saltaron (data.TutorialDone), aunque ya
-- hubieran jugado antes: su primera noche desde que existe es guiada. En Studio, Config.Debug.StudioTutorial la fuerza siempre.
-- Durante la fase Night recorre Config.Tutorial.Steps en orden. El paso actual va en el
-- atributo del Player "TutorialStep" (Id del paso) y client/TutorialUI lo pinta; cada
-- paso se cumple al hacerlo (linterna encendida, tarea completada, escondido, destello)
-- o pasado su Timeout. Si la noche acaba a medias, sigue en la siguiente por donde iba.
-- El boton "Saltar" (remote TutorialSkip) lo termina para siempre.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local GameState = require(Shared.GameState)

local DataService = require(script.Parent.DataService)
local MissionService = require(script.Parent.MissionService)
local Analytics = require(script.Parent.Analytics)

local Tutorial = {}

local IS_STUDIO = RunService:IsStudio()

type Run = {
	Index: number, -- paso actual (indice en Config.Tutorial.Steps)
	Token: number, -- cambia al avanzar o parar (cancela las esperas viejas)
	Done: { [string]: boolean }, -- pasos cumplidos por accion mientras se esperaba
}
local runs: { [Player]: Run } = {}
local resumeIndex: { [Player]: number } = {} -- paso por el que iba si la noche acabo a medias
local finished: { [Player]: boolean } = {} -- ya la termino o salto en esta partida

local function debugPrint(text: string)
	if IS_STUDIO then
		print("[Tutorial] " .. text)
	end
end

local function isEligible(player: Player): boolean
	local data = DataService.GetData(player)
	if not data then
		return false
	end
	if IS_STUDIO and Config.Debug.StudioTutorial then
		return true
	end
	-- Todos la ven una vez, tambien los que ya jugaban antes de que existiera (2026-11-30)
	return not data.TutorialDone
end

local function finish(player: Player, skipped: boolean)
	local run = runs[player]
	if not run then
		return
	end
	runs[player] = nil
	resumeIndex[player] = nil
	finished[player] = true
	player:SetAttribute("TutorialStep", nil)
	player:SetAttribute("TutorialStepDone", nil)
	DataService.Update(player, function(d)
		d.TutorialDone = true
	end)
	if skipped then
		local step = Config.Tutorial.Steps[run.Index]
		Analytics.TutorialSkipped(player, if step then step.Id else "?")
	end
	debugPrint(string.format("%s: %s", player.Name, if skipped then "saltado" else "terminado"))
end

-- Ya cumplido en este momento (para no pedir algo que el jugador ya esta haciendo)
local function alreadyDone(player: Player, stepId: string): boolean
	if stepId == "Flashlight" then
		return player:GetAttribute("FlashlightOn") == true
	elseif stepId == "Hide" then
		return player:GetAttribute("Hidden") == true
	end
	return false
end

-- Muestra el paso actual y espera a que se cumpla o a su Timeout; luego el siguiente.
local function showStep(player: Player)
	local run = runs[player]
	if not run then
		return
	end
	local step = Config.Tutorial.Steps[run.Index]
	if not step then
		finish(player, false)
		return
	end
	run.Token += 1
	local token = run.Token
	local done = alreadyDone(player, step.Id)
	run.Done[step.Id] = done or nil
	player:SetAttribute("TutorialStepDone", if done then step.Id else nil)
	player:SetAttribute("TutorialStep", step.Id)
	debugPrint(string.format("%s: paso %d (%s)", player.Name, run.Index, step.Id))

	task.spawn(function()
		local deadline = os.clock() + step.Timeout
		-- (el ultimo paso, "Done", solo se lee: dura su Timeout)
		while os.clock() < deadline do
			task.wait(0.25)
			if runs[player] ~= run or run.Token ~= token then
				return -- saltado, noche acabada o jugador fuera
			end
			if run.Done[step.Id] then
				task.wait(1.2) -- que se vea el check antes de cambiar
				break
			end
		end
		if runs[player] ~= run or run.Token ~= token then
			return
		end
		run.Index += 1
		showStep(player)
	end)
end

-- El jugador hizo la accion del paso stepId (si es el actual, se cumple)
local function mark(player: Player, stepId: string)
	local run = runs[player]
	if not run then
		return
	end
	local step = Config.Tutorial.Steps[run.Index]
	if step and step.Id == stepId and not run.Done[stepId] then
		run.Done[stepId] = true
		player:SetAttribute("TutorialStepDone", stepId) -- (el cliente muestra el check)
		debugPrint(string.format("%s: cumplido %s", player.Name, stepId))
	end
end

local function startFor(player: Player)
	if runs[player] or finished[player] or not isEligible(player) then
		return
	end
	runs[player] = { Index = resumeIndex[player] or 1, Token = 0, Done = {} }
	showStep(player)
end

local function stopAll()
	for player, run in runs do
		resumeIndex[player] = run.Index
		run.Token += 1
		player:SetAttribute("TutorialStep", nil)
		player:SetAttribute("TutorialStepDone", nil)
	end
	table.clear(runs)
end

local function watchPlayer(player: Player)
	player:GetAttributeChangedSignal("FlashlightOn"):Connect(function()
		if player:GetAttribute("FlashlightOn") == true then
			mark(player, "Flashlight")
		end
	end)
	player:GetAttributeChangedSignal("Hidden"):Connect(function()
		if player:GetAttribute("Hidden") == true then
			mark(player, "Hide")
		end
	end)
	player:GetAttributeChangedSignal("FlashReadyAt"):Connect(function()
		mark(player, "Flash") -- cambia al usar el destello
	end)
end

function Tutorial.Start()
	MissionService.Completed:Connect(function(_mission, player: Player?)
		if player then
			mark(player, "Task")
		end
	end)

	Remotes.event("TutorialSkip").OnServerEvent:Connect(function(player: Player)
		finish(player, true)
	end)

	-- Empieza con cada noche (para los que siguen vivos al empezar) y se para al acabar
	local function onPhase()
		if GameState.Folder:GetAttribute("Phase") == "Night" then
			task.delay(4, function() -- tras el aviso de "Noche N: completen..."
				if GameState.Folder:GetAttribute("Phase") ~= "Night" then
					return
				end
				for _, player in Players:GetPlayers() do
					if player:GetAttribute("Alive") == true then
						startFor(player)
					end
				end
			end)
		else
			stopAll()
		end
	end
	GameState.Folder:GetAttributeChangedSignal("Phase"):Connect(onPhase)

	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerAdded:Connect(watchPlayer)
	Players.PlayerRemoving:Connect(function(player)
		runs[player] = nil
		resumeIndex[player] = nil
		finished[player] = nil
	end)
end

return Tutorial
