--!strict
-- Lang (lobby y mall, cliente y servidor): textos en el idioma del jugador (shared/Strings).
--
--   Lang.t(clave, datos?)    -> texto en el idioma de este cliente ("Noche 3" / "Night 3")
--   Lang.msg(clave, datos?)  -> mensaje { Key, Args } para mandarlo por un remote: el
--                              servidor no traduce, cada cliente lo traduce a su idioma
--   Lang.resolve(x)          -> x si es texto; si es un mensaje, su texto traducido
--   Lang.language()          -> "es" | "en" | "pt"
--
-- Idioma: el de la cuenta de Roblox del jugador (Player.LocaleId). Variantes del español
-- -> es, del portugues -> pt, cualquier otro -> en. En el servidor (sin jugador) es "es".
-- En Studio, Config.Debug.StudioLocale ("en", "pt") lo fuerza para probar.
-- Los datos pueden ser a su vez mensajes (p. ej. el nombre traducido de una entidad).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Config = require(script.Parent.Config)
local Strings = require(script.Parent.Strings)
local Content = require(script.Parent.Content)

local Lang = {}

export type Message = { Key: string, Args: { [string]: any }? }

local warned: { [string]: boolean } = {}
local cachedLanguage: string? = nil

local function fromLocale(locale: string?): string
	local code = string.lower(string.sub(locale or "", 1, 2))
	if code == "es" then
		return "es"
	elseif code == "pt" then
		return "pt"
	end
	return "en"
end

function Lang.language(): string
	if cachedLanguage then
		return cachedLanguage
	end
	local forced = Config.Debug.StudioLocale
	if RunService:IsStudio() and type(forced) == "string" and forced ~= "" then
		cachedLanguage = fromLocale(forced)
	elseif RunService:IsClient() then
		local player = Players.LocalPlayer
		cachedLanguage = fromLocale(player and player.LocaleId or "es")
	else
		cachedLanguage = "es"
	end
	return cachedLanguage :: string
end

-- Idioma de un jugador concreto (para el servidor, p. ej. al escribir en un cartel suyo)
function Lang.languageOf(player: Player): string
	local forced = Config.Debug.StudioLocale
	if RunService:IsStudio() and type(forced) == "string" and forced ~= "" then
		return fromLocale(forced)
	end
	return fromLocale(player.LocaleId)
end

-- Contenido de Config (nombres, descripciones...): el texto original va en español y
-- shared/Content lo traduce. Si no esta en el diccionario, se devuelve tal cual.
function Lang.trIn(language: string, text: any): any
	if type(text) ~= "string" or language == "es" then
		return text
	end
	local dict = (Content :: any)[language]
	return dict and dict[text] or text
end

function Lang.tr(text: any): any
	return Lang.trIn(Lang.language(), text)
end

local function format(template: string, args: { [string]: any }?, language: string): string
	if not args then
		return template
	end
	return (string.gsub(template, "{(%w+)}", function(name)
		local value = args[name]
		if value == nil then
			return "{" .. name .. "}"
		elseif type(value) == "table" and type(value.Key) == "string" then
			return Lang.tIn(language, value.Key, value.Args)
		end
		return tostring(Lang.trIn(language, value))
	end))
end

-- Texto de una clave en un idioma dado.
function Lang.tIn(language: string, key: string, args: { [string]: any }?): string
	local entry = (Strings :: any)[key]
	if not entry then
		if RunService:IsStudio() and not warned[key] then
			warned[key] = true
			warn("[Lang] Falta la clave: " .. key)
		end
		return key
	end
	local template = entry[language] or entry.es or key
	return format(template, args, language)
end

-- Texto de una clave en el idioma de este cliente.
function Lang.t(key: string, args: { [string]: any }?): string
	return Lang.tIn(Lang.language(), key, args)
end

-- Mensaje para mandar por un remote (lo traduce cada cliente).
function Lang.msg(key: string, args: { [string]: any }?): Message
	return { Key = key, Args = args }
end

function Lang.isMessage(value: any): boolean
	return type(value) == "table" and type(value.Key) == "string"
end

-- Texto suelto (como hasta ahora) o mensaje con clave -> texto en el idioma de este cliente.
function Lang.resolve(value: any): string
	if Lang.isMessage(value) then
		return Lang.t(value.Key, value.Args)
	end
	return tostring(Lang.tr(value))
end

return Lang
