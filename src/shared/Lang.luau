--!strict
-- Lang (lobby y mall, cliente y servidor): textos en el idioma del jugador (shared/Strings).
--
--   Lang.t(clave, datos?)    -> texto en el idioma de este cliente ("Noche 3" / "Night 3")
--   Lang.msg(clave, datos?)  -> mensaje { Key, Args } para mandarlo por un remote: el
--                              servidor no traduce, cada cliente lo traduce a su idioma
--   Lang.resolve(x)          -> x si es texto; si es un mensaje, su texto traducido
--   Lang.language()          -> "es" | "en" | "pt" | "it" | "ru"
--   Lang.number(n)           -> entero con el separador de miles del idioma ("4.624")
--
-- Idioma: el de la cuenta de Roblox del jugador (Player.LocaleId). Variantes del español
-- -> es, del portugues -> pt, del italiano -> it, del ruso -> ru, cualquier otro -> en.
-- En el servidor (sin jugador) es "es".
-- En Studio, Config.Debug.StudioLocale ("en", "pt", "it", "ru") lo fuerza para probar.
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

-- Idiomas con traduccion (Strings y Content); cualquier otro -> ingles
local SUPPORTED: { [string]: boolean } = { es = true, en = true, pt = true, it = true, ru = true }

local function fromLocale(locale: string?): string
	local code = string.lower(string.sub(locale or "", 1, 2))
	return if SUPPORTED[code] then code else "en"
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

-- Traduccion "flexible" para textos del mundo que el servidor compone con piezas
-- ("Reiniciar el generador (Sala de máquinas)", "Objeto de Moda Luna", "Noche 12"):
-- exacto -> con prefijo conocido -> "texto (detalle)" -> plantillas con %d / %s.
local looseCache: { [string]: { Prefixes: { string }, Patterns: { { Pattern: string, Template: string, Kinds: { string } } } } } = {}

local function looseData(language: string)
	local cached = looseCache[language]
	if cached then
		return cached
	end
	local dict = (Content :: any)[language] or {}
	local data = { Prefixes = {}, Patterns = {} }
	for key, translated in dict do
		local last = string.sub(key, -1)
		if #key >= 3 and (last == " " or last == "(") then
			table.insert(data.Prefixes, key)
		end
		if string.find(key, "%%[ds]") and not string.find(key, "%%%%") and not string.find(key, "%%[^ds]") then
			local kinds = {}
			local pattern = string.gsub(string.gsub(key, "[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0"), "%%([ds])", function(kind)
				table.insert(kinds, kind)
				return if kind == "d" then "(%d+)" else "(.+)"
			end)
			table.insert(data.Patterns, { Pattern = "^" .. pattern .. "$", Template = translated, Kinds = kinds })
		end
	end
	table.sort(data.Prefixes, function(a, b)
		return #a > #b
	end)
	looseCache[language] = data
	return data
end

