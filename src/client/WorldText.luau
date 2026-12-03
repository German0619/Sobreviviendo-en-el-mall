--!strict
-- WorldText (lobby y mall): traduce en tu pantalla los textos del mundo que crea el
-- servidor o que estan en el place (carteles, pantallas, avisos de los ProximityPrompt).
-- El servidor los escribe en español para todos; aqui se cambian por el idioma del
-- jugador con shared/Content (Lang.trLoose). Los nombres propios que no estan en el
-- diccionario (tiendas...) se quedan igual. Plan de traduccion, fase T6.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Lang = require(ReplicatedStorage:WaitForChild("Shared").Lang)

local WorldText = {}

local applied: { [Instance]: { [string]: string } } = setmetatable({}, { __mode = "k" }) :: any

-- Textos compuestos por el servidor con datos (cuadros de sala del lobby)
local NIGHTMARE_PREFIX = "☠ PESADILLA · " -- (cuadros de pesadilla: va delante en todos sus estados)

local function translate(text: string): string
	if string.sub(text, 1, #NIGHTMARE_PREFIX) == NIGHTMARE_PREFIX then
		return Lang.t("world.pad.nightmare") .. translate(string.sub(text, #NIGHTMARE_PREFIX + 1))
	end
	-- Placa sobre la cabeza: titulo entre comillas («Novato») y record con trofeo (🏆 Noche 6)
	local quoted = string.match(text, "^« (.+) »$")
	if quoted then
		return "« " .. translate(quoted) .. " »"
	end
	local record = string.match(text, "^🏆 (.+)$")
	if record then
		return "🏆 " .. translate(record)
	end
	local host = string.match(text, "^(.+) está creando una sala%.%.%.$")
	if host then
		return Lang.t("world.pad.creating", { name = host })
	end
	local name, seconds = string.match(text, "^Sala de (.+) · empieza en (%d+) s$")
	if name then
		return Lang.t("world.pad.open", { name = name, s = seconds })
	end
	-- (piezas con " · ", prefijo emoji o en MAYUSCULAS: ruletas y carteles de la plaza)
	return Lang.trParts(text)
end

local function apply(instance: Instance, property: string)
	local current = (instance :: any)[property]
	if type(current) ~= "string" or current == "" then
		return
	end
	local mine = applied[instance]
	if mine and mine[property] == current then
		return -- ya es el texto traducido que puse yo
	end
	local translated = translate(current)
	if translated ~= current then
		mine = mine or {}
		mine[property] = translated
		applied[instance] = mine
		;(instance :: any)[property] = translated
	end
end

local function watch(instance: Instance, properties: { string })
	for _, property in properties do
		apply(instance, property)
		instance:GetPropertyChangedSignal(property):Connect(function()
			apply(instance, property)
		end)
	end
end

local function consider(instance: Instance)
	if instance:IsA("TextLabel") or instance:IsA("TextButton") then
		if instance:FindFirstAncestorWhichIsA("SurfaceGui") or instance:FindFirstAncestorWhichIsA("BillboardGui") then
			watch(instance, { "Text" })
		end
	elseif instance:IsA("ProximityPrompt") then
		watch(instance, { "ActionText", "ObjectText" })
	end
end

function WorldText.Start()
	if Lang.language() == "es" then
		return -- ya esta en español
	end
	Workspace.DescendantAdded:Connect(consider)
	for _, instance in Workspace:GetDescendants() do
		consider(instance)
	end
end

return WorldText
