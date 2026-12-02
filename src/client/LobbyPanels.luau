--!strict
-- Registro de paneles del lobby. Cada fase registra el suyo y los botones del
-- HUD / los puestos de la plaza solo piden abrirlo por su id:
--   "Shop"         boton TIENDA          (Fase 4)
--   "Achievements" boton LOGROS          (AchievementsPanel)
--   "Classes"      puesto CLASES         (ClassPanel)
--   "Upgrades"     puesto MEJORAS        (PermanentPanel)
-- Mientras un panel no exista se muestra un aviso nativo de "Proximamente".

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Lang = require(ReplicatedStorage:WaitForChild("Shared").Lang)

local LobbyPanels = {}

local openers: { [string]: () -> () } = {}

local TITLES = {
	Shop = "Tienda",
	Achievements = "Logros",
	Rooms = "Salas",
	Classes = Lang.tr("Clases y ruleta"),
	Upgrades = "Mejoras",
}

-- Aviso nativo de Roblox (esquina inferior derecha en todos los dispositivos).
function LobbyPanels.notify(title: string, text: string, duration: number?)
	for _ = 1, 10 do
		local ok = pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = Lang.tr(title),
				Text = Lang.resolve(text),
				Duration = duration or 4,
			})
		end)
		if ok then
			return
		end
		task.wait(0.5) -- el CoreGui puede no estar listo al entrar
	end
end

function LobbyPanels.register(id: string, open: () -> ())
	openers[id] = open
end

function LobbyPanels.open(id: string)
	local open = openers[id]
	if open then
		open()
	else
		LobbyPanels.notify(TITLES[id] or id, Lang.tr("Próximamente."), 3)
	end
end

return LobbyPanels