function Lang.trLooseIn(language: string, text: any, depth: number?): any
	if type(text) ~= "string" or language == "es" or text == "" then
		return text
	end
	local dict = (Content :: any)[language]
	local exact = dict and dict[text]
	if exact then
		return exact
	end
	local level = depth or 0
	if level > 3 then
		return text
	end
	local data = looseData(language)
	for _, prefix in data.Prefixes do
		if #text > #prefix and string.sub(text, 1, #prefix) == prefix then
			local rest = string.sub(text, #prefix + 1)
			local closing = ""
			if string.sub(prefix, -1) == "(" and string.sub(rest, -1) == ")" then
				rest, closing = string.sub(rest, 1, -2), ")"
			end
			return dict[prefix] .. Lang.trLooseIn(language, rest, level + 1) .. closing
		end
	end
	local base, inner = string.match(text, "^(.-) %((.*)%)$")
	if base and base ~= "" then
		local translatedBase = Lang.trLooseIn(language, base, level + 1)
		if translatedBase ~= base then
			return translatedBase .. " (" .. Lang.trLooseIn(language, inner, level + 1) .. ")"
		end
	end
	for _, entry in data.Patterns do
		local captures = { string.match(text, entry.Pattern) }
		if #captures == #entry.Kinds and #captures > 0 then
			for i, kind in entry.Kinds do
				if kind == "d" then
					captures[i] = tonumber(captures[i])
				end
			end
			local ok, result = pcall(string.format, entry.Template, table.unpack(captures))
			if ok then
				return result
			end
		end
	end
	return text
end

function Lang.trLoose(text: any): any
	return Lang.trLooseIn(Lang.language(), text)
end

-- Un dato de un mensaje en el idioma dado: texto (Content), mensaje { Key, Args } o una
-- LISTA de cualquiera de los dos (se traduce cada elemento y se unen con ", "). El servidor
-- manda listas en vez de unirlas el mismo: unidas ya no coincidirian con el diccionario.
-- (los elementos de una lista son nombres de zonas u objetos, a veces compuestos como
-- "Sala 1" o "Almacenes Estrella P2": se traducen con la version flexible, trLooseIn)
local function formatValue(value: any, language: string, inList: boolean?): string
	if type(value) == "table" then
		if type(value.Key) == "string" then
			return Lang.tIn(language, value.Key, value.Args)
		end
		local parts = {}
		for _, item in ipairs(value) do
			table.insert(parts, formatValue(item, language, true))
		end
		return table.concat(parts, ", ")
	end
	if inList then
		return tostring(Lang.trLooseIn(language, value))
	end
	return tostring(Lang.trIn(language, value))
end

local function format(template: string, args: { [string]: any }?, language: string): string
	if not args then
		return template
	end
	return (string.gsub(template, "{(%w+)}", function(name)
		local value = args[name]
		if value == nil then
			return "{" .. name .. "}"
		end
		return formatValue(value, language)
	end))
end

-- Mensajes cuyo texto se compone al traducir (el servidor solo manda la clave y los datos)
local dynamic: { [string]: (string, { [string]: any }) -> string } = {
	-- Efecto de una mejora permanente a un nivel: { id, level }
	["perm.effect"] = function(language, args)
		local up = (Config.PermanentUpgrades :: any)[args.id]
		local level: number = args.level
		if not up or level <= 0 then
			return Lang.tIn(language, "perm.effect.none")
		end
		if up.Stat then
			local stat = (Config.Stats :: any)[up.Stat]
			return Lang.tIn(language, "perm.effect.stat", {
				pct = math.floor(up.PerLevel * level * 100 + 0.5),
				stat = string.lower(Lang.trIn(language, stat.DisplayName)),
			})
		elseif up.StartCash then
			return Lang.tIn(language, "perm.effect.cash", { n = up.StartCash * level })
		elseif up.Kit then
			local names = {}
			for n = 1, math.min(level, #up.Kit) do
				local item = (Config.ShopItems :: any)[up.Kit[n]]
				table.insert(names, Lang.trIn(language, if item then item.DisplayName else up.Kit[n]))
			end
			return table.concat(names, " + ")
		end
		return ""
	end,
}

-- Texto de una clave en un idioma dado.
function Lang.tIn(language: string, key: string, args: { [string]: any }?): string
	local compose = dynamic[key]
	if compose and args then
		return compose(language, args)
	end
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

-- Separador de miles de cada idioma (ingles "4,624"; ruso con espacio "4 624")
local THOUSANDS: { [string]: string } = { es = ".", pt = ".", it = ".", en = ",", ru = " " }

-- Numero entero con separador de miles en un idioma dado.
function Lang.numberIn(language: string, n: number): string
	local value = math.floor(math.abs(n))
	local sep = THOUSANDS[language] or ","
	local digits = tostring(value)
	local out = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1" .. string.reverse(sep))))
	if string.sub(out, 1, #sep) == sep then
		out = string.sub(out, #sep + 1)
	end
	return (if n < 0 then "-" else "") .. out
end

-- Numero entero con separador de miles en el idioma de este cliente ("4.624").
function Lang.number(n: number): string
	return Lang.numberIn(Lang.language(), n)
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
