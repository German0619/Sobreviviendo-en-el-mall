--!strict
-- Configuracion central del juego. Todo el balance vive aqui.

local Types = require(script.Parent.Types)

local Config = {}

----------------------------------------------------------------------
-- Pruebas (cambiar para probar mas rapido; dejar en los valores por defecto al publicar)
----------------------------------------------------------------------
Config.Debug = {
	-- Que place simular en Studio cuando el place no esta publicado ni tiene el
	-- atributo PlaceRole en Workspace: "Mall" (la partida) o "Lobby".
	PlaceRole = "Mall",
	-- La ruleta y los slots solo existen en el lobby. (true = permitirlos tambien en el
	-- mall dentro de Studio; desactivado: en el mall no se cambia de clase)
	ClassesInMallInStudio = false,
	BuildTestMap = true, -- construye el mall (MallBuilder) o el lobby si el place no tiene uno propio
	-- true = la partida empieza sola en cuanto hay alguien (sin esperar a que el anfitrion pulse Iniciar)
	AutoStart = false,
	StartNight = 1, -- pon 2 (Apagon), 4 (Eco), 7 (Rastro, Estatua) u 8 (Vigilante) para probarlos desde el inicio
	OnlyEnemies = nil :: { string }?, -- ej. { "Echo" }: solo salen esos tipos (para probar uno)
	Tier3MaxOverride = nil :: number?, -- ej. 3: permite varios de nivel 3 a la vez (para probarlos)
	MissionGoalOverride = nil :: number?, -- ej. 2: tareas necesarias para pasar la noche (para probar)
	-- ej. 60: segundos de 12 AM a 6 AM (luego horas extra); normal Config.Night.OvertimeSeconds
	NightLengthOverride = nil :: number?,
	OnlyEvents = nil :: { string }?, -- ej. { "Fog" }: solo salen esos eventos (para probarlos)
	EventDelayOverride = nil :: number?, -- ej. 10: segundos hasta el primer evento y entre eventos
	-- ej. "Manager" o { "Luni", "Manager" }: TODAS las noches son de ese jefe o pareja (para
	-- probarlo). Para ver el refuerzo de las vueltas, mejor StartNight = 25, 45...
	ForceBoss = nil :: (string | { string })?,
	PreparationSecondsOverride = nil :: number?,
	-- ej. 1: La Garra se agarra con esas tareas falladas (y desde cualquier noche)
	ClawFailsOverride = nil :: number?,
	-- ej. 3: La Garra se agarra sola esos segundos despues de empezar la noche (cualquier noche)
	ClawGrabOnStart = nil :: number?,
	-- SOLO en Studio:
	StudioStartCash = 0, -- billetes al empezar cada partida (ej. 5000 para probar la tienda)
	-- Diamantes que se suman al entrar (ej. 1000 para probar la ruleta).
	-- Ojo: con API Services activado se guardan en tus datos de verdad (salvo con
	-- StudioReadOnlyData).
	StudioBonusDiamonds = 0,
	-- true: en Studio tus datos se leen pero NUNCA se guardan (ni se bloquea la sesion).
	-- Para probar con diamantes, maestria, bestiario... sin tocar tu cuenta real.
	StudioReadOnlyData = true,
	-- Noches de maestria minimas para TODAS las clases al entrar (ej. 7: nivel 1, a una
	-- noche del nivel 2). Ojo: con API Services activado se guardan en tus datos de verdad.
	StudioMasteryNights = nil :: number?,
	-- Bestiario al entrar: "All" = todo desbloqueado, "Empty" = vacio (para probar el panel).
	-- Ojo: con API Services activado se guarda en tus datos de verdad.
	StudioBestiary = nil :: string?,
	-- true: en Studio la primera noche guiada sale aunque ya la hayas hecho (server/Tutorial)
	StudioTutorial = nil :: boolean?,
	-- true: en Studio los roles de la noche salen aunque juegues solo (server/NightRoles)
	StudioRolesSolo = nil :: boolean?,
	-- true: en el lobby de Studio todos tus encargos salen completados (para reclamarlos)
	StudioQuestsComplete = nil :: boolean?,
	-- true: en Studio la nota de la noche sale cerca de ti (10-25 studs) (server/NoteService)
	StudioNoteNear = nil :: boolean?,
	-- Notas del vigilante al entrar en Studio: "All" = todas (solo en el lobby, para verlas), "Empty" = ninguna
	StudioNotes = nil :: string?,
	-- true: en Studio el mall juega en modo pesadilla y en el lobby se puede activar sin
	-- haber llegado a la noche 10 (Config.Nightmare)
	StudioNightmare = nil :: boolean?,
	-- ej. 1: en Studio entras al lobby como invitado por ese UserId (server/InviteService)
	StudioInvitedBy = nil :: number?,
	-- Titulos de prueba en Studio: "All" = todos desbloqueados (para equiparlos)
	StudioTitles = nil :: string?,
	-- "en" / "pt" / "it" / "ru": en Studio ves el juego en ese idioma (shared/Lang); nil = el de tu cuenta
	StudioLocale = nil :: string?,
	-- true: en Studio la pagina de la noche es siempre la secreta (Config.Notes.Secret)
	StudioSecretNote = nil :: boolean?,
	-- Pases que se simulan como comprados en Studio (ej. { "DoubleMoney", "VIP" })
	StudioOwnedPasses = {} :: { string },
	-- Skins puestas al entrar en Studio ([objeto] = skin de Config.Skins), para probarlas en
	-- el mall (con StudioReadOnlyData lo comprado en el lobby no llega al mall). nil = nada.
	-- (ej. { Pistol = "Phoenix", Machete = "Galaxy", Taser = "Inferno" })
	StudioSkins = nil :: { [string]: string }?,
}

----------------------------------------------------------------------
-- Places y salas (Fase 6)
----------------------------------------------------------------------
-- IDs de los dos places de la experiencia (create.roblox.com -> tu experiencia -> Places).
-- 0 = aun no publicado. El mismo codigo de Rojo se sincroniza en ambos places;
-- cada uno sabe quien es por estos IDs o por el atributo PlaceRole de Workspace.
Config.Places = {
	LobbyPlaceId = 94961138619437, -- place de inicio
	MallPlaceId = 94971350910183, -- la partida (servidores reservados)
}

Config.MaxPlayersPerRoom = 5 -- poner tambien "Max Players" = 5 en la configuracion del place del mall

-- Salas (grupos) en MemoryStoreService. Se arman EN EL LOBBY: nadie viaja al mall
-- hasta que el anfitrion pulsa INICIAR PARTIDA o la sala se llena.
Config.Rooms = {
	NameMaxLength = 24,
	CodeLength = 6, -- codigo para salas privadas (y publicas)
	CodeAlphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789", -- sin 0/O ni 1/I
	InitialExpiration = 600, -- caducidad al crear/modificar la sala
	RefreshExpiration = 120, -- los servidores con miembros la renuevan cada RefreshSeconds con esta caducidad
	RefreshSeconds = 20,
	PollSeconds = 2, -- cada cuanto cada lobby revisa las salas de sus jugadores (inicio, miembros)
	ListRefreshSeconds = 5, -- cache de la lista de salas publicas en el lobby
	ListMax = 100,
	MaxTeleportAttempts = 3, -- reintentos de viaje al mall antes de sacar al jugador de la sala
	ArrivalTimeout = 25, -- en el mall: segundos maximos esperando a que lleguen todos los miembros
	-- Cuadros de sala de la plaza (PadService)
	PadStartSeconds = 40, -- la partida empieza sola este tiempo despues de abrir la sala
	PadChooseSeconds = 15, -- tiempo para elegir publica / solo amigos (si no, queda publica)
}

----------------------------------------------------------------------
-- Partida
----------------------------------------------------------------------

-- La noche se gana completando la cuota de tareas del equipo (Config.getMissionGoal):
-- el reloj avanza con el tiempo y salta a las 6 AM al completarla. Se pierde si
-- cae todo el equipo. Pasado OvertimeSeconds (6 AM), los enemigos se aceleran cada minuto.
Config.Night = {
	StartHour = 0, -- 12 AM
	EndHour = 6, -- 6 AM
	-- El reloj va de 12 AM a 6 AM en estos segundos (por tiempo, no por tareas). Si a las
	-- 6 AM falta la cuota: horas extra (reloj en rojo) y los enemigos se impacientan.
	OvertimeSeconds = 480,
	OvertimeSpeedPerMinute = 0.05, -- +5% de velocidad por minuto extra
	MaxOvertimeBonus = 0.5,
	-- Entre noches solo hay preparacion: al ganar se pasa directo a la de la siguiente.
	PreparationSeconds = 30,
	VictorySeconds = 9, -- (era 7; +2 para leer los roles de la noche) (cliente) lo que dura la pantalla de victoria al empezar la preparacion
}

-- Marcas "!" de las tareas (client/MissionMarkers): crecen al acercarte.
-- Tamano normal a FarDistance studs o mas; MaxScale veces mas grandes a NearDistance o menos.
Config.MissionMarkers = {
	FarDistance = 70,
	NearDistance = 12,
	MaxScale = 2.4,
}

-- Cuota de tareas por noche: Base + PerNight * (noche - 1) + PerExtraPlayer * (jugadores - 1)
Config.NightGoal = {
	Base = 4,
	PerNight = 1,
	PerExtraPlayer = 1.5,
	Max = 20,
}

function Config.getMissionGoal(night: number, players: number): number
	if Config.Debug.MissionGoalOverride then
		return Config.Debug.MissionGoalOverride
	end
	local g = Config.NightGoal
	local goal = g.Base + g.PerNight * (night - 1) + g.PerExtraPlayer * (math.max(players, 1) - 1)
	return math.clamp(math.floor(goal + 0.5), 1, g.Max)
end

-- Pago al completar cada noche (por jugador del equipo, vivo o caido):
--   Base + PerNight * (noche - 1) + (tareas del equipo / jugadores) + NightCompleteBonus
-- Lo de las tareas va a un fondo comun que se reparte a partes iguales.
Config.Pay = {
	Base = 100,
	PerNight = 25,
	NightCompleteBonus = 75,
}

-- Roles de la noche (server/NightRoles, 2026-11-30): al ganar la noche, cada rol va a quien
-- mas destaca (empates: todos) y da Reward billetes. Salen en la pantalla de victoria.
-- Solo con equipos de MinTeam jugadores o mas.
Config.NightRoles = {
	MinTeam = 2,
	Reward = 150, -- (era 40; subido por el usuario el 2026-11-30)
	Roles = {
		Worker = { Title = "Empleado del mes" }, -- mas tareas
		Reviver = { Title = "Reanimador" }, -- mas compañeros revividos
		Hunter = { Title = "Cazador" }, -- mas enemigos matados
		Untouchable = { Title = "Intocable" }, -- no cayo y es quien menos daño recibio
	},
}

----------------------------------------------------------------------
-- Estadisticas y mejoras
----------------------------------------------------------------------
Config.Stats = {
	Health = {
		DisplayName = "Vida",
		Base = 100,
		PerLevel = 10,
		MaxLevel = 10,
		BaseCost = 150,
		CostGrowth = 1.35,
	},
	Stamina = {
		DisplayName = "Estamina",
		Base = 100,
		PerLevel = 12,
		MaxLevel = 10,
		BaseCost = 120,
		CostGrowth = 1.3,
	},
	Battery = {
		DisplayName = "Batería de linterna",
		Base = 120, -- segundos de luz
		PerLevel = 15,
		MaxLevel = 10,
		BaseCost = 100,
		CostGrowth = 1.3,
	},
	WalkSpeed = {
		DisplayName = "Velocidad",
		Base = 14,
		PerLevel = 0.5,
		MaxLevel = 8,
		BaseCost = 200,
		CostGrowth = 1.45,
	},
} :: { [string]: Types.StatConfig }

Config.StatOrder = { "Health", "Stamina", "Battery", "WalkSpeed" }

Config.Movement = {
	SprintMultiplier = 1.6,
	StaminaDrainPerSecond = 20,
	StaminaRegenPerSecond = 12,
	StaminaRegenDelay = 1.2,
}

Config.Flashlight = {
	DrainPerSecond = 1, -- segundos de bateria por segundo encendida
	Range = 45,
	Angle = 38, -- angulo del SpotLight (visual): cono estrecho, haz recto de linterna
	Brightness = 3,
	DetectHalfAngle = 22, -- cono (grados) en el que la linterna "alumbra" a un enemigo
}

function Config.getUpgradeCost(statName: string, currentLevel: number): number?
	local stat = Config.Stats[statName]
	if not stat or currentLevel >= stat.MaxLevel then
		return nil
	end
	return math.floor(stat.BaseCost * stat.CostGrowth ^ currentLevel)
end

----------------------------------------------------------------------
-- Clases
----------------------------------------------------------------------
Config.Rarities = {
	Common = { DisplayName = "Común", Order = 1, Color = Color3.fromRGB(190, 190, 190) },
	Rare = { DisplayName = "Rara", Order = 2, Color = Color3.fromRGB(70, 140, 255) },
	Epic = { DisplayName = "Épica", Order = 3, Color = Color3.fromRGB(170, 80, 255) },
	Legendary = { DisplayName = "Legendaria", Order = 4, Color = Color3.fromRGB(255, 180, 40) },
	Mythic = { DisplayName = "Mítica", Order = 5, Color = Color3.fromRGB(255, 70, 120) },
}

Config.DefaultClass = "Conserje"

-- Las clases se obtienen con la ruleta (Config.Roulette) y se guardan en slots.
-- Modifiers: multiplicadores de estadisticas. Perks: habilidades que leen otros sistemas.
Config.Classes = {
	-- Comun
	Conserje = {
		DisplayName = "Conserje",
		Rarity = "Common",
		Description = "Equilibrado. Un poco de todo.",
		Modifiers = {},
		Perks = {},
	},
	Corredor = {
		DisplayName = "Corredor",
		Rarity = "Common",
		Description = "+10% de velocidad al caminar.",
		Modifiers = { WalkSpeed = 1.10 },
		Perks = {},
	},
	Atleta = {
		DisplayName = "Atleta",
		Rarity = "Common",
		Description = "+30% de estamina.",
		Modifiers = { Stamina = 1.30 },
		Perks = {},
	},

	-- Rara
	Electricista = {
		DisplayName = "Electricista",
		Rarity = "Rare",
		Description = "Repara un 50% más rápido. Sus destellos gastan la mitad de batería.",
		Modifiers = {},
		Perks = { RepairSpeed = 1.5, FlashCostMultiplier = 0.5, FlashCooldownMultiplier = 0.7 },
	},
	Guardia = {
		DisplayName = "Guardia",
		Rarity = "Rare",
		Description = "+30% de vida. Porrazo: empuja y aturde a los enemigos cercanos.",
		Modifiers = { Health = 1.30 },
		Perks = { Shove = true },
	},
	Ahorrador = {
		DisplayName = "Ahorrador",
		Rarity = "Rare",
		Description = "+15% de pago por noche.",
		Modifiers = {},
		Perks = { PayBonus = 0.15 },
	},

	-- Epica
	VisionNocturna = {
		DisplayName = "Visión nocturna",
		Rarity = "Epic",
		Description = "Ve en la oscuridad sin linterna.",
		Modifiers = {},
		Perks = { NightVision = true },
	},
	Medium = {
		DisplayName = "Médium",
		Rarity = "Epic",
		Description = "Ve a los fantasmas a través de las paredes.",
		Modifiers = {},
		Perks = { SeeGhostsThroughWalls = true },
	},

	-- Legendaria
	Sombra = {
		DisplayName = "Sombra",
		Rarity = "Legendary",
		Description = "Los enemigos tardan el doble en detectarte.",
		Modifiers = {},
		Perks = { DetectionDelay = 2.0 },
	},
	Medico = {
		DisplayName = "Médico",
		Rarity = "Legendary",
		Description = "Revive GRATIS a sus compañeros (los demás necesitan Robux).",
		Modifiers = {},
		Perks = { FreeRevive = true, ReviveSpeed = 2.0 },
	},

	-- Mitica
	GuardianLunar = {
		DisplayName = "Guardián lunar",
		Rarity = "Mythic",
		Description = "Protector de Plaza Luna: más resistente, ve en la oscuridad y a los fantasmas.",
		Modifiers = { Health = 1.5, Stamina = 1.5, WalkSpeed = 1.15 },
		Perks = { NightVision = true, SeeGhostsThroughWalls = true },
	},
	ConserjeExperimentado = {
		DisplayName = "Conserje experimentado",
		Rarity = "Mythic",
		Description = "Lo ha visto todo: tiene las habilidades de todas las demás clases.",
		Modifiers = {}, -- se rellenan abajo con lo mejor de cada clase
		Perks = {},
	},
} :: { [string]: Types.ClassDef }

-- El Conserje experimentado reune lo mejor de TODAS las clases no miticas
-- (se calcula, asi hereda tambien las clases que se agreguen despues):
--   Modifiers: el mayor de cada estadistica.
--   Perks: true si alguna lo tiene; numeros: el menor si es un "...Multiplier"
--   (menos coste/espera es mejor), si no el mayor.
do
	local veteran = Config.Classes.ConserjeExperimentado
	for _, class in Config.Classes do
		if class.Rarity ~= "Mythic" then
			for stat, mult in class.Modifiers do
				veteran.Modifiers[stat] = math.max(veteran.Modifiers[stat] or 1, mult)
			end
			for perk, value in class.Perks do
				local current = veteran.Perks[perk]
				if type(value) == "number" then
					if current == nil then
						veteran.Perks[perk] = value
					elseif string.sub(perk, -10) == "Multiplier" then
						veteran.Perks[perk] = math.min(current, value)
					else
						veteran.Perks[perk] = math.max(current, value)
					end
				elseif value then
					veteran.Perks[perk] = value
				end
			end
		end
	end
end

-- Maestria de clase: cada clase sube de nivel con las noches que sobrevives llevandola
-- equipada (data.ClassMastery[clase] = noches). Se guarda POR CLASE: no se pierde aunque
-- la ruleta reemplace la clase del slot, y vuelve si la consigues otra vez.
--   Nights[n]: noches acumuladas para el nivel n (el maximo es #Nights).
--   Modifiers: se SUMA al modificador de la clase por nivel (Corredor 1.10 + 0.01 x 5 = 1.15).
--   Perks: se suma al valor numerico de la habilidad por nivel (Sombra 2.0 + 0.1 x 5 = 2.5).
Config.ClassMastery = {
	Nights = { 3, 8, 15, 25, 40 },
	Classes = {
		Conserje = { Modifiers = { Health = 0.02, Stamina = 0.02, Battery = 0.02 } },
		Corredor = { Modifiers = { WalkSpeed = 0.01 } },
		Atleta = { Modifiers = { Stamina = 0.04 } },
		Electricista = { Perks = { RepairSpeed = 0.1 } },
		Guardia = { Modifiers = { Health = 0.04 } },
		Ahorrador = { Perks = { PayBonus = 0.02 } },
		VisionNocturna = { Modifiers = { Battery = 0.05 } },
		Medium = { Modifiers = { Health = 0.03 } },
		Sombra = { Perks = { DetectionDelay = 0.1 } },
		Medico = { Perks = { ReviveSpeed = 0.2 } },
		GuardianLunar = { Modifiers = { Health = 0.02, Stamina = 0.02, WalkSpeed = 0.02 } },
		ConserjeExperimentado = { Modifiers = { Health = 0.02, Stamina = 0.02, Battery = 0.02 } },
	} :: { [string]: { Modifiers: { [string]: number }?, Perks: { [string]: number }? } },
}

-- Nivel de maestria con `nights` noches. Devuelve (nivel, noches para el siguiente o nil).
function Config.getMasteryLevel(nights: number): (number, number?)
	local level = 0
	for n, needed in Config.ClassMastery.Nights do
		if nights >= needed then
			level = n
		else
			return level, needed
		end
	end
	return level, nil
end

-- Modificadores y habilidades de una clase con su maestria (tablas en cache: no modificar).
local masteredCache: { [string]: { Modifiers: { [string]: number }, Perks: { [string]: any } } } = {}
function Config.getMasteredClass(className: string, level: number): { Modifiers: { [string]: number }, Perks: { [string]: any } }
	local def = Config.Classes[className] or Config.Classes[Config.DefaultClass]
	level = math.clamp(math.floor(level), 0, #Config.ClassMastery.Nights)
	local key = className .. ":" .. level
	local cached = masteredCache[key]
	if cached then
		return cached
	end
	local mastery = Config.ClassMastery.Classes[className] or {}
	local modifiers = table.clone(def.Modifiers)
	local perks = table.clone(def.Perks)
	for stat, perLevel in mastery.Modifiers or {} do
		modifiers[stat] = (modifiers[stat] or 1) + perLevel * level
	end
	for perk, perLevel in mastery.Perks or {} do
		local base = perks[perk]
		perks[perk] = (if type(base) == "number" then base else 0) + perLevel * level
	end
	local result = { Modifiers = modifiers, Perks = perks }
	masteredCache[key] = result
	return result
end

-- Orden en la ventana de clases / probabilidades
Config.ClassOrder = {
	"Conserje",
	"Corredor",
	"Atleta",
	"Electricista",
	"Guardia",
	"Ahorrador",
	"VisionNocturna",
	"Medium",
	"Sombra",
	"Medico",
	"GuardianLunar",
	"ConserjeExperimentado",
}

-- Ruleta de clases (en el lobby, antes de crear partida). Cada giro cuesta diamantes.
-- Los pesos se convierten en porcentajes y SIEMPRE se muestran al jugador.
-- El Medico es la mas dificil de conseguir (revive gratis).
Config.Roulette = {
	SpinCost = 100, -- diamantes por giro
	DefaultSlots = 1, -- slots gratis
	MaxSlots = 5, -- maximo comprando slots con Robux
	Weights = {
		-- Los pesos suman 100, asi que cada uno es su % (el Conserje cede lo de las miticas)
		Conserje = 22.44,
		Corredor = 20,
		Atleta = 20,
		Electricista = 9,
		Guardia = 9,
		Ahorrador = 9,
		VisionNocturna = 4.5, -- Epica
		Medium = 2.5, -- Epica
		Sombra = 2.5, -- Legendaria
		Medico = 1, -- Legendaria
		GuardianLunar = 0.05, -- Mitica
		ConserjeExperimentado = 0.01, -- Mitica: 1 entre 10.000
	},
	-- Tiro afortunado (Robux, Config.DevProducts.LuckySpin): solo sale una clase de
	-- estas rarezas, con los mismos pesos relativos. Sus % tambien se muestran siempre.
	LuckyRarities = { Epic = true, Legendary = true, Mythic = true },
	-- Segundos que dura la animacion del giro (la placa sobre la cabeza espera a que termine)
	RevealSeconds = 3,
}

-- Probabilidades en % de la ruleta (lucky = tiro afortunado), en el orden de Config.ClassOrder.
-- Las usan el servidor (para sortear) y el cliente (para mostrarlas).
function Config.getRouletteWeights(lucky: boolean?): { [string]: number }
	local weights = {}
	for className, weight in Config.Roulette.Weights do
		local class = Config.Classes[className]
		if class and (not lucky or Config.Roulette.LuckyRarities[class.Rarity]) then
			weights[className] = weight
		end
	end
	return weights
end

function Config.getRouletteOdds(lucky: boolean?): { { Class: string, Percent: number } }
	local weights = Config.getRouletteWeights(lucky)
	local total = 0
	for _, w in weights do
		total += w
	end
	local list = {}
	for _, className in Config.ClassOrder do
		local w = weights[className]
		if w and total > 0 then
			table.insert(list, { Class = className, Percent = w / total * 100 })
		end
	end
	return list
end

-- Diamantes: moneda permanente (ruleta). Tambien se compran con Robux.
Config.Diamonds = {
	MilestoneNights = 5, -- cada 5 noches sobrevividas (contando todas tus partidas)...
	MilestoneReward = 100, -- ...ganas 100 diamantes
}

-- Logros: dan diamantes. Los comprueba ClassService al terminar cada noche.
-- BestNight: se consigue al sobrevivir esa noche.
-- Se DESBLOQUEAN solos al llegar a la meta y los diamantes se dan al RECLAMARLOS
-- en el panel LOGROS del lobby (AchievementService). Los jefes sumaran los suyos.
-- Stat: que se mide (ver Config.getAchievementProgress). Goal: la meta.
Config.Achievements = {
	FirstRun = { DisplayName = "Primer día", Description = "Juega tu primera partida.", Stat = "RunsPlayed", Goal = 1, Diamonds = 25 },
	FirstNight = { DisplayName = "Primer turno", Description = "Sobrevive tu primera noche.", Stat = "BestNight", Goal = 1, Diamonds = 50 },
	ReachNight5 = { DisplayName = "Turno largo", Description = "Sobrevive la noche 5.", Stat = "BestNight", Goal = 5, Diamonds = 150 },
	ReachNight10 = {
		DisplayName = "Veterano del turno noche",
		Description = "Sobrevive la noche 10.",
		Stat = "BestNight",
		Goal = 10,
		Diamonds = 300,
	},
	ReachNight20 = {
		DisplayName = "Leyenda de Plaza Luna",
		Description = "Sobrevive la noche 20.",
		Stat = "BestNight",
		Goal = 20,
		Diamonds = 600,
	},
	Survive25 = { DisplayName = "Insomne", Description = "Sobrevive 25 noches en total.", Stat = "NightsSurvived", Goal = 25, Diamonds = 150 },
	Missions10 = { DisplayName = "Manos a la obra", Description = "Completa 10 tareas.", Stat = "MissionsCompleted", Goal = 10, Diamonds = 50 },
	Missions100 = { DisplayName = "Empleado del mes", Description = "Completa 100 tareas.", Stat = "MissionsCompleted", Goal = 100, Diamonds = 200 },
	Money10k = { DisplayName = "Buen sueldo", Description = "Gana 10.000 billetes en total.", Stat = "MoneyEarned", Goal = 10000, Diamonds = 100 },
	EpicClass = { DisplayName = "Suerte épica", Description = "Consigue una clase Épica o mejor.", Stat = "BestRarity", Goal = 3, Diamonds = 75 },
	LegendaryClass = {
		DisplayName = "Leyenda en la ruleta",
		Description = "Consigue una clase Legendaria o mejor.",
		Stat = "BestRarity",
		Goal = 4,
		Diamonds = 200,
	},
	MythicClass = { DisplayName = "Mito viviente", Description = "Consigue una clase Mítica.", Stat = "BestRarity", Goal = 5, Diamonds = 1000 },
	-- Un logro por jefe (Lifetime.Boss_<Id>, lo suma BossService)
	BossLuni = { DisplayName = "Fin de la función", Description = "Vence a Luni, la mascota (noche 5).", Stat = "Boss_Luni", Goal = 1, Diamonds = 150 },
	BossManager = { DisplayName = "Despido fulminante", Description = "Vence al Gerente (noche 10).", Stat = "Boss_Manager", Goal = 1, Diamonds = 250 },
	BossCollector = {
		DisplayName = "Colección incompleta",
		Description = "Vence al Coleccionista (noche 15).",
		Stat = "Boss_Collector",
		Goal = 1,
		Diamonds = 350,
	},
	BossCentral = { DisplayName = "Desconectada", Description = "Vence a La Central (noche 20).", Stat = "Boss_Central", Goal = 1, Diamonds = 500 },
}

Config.AchievementOrder = {
	"FirstRun",
	"FirstNight",
	"ReachNight5",
	"ReachNight10",
	"ReachNight20",
	"Survive25",
	"Missions10",
	"Missions100",
	"Money10k",
	"EpicClass",
	"LegendaryClass",
	"MythicClass",
	"BossLuni",
	"BossManager",
	"BossCollector",
	"BossCentral",
}

-- Titulos equipables (server/TitleService, client/TitlesPanel, 2026-11-30): se desbloquean
-- solos con tus records (Stat/Goal, ver Config.getTitleProgress) y se equipa uno en LOGROS >
-- TITULOS. Salen en el chat ([Titulo]), en la placa del lobby y sobre la cabeza en el mall.
Config.Titles = {
	Color = Color3.fromRGB(150, 220, 255),
	Order = {
		"FirstShift", "Veteran", "Legend", "EternalNight", "Insomniac", "Survivor",
		"EmployeeOfMonth", "Tireless", "Millionaire", "Exterminator", "GuardianAngel", "Shadow",
		"BossHunter", "BossOfBosses", "Nightmare", "LivingNightmare", "Encyclopedia", "Archivist",
		"Recruiter", "QuietLife",
	},
	Entries = {
		FirstShift = { Text = "Novato", How = "Sobrevive tu primera noche.", Stat = "BestNight", Goal = 1 },
		Veteran = { Text = "Veterano", How = "Sobrevive la noche 10.", Stat = "BestNight", Goal = 10 },
		Legend = { Text = "Leyenda de Plaza Luna", How = "Sobrevive la noche 20.", Stat = "BestNight", Goal = 20 },
		Insomniac = { Text = "Insomne", How = "Sobrevive 25 noches en total.", Stat = "NightsSurvived", Goal = 25 },
		EmployeeOfMonth = { Text = "Empleado del mes", How = "Completa 100 tareas.", Stat = "MissionsCompleted", Goal = 100 },
		BossHunter = { Text = "Cazajefes", How = "Vence a los 4 jefes.", Stat = "BossesKinds", Goal = 4 },
		Nightmare = { Text = "Pesadilla", How = "Sobrevive la noche 10 en modo pesadilla.", Stat = "BestNightmare", Goal = 10 },
		Archivist = { Text = "Archivista", How = "Encuentra las 12 notas del vigilante.", Stat = "Notes", Goal = 12 },
		Recruiter = { Text = "Reclutador", How = "Invita a 3 amigos que sobrevivan su primera noche.", Stat = "Invites", Goal = 3 },
		-- Tanda 2 (2026-11-30)
		EternalNight = { Text = "Noche eterna", How = "Sobrevive la noche 30.", Stat = "BestNight", Goal = 30 },
		Survivor = { Text = "Superviviente", How = "Sobrevive 100 noches en total.", Stat = "NightsSurvived", Goal = 100 },
		Tireless = { Text = "Incansable", How = "Completa 500 tareas.", Stat = "MissionsCompleted", Goal = 500 },
		Millionaire = { Text = "Millonario", How = "Gana 100.000 billetes en total.", Stat = "MoneyEarned", Goal = 100000 },
		Exterminator = { Text = "Exterminador", How = "Mata a 250 enemigos.", Stat = "EnemiesKilled", Goal = 250 },
		GuardianAngel = { Text = "Ángel de la guarda", How = "Revive a 25 compañeros.", Stat = "Revives", Goal = 25 },
		Shadow = { Text = "Sombra", How = "Escóndete 150 veces.", Stat = "Hides", Goal = 150 },
		BossOfBosses = { Text = "Jefe de jefes", How = "Vence a 20 jefes.", Stat = "BossesDefeated", Goal = 20 },
		LivingNightmare = { Text = "Pesadilla viviente", How = "Sobrevive la noche 20 en modo pesadilla.", Stat = "BestNightmare", Goal = 20 },
		Encyclopedia = { Text = "Enciclopedia", How = "Completa el bestiario: encuentra las 20 entidades.", Stat = "Bestiary", Goal = 20 },
		-- Secreto: la nota escondida (Config.Notes.Secret). Hasta tenerlo no se dice como.
		QuietLife = { Text = "Vida tranquila", How = "Encuentra una página muy rara en el mall.", Stat = "SecretNote", Goal = 1, Secret = true },
	},
}

-- Progreso de un titulo con los datos guardados (los Stat de logros y algunos propios).
function Config.getTitleProgress(data: any, title: any): number
	local stat = title.Stat
	if stat == "BossesKinds" then
		local n = 0
		for _, bossId in { "Luni", "Manager", "Collector", "Central" } do
			if ((data.Lifetime or {})["Boss_" .. bossId] or 0) > 0 then
				n += 1
			end
		end
		return n
	elseif stat == "BestNightmare" then
		return data.BestNightmare or 0
	elseif stat == "Notes" then
		-- (solo las 12 del vigilante: la secreta no cuenta)
		local n = 0
		for _, noteId in Config.Notes.Order do
			if (data.Notes or {})[noteId] then
				n += 1
			end
		end
		return n
	elseif stat == "SecretNote" then
		return if (data.Notes or {})[Config.Notes.Secret.Id] then 1 else 0
	elseif stat == "Invites" then
		return (data.Invites and data.Invites.Count) or 0
	elseif stat == "Bestiary" then
		local n = 0
		for _, has in data.Bestiary or {} do
			if has then
				n += 1
			end
		end
		return n
	end
	-- (el resto: Lifetime.<Stat>, como los logros; EnemiesKilled, Revives y Hides los
	-- suma NightManager)
	return Config.getAchievementProgress(data, title)
end

-- Invitar amigos (server/InviteService, client/InvitePrompt, 2026-11-30): el boton INVITAR
-- del lobby abre la invitacion de Roblox. Si el amigo entra por ella por primera vez y
-- sobrevive su primera noche, los dos ganan Diamonds (como mucho MaxRewarded amigos por
-- jugador). Con 3 se consigue el titulo Reclutador.
Config.Invites = {
	Diamonds = 300,
	MaxRewarded = 10,
	Store = "InviteRewards_v1", -- (DataStore: premios pendientes para quien invito)
	Message = "¡Ven a sobrevivir conmigo en Plaza Luna! Si aguantas tu primera noche, los dos ganamos diamantes.",
}

-- Encargos (server/QuestService + client/QuestsPanel, 2026-11-30): cada dia (UTC) 3 diarios
-- y cada semana (lunes UTC) 2 semanales, sorteados por jugador de estas listas. Avanzan
-- jugando en el mall y se reclaman en el panel ENCARGOS del lobby (diamantes ganados).
-- Stat: lo que cuenta (QuestService.Add / SetMax). "ReachNight" es el maximo alcanzado
-- (sobrevivir esa noche en una partida), el resto se suman.
Config.Quests = {
	DailyCount = 3,
	WeeklyCount = 2,
	Daily = {
		Tasks5 = { Text = "Completa 5 tareas", Stat = "Tasks", Goal = 5, Diamonds = 20 },
		Tasks12 = { Text = "Completa 12 tareas", Stat = "Tasks", Goal = 12, Diamonds = 35 },
		Nights2 = { Text = "Sobrevive 2 noches", Stat = "Nights", Goal = 2, Diamonds = 25 },
		CleanNight = { Text = "Sobrevive una noche sin caer", Stat = "CleanNights", Goal = 1, Diamonds = 30 },
		Kills5 = { Text = "Mata a 5 enemigos", Stat = "Kills", Goal = 5, Diamonds = 25 },
		Hide5 = { Text = "Escóndete 5 veces", Stat = "Hides", Goal = 5, Diamonds = 20 },
		Revive1 = { Text = "Revive a un compañero", Stat = "Revives", Goal = 1, Diamonds = 30 },
		Role1 = { Text = "Gana un rol de la noche", Stat = "Roles", Goal = 1, Diamonds = 30 },
		Night3 = { Text = "Sobrevive hasta la noche 3", Stat = "ReachNight", Goal = 3, Diamonds = 25 },
		Night5 = { Text = "Sobrevive hasta la noche 5", Stat = "ReachNight", Goal = 5, Diamonds = 40 },
	},
	Weekly = {
		Tasks60 = { Text = "Completa 60 tareas", Stat = "Tasks", Goal = 60, Diamonds = 120 },
		Nights15 = { Text = "Sobrevive 15 noches", Stat = "Nights", Goal = 15, Diamonds = 120 },
		Night10 = { Text = "Sobrevive hasta la noche 10", Stat = "ReachNight", Goal = 10, Diamonds = 150 },
		CleanNights5 = { Text = "Sobrevive 5 noches sin caer", Stat = "CleanNights", Goal = 5, Diamonds = 130 },
		Kills40 = { Text = "Mata a 40 enemigos", Stat = "Kills", Goal = 40, Diamonds = 110 },
		Revives8 = { Text = "Revive a 8 compañeros", Stat = "Revives", Goal = 8, Diamonds = 140 },
		Roles8 = { Text = "Gana 8 roles de la noche", Stat = "Roles", Goal = 8, Diamonds = 140 },
		Boss1 = { Text = "Vence a un jefe", Stat = "Bosses", Goal = 1, Diamonds = 150 },
	},
}

-- Progreso actual de un logro segun los datos guardados del jugador.
function Config.getAchievementProgress(data: any, achievement: any): number
	local stat = achievement.Stat
	if stat == "BestNight" then
		return data.BestNight or 0
	elseif stat == "BestRarity" then
		-- La mejor rareza que tienes en tus slots (1 Comun ... 5 Mitica)
		local best = 0
		for _, className in data.ClassSlots or {} do
			local class = Config.Classes[className]
			local rarity = class and Config.Rarities[class.Rarity]
			if rarity then
				best = math.max(best, rarity.Order)
			end
		end
		return best
	end
	return (data.Lifetime and data.Lifetime[stat]) or 0
end

----------------------------------------------------------------------
-- VIP (Game Pass Config.GamePasses.VIP)
----------------------------------------------------------------------
Config.VIP = {
	DailyDiamonds = 50, -- se reclaman una vez por dia (UTC) en el panel LOGROS
	SpinDiscount = 0.2, -- la ruleta cuesta un 20% menos
}

-- Diamantes que cuesta un giro de la ruleta (VIP con descuento).
function Config.getSpinCost(isVip: boolean?): number
	local discount = if isVip then Config.VIP.SpinDiscount else 0
	return math.floor(Config.Roulette.SpinCost * (1 - discount) + 0.5)
end

----------------------------------------------------------------------
-- Revivir y deteccion
----------------------------------------------------------------------
-- Revivir cuesta Robux (producto Config.DevProducts.Revive), salvo con el Medico.
Config.Revive = {
	HoldSeconds = 8, -- lo que mantiene E el Medico (dividido por su ReviveSpeed)
	HealthFraction = 0.5, -- vida con la que vuelves
	WipeGraceSeconds = 12, -- si caen todos: segundos para revivir con Robux antes de perder
	-- Al revivir PAGANDO (Robux o ficha): los enemigos te ignoran y no te hacen dano
	-- durante este tiempo (escudo visible). El revivir gratis del Medico no lo da.
	PaidProtectionSeconds = 20,
}

-- Los enemigos tienen que "notarte" antes de perseguirte.
Config.Detection = {
	BaseTime = 0.6, -- segundos viendote para detectarte (x DetectionDelay de la clase Sombra)
	Memory = 6, -- segundos que te siguen buscando tras perderte de vista
	SenseRange = 90, -- distancia maxima de vision (x SenseMultiplier de Config.getDifficulty)
	CloseRange = 8, -- a esta distancia te sienten aunque no te vean
	-- Dejan de perseguirte (todos menos la Estatua; el Cazador y el olor del Rastro van aparte):
	GiveUpSeconds = 15, -- tras perseguirte este tiempo...
	GiveUpDistance = 45, -- ...o si les sacas esta distancia (y te alejaste GiveUpGap desde
	GiveUpGap = 10, --     lo mas cerca que llegaron: que te vean de lejos no basta)
	IgnoreSeconds = 10, -- despues te ignoran este tiempo (pueden ir a por otro)
}

----------------------------------------------------------------------
-- Tienda del mall (dinero del juego)
----------------------------------------------------------------------
-- Los objetos son POR VIDA: se pierden al morir o salir de la partida.
-- Use: que hace al usarlo (tecla Hotkey). Unique: solo puedes llevar uno (no se gasta).
Config.ShopItems = {
	Battery = {
		DisplayName = "Batería",
		Price = 75,
		Description = "Recarga la linterna al 100%.",
		MaxStack = 5,
		Use = "RechargeBattery",
		Hotkey = 1,
	},
	Medkit = {
		DisplayName = "Botiquín",
		Price = 150,
		Description = "Cura 50 de vida.",
		MaxStack = 3,
		Use = "Heal",
		Amount = 50,
		Hotkey = 2,
	},
	Flare = {
		DisplayName = "Bengala",
		Price = 120,
		Description = "Ilumina una zona 20 s. El Apagón no puede entrar.",
		MaxStack = 3,
		Use = "ThrowFlare",
		Hotkey = 3,
	},
	Firecracker = {
		DisplayName = "Petardo",
		Price = 90,
		Description = "Lánzalo: atrae a los enemigos cercanos unos segundos.",
		MaxStack = 3,
		Use = "ThrowFirecracker",
		Hotkey = 4,
	},
	FlashlightPro = {
		DisplayName = "Linterna Pro",
		Price = 1200,
		Description = "Haz más amplio y 25% menos consumo.",
		Unique = true,
	},

	-- Armas (Weapon = true): se pueden llevar todas (una casilla de la mochila cada una);
	-- [R] usa la que tienes en la mano o la ultima que tuviste. Se pierden al morir (salvo
	-- al revivir pagando). Datos en Config.Weapons. Precios escalonados (2026-11-24): el
	-- taser no se puede comprar antes de terminar la noche 5 (sin el pase x2 Billetes), y
	-- cada vez que se vuelve a comprar en la misma partida cuesta RebuyGrowth mas.
	Taser = {
		DisplayName = "Taser",
		Price = 3200,
		RebuyGrowth = 0.25, -- +25% cada vez que lo vuelves a comprar en la partida
		Description = "Aturde 10 s al enemigo de enfrente (nivel 3: 1 s). 10 usos.",
		Weapon = true,
	},
	Extinguisher = {
		DisplayName = "Extintor",
		Price = 1100,
		Description = "Nube que ciega a los enemigos 5 s. Útil contra el Rastro. 6 usos.",
		Weapon = true,
	},
	WetFloorSign = {
		DisplayName = "Cartel de piso mojado",
		Price = 700,
		Description = "Trampa: los enemigos que pasan resbalan y van muy lentos. 3 usos.",
		Weapon = true,
	},
	UVFlashlight = {
		DisplayName = "Linterna UV",
		Price = 1600,
		Description = "Enciende la luz UV: revela al Eco de lejos. Gasta más batería.",
		Weapon = true,
	},
	Mop = {
		DisplayName = "Trapeador",
		Price = 400,
		Description = "Empujón corto que aturde 1.5 s. Sin límite de usos.",
		Weapon = true,
	},
	-- Armas con DANO (Fase 16, Config.Combat): hieren y matan (salvo jefes, la Estatua y
	-- los que no tienen cuerpo). El enemigo muerto reaparece lejos al minuto.
	Machete = {
		DisplayName = "Machete",
		Price = 5000,
		Description = "Tajo cuerpo a cuerpo que hiere: mata a un enemigo de nivel 1 en 3 golpes, de nivel 2 en 5 y de nivel 3 en 9. Se desgasta: 40 golpes.",
		Weapon = true,
	},
	-- Solo con el pase Pistola (no se vende en la tienda): 12 balas cada noche
	Pistol = {
		DisplayName = "Pistola",
		Description = "Apunta con la mirilla. Mata a un enemigo de nivel 1 en 2 tiros, de nivel 2 en 3 y de nivel 3 en 6. 12 balas que se recargan cada noche.",
		Weapon = true,
		PassOnly = true,
	},
	-- Solo con el pase Escopeta: 6 cartuchos cada noche, corto alcance
	Shotgun = {
		DisplayName = "Escopeta",
		Description = "Mirilla circular: da a todos los enemigos de dentro del círculo (corto alcance). Mata a uno de nivel 1 o 2 de un tiro y de nivel 3 en 2. 6 cartuchos que se recargan cada noche.",
		Weapon = true,
		PassOnly = true,
	},

	-- Exclusivos del Mercader nocturno (MerchantOnly: no salen en la tienda del mall).
	-- Van en la mochila como los demas (Config.MerchantOrder).
	BigMedkit = {
		DisplayName = "Botiquín grande",
		Price = 250,
		Description = "Cura 100 de vida. Solo lo vende el mercader nocturno.",
		MaxStack = 2,
		Use = "Heal",
		Amount = 100,
		MerchantOnly = true,
	},
	MagnesiumFlare = {
		DisplayName = "Bengala de magnesio",
		Price = 220,
		Description = "Alumbra más y dura más del doble que una bengala. Solo la vende el mercader nocturno.",
		MaxStack = 2,
		Use = "ThrowFlare",
		Flare = { Duration = 45, Radius = 28 },
		MerchantOnly = true,
	},
	LithiumBattery = {
		DisplayName = "Batería de litio",
		Price = 180,
		Description = "Recarga la linterna y durante 60 s no gasta batería. Solo la vende el mercader nocturno.",
		MaxStack = 2,
		Use = "LithiumBattery",
		FreeSeconds = 60,
		MerchantOnly = true,
	},
	BigFirecracker = {
		DisplayName = "Petardo gordo",
		Price = 160,
		Description = "Se lanza más lejos y atrae a los enemigos de mucho más lejos y durante más tiempo. Solo lo vende el mercader nocturno.",
		MaxStack = 2,
		Use = "ThrowFirecracker",
		Firecracker = { Duration = 14, Radius = 130, ThrowRange = 40 },
		MerchantOnly = true,
	},
	SmokeBomb = {
		DisplayName = "Bomba de humo",
		Price = 200,
		Description = "Una nube a tu alrededor: los enemigos no te ven durante 8 s. Para escapar. Solo la vende el mercader nocturno.",
		MaxStack = 2,
		Use = "SmokeBomb",
		Radius = 14,
		Duration = 8,
		MerchantOnly = true,
	},
	MysterySoda = {
		DisplayName = "Soda misteriosa",
		Price = 150,
		Description = "Una soda buena al azar, que dura 1,5 veces más. Solo la vende el mercader nocturno.",
		MaxStack = 2,
		Use = "MysterySoda",
		DurationMultiplier = 1.5,
		MerchantOnly = true,
	},
}

-- Skins (solo esteticas) de lo que se lleva en la mano (HeldModels). Cada una pinta las
-- piezas marcadas: Body (cuerpo), Accent (detalles), Glow (luces del arma) y Lens.
-- Rarity: Config.Rarities (probabilidad en la caja y precio de compra directa).
-- Gold: tambien la linterna del pase Linterna Premium.
--
-- Todas tienen su Texture (imagen de mosaico sobre el cuerpo: { Id, Tile = studs por
-- repeticion }) y su Emblem (calcomania a los dos lados). Las imagenes se generan con
-- assets/skins/generate.py y se suben a Roblox (los Id de aqui).
-- Cuanto mas rara, mas espectacular (HeldModels.applySkin + client/SkinFX):
--   Comun      textura y emblema.
--   Rara       + detalles de neon.
--   Epica      + Bands (anillos de neon), Light (brillo), Particles suaves y Decor
--              (piezas de modelado propias: Gems, Crystals, Orbs).
--   Legendaria + Anim (Pulse / Flicker: late o parpadea), aura de particulas y Decor
--              mas grande (Moon, Horns, Bolts).
--   Mitica     + Anim de color (Nebula / Rainbow / Blaze: el neon cambia de color),
--              varias capas de particulas y Decor espectacular (Orbit, Crown, Wings).
-- Particles: { Texture, Color (Color3 o ColorSequence), Rate, Lifetime {min,max}, Size
--   (numero o NumberSequence), Speed {min,max}, Spread, LightEmission, Transparency?, Accel? }
-- Effect: color de los efectos del arma con skin (rayo, nube, onda...).
local PFX = {
	Sparkle = "rbxasset://textures/particles/sparkles_main.dds",
	Fire = "rbxasset://textures/particles/fire_main.dds",
	Smoke = "rbxasset://textures/particles/smoke_main.dds",
	Spark = "rbxasset://textures/particles/fire_sparks_main.dds",
}
local function rainbow(): ColorSequence
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 0.8, 1)))
	end
	return ColorSequence.new(keys)
end
local function fade(a: number, b: number): NumberSequence -- tamano que crece/encoge
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, b) })
end

Config.Skins = {
	------------------------------------------------------------------ Comunes
	Camo = {
		DisplayName = "Camuflaje",
		Rarity = "Common",
		Texture = { Id = "rbxassetid://75522547224438", Tile = 1.6 }, -- assets/skins/textures/Camo.png
		Emblem = "rbxassetid://95467573332202", -- assets/skins/emblems/Camo.png
		Body = { Color = Color3.fromRGB(85, 100, 60), Material = Enum.Material.Fabric },
		Accent = { Color = Color3.fromRGB(110, 85, 55), Material = Enum.Material.Fabric },
		Effect = Color3.fromRGB(140, 185, 90),
	},
	Ice = {
		DisplayName = "Blanco hielo",
		Rarity = "Common",
		Texture = { Id = "rbxassetid://131116460452004", Tile = 1.4 }, -- assets/skins/textures/Ice.png
		Emblem = "rbxassetid://126699204520192", -- assets/skins/emblems/Ice.png
		Body = { Color = Color3.fromRGB(235, 245, 255), Material = Enum.Material.SmoothPlastic, Reflectance = 0.1 },
		Accent = { Color = Color3.fromRGB(150, 200, 235), Material = Enum.Material.Glass },
		Glow = { Color = Color3.fromRGB(170, 230, 255) },
		Effect = Color3.fromRGB(170, 230, 255),
	},
	Rust = {
		DisplayName = "Óxido",
		Rarity = "Common",
		Texture = { Id = "rbxassetid://70865398478951", Tile = 1.4 }, -- assets/skins/textures/Rust.png
		Emblem = "rbxassetid://137396078009785", -- assets/skins/emblems/Rust.png
		Body = { Color = Color3.fromRGB(150, 80, 40), Material = Enum.Material.CorrodedMetal },
		Accent = { Color = Color3.fromRGB(60, 55, 50), Material = Enum.Material.DiamondPlate },
		Effect = Color3.fromRGB(220, 130, 60),
	},
	------------------------------------------------------------------ Raras
	Crimson = {
		DisplayName = "Carmesí",
		Rarity = "Rare",
		Texture = { Id = "rbxassetid://78663138336259", Tile = 0.8 }, -- assets/skins/textures/Crimson.png
		Emblem = "rbxassetid://97810429671457", -- assets/skins/emblems/Crimson.png
		Body = { Color = Color3.fromRGB(150, 15, 30), Material = Enum.Material.SmoothPlastic, Reflectance = 0.15 },
		Accent = { Color = Color3.fromRGB(255, 50, 60), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(255, 60, 60) },
		Effect = Color3.fromRGB(255, 60, 60),
	},
	Neon = {
		DisplayName = "Neón",
		Rarity = "Rare",
		Texture = { Id = "rbxassetid://103127085944227", Tile = 1.2 }, -- assets/skins/textures/Neon.png
		Emblem = "rbxassetid://97435211871890", -- assets/skins/emblems/Neon.png
		Body = { Color = Color3.fromRGB(20, 20, 26), Material = Enum.Material.SmoothPlastic },
		Accent = { Color = Color3.fromRGB(0, 255, 200), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(0, 255, 200) },
		Effect = Color3.fromRGB(0, 255, 200),
	},
	Toxic = {
		DisplayName = "Tóxico",
		Rarity = "Rare",
		Texture = { Id = "rbxassetid://123341247300718", Tile = 1.2 }, -- assets/skins/textures/Toxic.png
		Emblem = "rbxassetid://118806956846615", -- assets/skins/emblems/Toxic.png
		Body = { Color = Color3.fromRGB(35, 60, 30), Material = Enum.Material.SmoothPlastic, Reflectance = 0.1 },
		Accent = { Color = Color3.fromRGB(150, 255, 40), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(150, 255, 40) },
		Effect = Color3.fromRGB(150, 255, 40),
	},
	------------------------------------------------------------------ Epicas
	Gold = {
		DisplayName = "Dorado",
		Rarity = "Epic",
		Texture = { Id = "rbxassetid://85335908420159", Tile = 1.0 }, -- assets/skins/textures/Gold.png
		Emblem = "rbxassetid://87555574751565", -- assets/skins/emblems/Gold.png
		Decor = { Type = "Gems", Color = Color3.fromRGB(220, 20, 40), Material = Enum.Material.Glass },
		Body = { Color = Color3.fromRGB(235, 185, 55), Material = Enum.Material.Foil, Reflectance = 0.3 },
		Accent = { Color = Color3.fromRGB(255, 240, 190), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(255, 225, 130) },
		Bands = { Count = 2, Color = Color3.fromRGB(255, 245, 210), Material = Enum.Material.Neon },
		Light = { Color = Color3.fromRGB(255, 210, 110), Brightness = 0.6, Range = 3 },
		Particles = {
			{ Texture = PFX.Sparkle, Color = Color3.fromRGB(255, 230, 150), Rate = 6, Lifetime = { 0.5, 0.9 }, Size = fade(0.18, 0), Speed = { 0, 0.3 }, Spread = 180, LightEmission = 1 },
		},
		Effect = Color3.fromRGB(255, 205, 80),
	},
	Diamond = {
		DisplayName = "Diamante",
		Rarity = "Epic",
		Texture = { Id = "rbxassetid://73577094395531", Tile = 1.2 }, -- assets/skins/textures/Diamond.png
		Emblem = "rbxassetid://108924761567837", -- assets/skins/emblems/Diamond.png
		Decor = { Type = "Crystals", Color = Color3.fromRGB(190, 240, 255), Material = Enum.Material.Glass, Count = 3 },
		Body = { Color = Color3.fromRGB(190, 240, 255), Material = Enum.Material.SmoothPlastic, Reflectance = 0.25 },
		Accent = { Color = Color3.fromRGB(240, 255, 255), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(160, 240, 255) },
		Bands = { Count = 2, Color = Color3.fromRGB(150, 235, 255), Material = Enum.Material.Neon },
		Light = { Color = Color3.fromRGB(150, 230, 255), Brightness = 0.6, Range = 3 },
		Particles = {
			{ Texture = PFX.Sparkle, Color = Color3.fromRGB(220, 250, 255), Rate = 7, Lifetime = { 0.4, 0.8 }, Size = fade(0.2, 0), Speed = { 0, 0.2 }, Spread = 180, LightEmission = 1 },
		},
		Effect = Color3.fromRGB(150, 235, 255),
	},
	Plasma = {
		DisplayName = "Plasma",
		Rarity = "Epic",
		Texture = { Id = "rbxassetid://71226604988627", Tile = 1.4 }, -- assets/skins/textures/Plasma.png
		Emblem = "rbxassetid://82652703669034", -- assets/skins/emblems/Plasma.png
		Decor = { Type = "Orbs", Color = Color3.fromRGB(255, 70, 235) },
		Body = { Color = Color3.fromRGB(40, 20, 60), Material = Enum.Material.Metal, Reflectance = 0.2 },
		Accent = { Color = Color3.fromRGB(255, 60, 230), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(255, 80, 240) },
		Bands = { Count = 2, Color = Color3.fromRGB(255, 70, 235), Material = Enum.Material.Neon },
		Light = { Color = Color3.fromRGB(255, 80, 240), Brightness = 0.7, Range = 3 },
		Particles = {
			{ Texture = PFX.Spark, Color = Color3.fromRGB(255, 120, 245), Rate = 6, Lifetime = { 0.3, 0.6 }, Size = fade(0.12, 0), Speed = { 0.2, 0.6 }, Spread = 180, LightEmission = 1 },
		},
		Effect = Color3.fromRGB(255, 80, 240),
	},
	------------------------------------------------------------------ Legendarias
	Luna = {
		DisplayName = "Luna",
		Rarity = "Legendary",
		Texture = { Id = "rbxassetid://123748380070293", Tile = 1.3 }, -- assets/skins/textures/Luna.png
		Emblem = "rbxassetid://99034368197211", -- assets/skins/emblems/Luna.png
		Decor = { Type = "Moon", Color = Color3.fromRGB(250, 225, 140) },
		Body = { Color = Color3.fromRGB(45, 30, 110), Material = Enum.Material.SmoothPlastic, Reflectance = 0.15 },
		Accent = { Color = Color3.fromRGB(250, 225, 140), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(210, 170, 255) },
		Bands = { Count = 2, Color = Color3.fromRGB(250, 225, 140), Material = Enum.Material.Neon },
		Light = { Color = Color3.fromRGB(200, 160, 255), Brightness = 0.9, Range = 3.5 },
		Anim = "Pulse",
		Particles = {
			-- estrellas que suben despacio
			{ Texture = PFX.Sparkle, Color = Color3.fromRGB(255, 240, 190), Rate = 14, Lifetime = { 0.8, 1.4 }, Size = fade(0.22, 0), Speed = { 0.1, 0.4 }, Spread = 180, LightEmission = 1, Accel = Vector3.new(0, 0.6, 0) },
			-- bruma violeta
			{ Texture = PFX.Smoke, Color = Color3.fromRGB(160, 110, 255), Rate = 5, Lifetime = { 0.8, 1.2 }, Size = fade(0.3, 0.6), Speed = { 0, 0.15 }, Spread = 180, LightEmission = 0.8, Transparency = 0.75 },
		},
		Effect = Color3.fromRGB(200, 160, 255),
	},
	Inferno = {
		DisplayName = "Infierno",
		Rarity = "Legendary",
		Texture = { Id = "rbxassetid://85359913063881", Tile = 1.3 }, -- assets/skins/textures/Inferno.png
		Emblem = "rbxassetid://108847978795737", -- assets/skins/emblems/Inferno.png
		Decor = { Type = "Horns", Color = Color3.fromRGB(30, 22, 20), Tip = Color3.fromRGB(255, 120, 20) },
		Body = { Color = Color3.fromRGB(60, 30, 25), Material = Enum.Material.CrackedLava },
		Accent = { Color = Color3.fromRGB(255, 110, 20), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(255, 140, 30) },
		Light = { Color = Color3.fromRGB(255, 120, 40), Brightness = 1, Range = 3.5 },
		Anim = "Flicker",
		Particles = {
			-- llamitas
			{ Texture = PFX.Fire, Color = ColorSequence.new(Color3.fromRGB(255, 200, 60), Color3.fromRGB(255, 50, 10)), Rate = 16, Lifetime = { 0.25, 0.45 }, Size = fade(0.3, 0.05), Speed = { 0.4, 0.9 }, Spread = 15, LightEmission = 1, Accel = Vector3.new(0, 2, 0) },
			-- brasas
			{ Texture = PFX.Spark, Color = Color3.fromRGB(255, 150, 40), Rate = 8, Lifetime = { 0.6, 1 }, Size = fade(0.08, 0), Speed = { 0.5, 1.2 }, Spread = 60, LightEmission = 1, Accel = Vector3.new(0, 1.5, 0) },
		},
		Effect = Color3.fromRGB(255, 110, 30),
	},
	Storm = {
		DisplayName = "Tormenta",
		Rarity = "Legendary",
		Texture = { Id = "rbxassetid://108577814318139", Tile = 1.5 }, -- assets/skins/textures/Storm.png
		Emblem = "rbxassetid://78109773798652", -- assets/skins/emblems/Storm.png
		Decor = { Type = "Bolts", Color = Color3.fromRGB(150, 225, 255) },
		Body = { Color = Color3.fromRGB(35, 40, 55), Material = Enum.Material.Slate },
		Accent = { Color = Color3.fromRGB(90, 200, 255), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(140, 220, 255) },
		Light = { Color = Color3.fromRGB(120, 200, 255), Brightness = 1, Range = 3.5 },
		Anim = "Flicker",
		Particles = {
			-- chispas electricas
			{ Texture = PFX.Spark, Color = Color3.fromRGB(170, 230, 255), Rate = 18, Lifetime = { 0.12, 0.25 }, Size = fade(0.16, 0), Speed = { 1, 2.5 }, Spread = 180, LightEmission = 1 },
			-- nube de tormenta
			{ Texture = PFX.Smoke, Color = Color3.fromRGB(80, 110, 160), Rate = 4, Lifetime = { 0.8, 1.2 }, Size = fade(0.35, 0.7), Speed = { 0, 0.1 }, Spread = 180, LightEmission = 0.3, Transparency = 0.7 },
		},
		Effect = Color3.fromRGB(110, 210, 255),
	},
	------------------------------------------------------------------ Miticas
	Galaxy = {
		DisplayName = "Galaxia",
		Rarity = "Mythic",
		Texture = { Id = "rbxassetid://128837643362401", Tile = 1.5 }, -- assets/skins/textures/Galaxy.png
		Emblem = "rbxassetid://72837234912516", -- assets/skins/emblems/Galaxy.png
		Decor = { Type = "Orbit", Color = Color3.fromRGB(180, 120, 255), Planet = Color3.fromRGB(90, 160, 255) },
		Body = { Color = Color3.fromRGB(30, 20, 70), Material = Enum.Material.SmoothPlastic, Reflectance = 0.2 },
		Accent = { Color = Color3.fromRGB(180, 120, 255), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(140, 160, 255) },
		Light = { Color = Color3.fromRGB(170, 120, 255), Brightness = 1.2, Range = 4 },
		Anim = "Nebula",
		Particles = {
			-- estrellas
			{ Texture = PFX.Sparkle, Color = Color3.fromRGB(255, 255, 255), Rate = 22, Lifetime = { 0.8, 1.6 }, Size = fade(0.2, 0), Speed = { 0.1, 0.5 }, Spread = 180, LightEmission = 1 },
			-- nebulosa rosa y azul
			{ Texture = PFX.Smoke, Color = ColorSequence.new(Color3.fromRGB(255, 90, 200), Color3.fromRGB(80, 120, 255)), Rate = 8, Lifetime = { 1, 1.6 }, Size = fade(0.35, 0.9), Speed = { 0, 0.2 }, Spread = 180, LightEmission = 1, Transparency = 0.7 },
			-- polvo de estrellas que cae
			{ Texture = PFX.Spark, Color = Color3.fromRGB(200, 180, 255), Rate = 6, Lifetime = { 0.8, 1.2 }, Size = fade(0.06, 0), Speed = { 0.2, 0.4 }, Spread = 180, LightEmission = 1, Accel = Vector3.new(0, -0.8, 0) },
		},
		Effect = Color3.fromRGB(170, 120, 255),
	},
	Prism = {
		DisplayName = "Prisma",
		Rarity = "Mythic",
		Texture = { Id = "rbxassetid://78828406744838", Tile = 1.6 }, -- assets/skins/textures/Prism.png
		Emblem = "rbxassetid://70870082715167", -- assets/skins/emblems/Prism.png
		Decor = { Type = "Crown", Color = Color3.fromRGB(255, 255, 255) },
		Body = { Color = Color3.fromRGB(240, 245, 255), Material = Enum.Material.SmoothPlastic, Reflectance = 0.2 },
		Accent = { Color = Color3.fromRGB(255, 80, 80), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(255, 255, 255) },
		Light = { Color = Color3.fromRGB(255, 255, 255), Brightness = 1.2, Range = 4 },
		Anim = "Rainbow",
		Particles = {
			-- destellos de todos los colores
			{ Texture = PFX.Sparkle, Color = rainbow(), Rate = 24, Lifetime = { 0.6, 1.2 }, Size = fade(0.22, 0), Speed = { 0.2, 0.6 }, Spread = 180, LightEmission = 1 },
			-- halo de luz
			{ Texture = PFX.Smoke, Color = rainbow(), Rate = 6, Lifetime = { 1, 1.4 }, Size = fade(0.3, 0.8), Speed = { 0, 0.15 }, Spread = 180, LightEmission = 1, Transparency = 0.75 },
		},
		Effect = Color3.fromRGB(255, 255, 255),
	},
	Phoenix = {
		DisplayName = "Fénix",
		Rarity = "Mythic",
		Texture = { Id = "rbxassetid://136177983993298", Tile = 0.9 }, -- assets/skins/textures/Phoenix.png
		Emblem = "rbxassetid://85263562649460", -- assets/skins/emblems/Phoenix.png
		Decor = { Type = "Wings", Base = Color3.fromRGB(190, 30, 15), Mid = Color3.fromRGB(255, 120, 20), Tip = Color3.fromRGB(255, 215, 80) },
		Body = { Color = Color3.fromRGB(200, 60, 20), Material = Enum.Material.Leather },
		Accent = { Color = Color3.fromRGB(255, 200, 60), Material = Enum.Material.Neon },
		Glow = { Color = Color3.fromRGB(255, 220, 120) },
		Light = { Color = Color3.fromRGB(255, 150, 50), Brightness = 1.3, Range = 4 },
		Anim = "Blaze",
		Particles = {
			-- llamas doradas que suben
			{ Texture = PFX.Fire, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 150)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 140, 30)), ColorSequenceKeypoint.new(1, Color3.fromRGB(220, 30, 20)) }), Rate = 26, Lifetime = { 0.35, 0.6 }, Size = fade(0.4, 0.05), Speed = { 0.6, 1.2 }, Spread = 20, LightEmission = 1, Accel = Vector3.new(0, 3, 0) },
			-- chispas
			{ Texture = PFX.Spark, Color = Color3.fromRGB(255, 210, 90), Rate = 12, Lifetime = { 0.6, 1.1 }, Size = fade(0.1, 0), Speed = { 0.8, 1.6 }, Spread = 70, LightEmission = 1, Accel = Vector3.new(0, 2, 0) },
			-- destellos dorados
			{ Texture = PFX.Sparkle, Color = Color3.fromRGB(255, 230, 140), Rate = 10, Lifetime = { 0.5, 0.9 }, Size = fade(0.2, 0), Speed = { 0, 0.3 }, Spread = 180, LightEmission = 1 },
		},
		Effect = Color3.fromRGB(255, 150, 40),
	},
}
-- Orden de la coleccion (de menos a mas rara)
Config.SkinOrder = {
	"Camo", "Ice", "Rust",
	"Crimson", "Neon", "Toxic",
	"Gold", "Diamond", "Plasma",
	"Luna", "Inferno", "Storm",
	"Galaxy", "Prism", "Phoenix",
}

-- Efectos de las armas con skin (WeaponService, FlashlightService, DefenseService):
-- cuanto se mezcla el color de efecto de la skin con el color normal del efecto.
Config.SkinEffects = {
	FlashlightTint = 0.2, -- la luz de la linterna: solo un toque (es con la que se ve)
	UVTint = 0.5, -- el haz UV: a medias, para que siga pareciendo UV
	SmokeTint = 0.45, -- la nube y el chorro del extintor: siguen siendo humo claro
	PuddleTint = 0.6, -- el charco del cartel
	SlashTint = 0.7, -- la estela del machete
	TracerTint = 0.6, -- el trazo y el fogonazo de la pistola
	MistTint = 0.6, -- la niebla del fumigador
}

-- Color de efecto de la skin que lleva `player` en `itemId` (nil = sin skin).
-- La skin equipada esta en el atributo Skin_<objeto> (DataService).
function Config.getSkinEffect(player: Player, itemId: string): Color3?
	local skinId = player:GetAttribute("Skin_" .. itemId)
	local skin = if type(skinId) == "string" then Config.Skins[skinId] else nil
	return skin and skin.Effect
end

-- Cosmeticos (puesto COSMETICOS del lobby, CosmeticsService). Una skin es de un objeto
-- concreto: la clave es "<objeto>:<skin>" (p. ej. "Taser:Gold"). Se equipa una por objeto.
Config.Cosmetics = {
	-- Objetos con skins (el orden de la coleccion) y su nombre
	Items = { "Flashlight", "Taser", "Extinguisher", "WetFloorSign", "UVFlashlight", "Mop", "Machete", "Pistol", "Shotgun", "Fumigator" },
	ItemNames = {
		Flashlight = "Linterna",
		Taser = "Taser",
		Extinguisher = "Extintor",
		WetFloorSign = "Cartel",
		UVFlashlight = "Linterna UV",
		Mop = "Trapeador",
		Machete = "Machete",
		Pistol = "Pistola",
		Shotgun = "Escopeta",
		Fumigator = "Fumigador",
	},
	-- Al tener el pase de un arma se regala una skin de esa arma de esta rareza o mejor
	-- (una vez por pase; tambien a quien ya lo tenia). Pesos relativos de RarityOdds.
	PassSkins = { Pistol = "Pistol", Shotgun = "Shotgun", Fumigator = "Fumigator" }, -- [pase] = objeto
	PassSkinMinRarity = "Epic",
	-- Caja: 250 diamantes por giro (o el producto CosmeticSpin con Robux). Primero se
	-- sortea la rareza (RarityOdds, %) y luego un objeto y una skin de esa rareza al azar.
	SpinCost = 250,
	RarityOdds = { Common = 52, Rare = 30, Epic = 13, Legendary = 4, Mythic = 1 },
	DuplicateRefund = 100, -- si sale una que ya tienes, devuelve estos diamantes
	-- Compra directa (sin azar), por rareza
	DirectPrice = { Common = 300, Rare = 600, Epic = 1200, Legendary = 2500, Mythic = 6000 },
}

-- Pase que hace falta para tener skins de `itemId` (nil = ninguno). Sin el pase, sus skins
-- no salen en la caja ni se pueden comprar (CosmeticsService, client/CosmeticsPanel).
function Config.getSkinItemPass(itemId: string): string?
	for passName, passItem in Config.Cosmetics.PassSkins do
		if passItem == itemId then
			return passName
		end
	end
	return nil
end

-- Probabilidad (%) de que la caja de una skin concreta (de cualquier objeto) y de cada
-- rareza. Se muestran en el puesto COSMETICOS.
function Config.getSkinOdds(): ({ [string]: number }, { [string]: number })
	local C = Config.Cosmetics
	local total = 0
	for _, w in C.RarityOdds do
		total += w
	end
	local perRarity = {}
	for _, skinId in Config.SkinOrder do
		local rarity = Config.Skins[skinId].Rarity
		perRarity[rarity] = (perRarity[rarity] or 0) + 1
	end
	local bySkin, byRarity = {}, {}
	for rarity, w in C.RarityOdds do
		byRarity[rarity] = w / total * 100
	end
	for _, skinId in Config.SkinOrder do
		local rarity = Config.Skins[skinId].Rarity
		bySkin[skinId] = (byRarity[rarity] or 0) / perRarity[rarity]
	end
	return bySkin, byRarity
end

----------------------------------------------------------------------
-- Ruletas fisicas de la plaza (RouletteService / RouletteBuilder, client/LobbyRoulettes)
----------------------------------------------------------------------
-- Ruedas de feria de verdad en la plaza del lobby: vas, pulsas [E] en la consola,
-- se gastan los diamantes y la rueda gira (la ven todos). Usan la misma logica de
-- sorteo y cobro que los paneles (ClassService.Spin y CosmeticsService.Spin).
--   Position: centro de la base, a ras de suelo. Facing: hacia donde mira la rueda.
--   ReplacesStand: puesto (atributo Stand) que la rueda sustituye; si sigue en el place,
--                  se quita al arrancar.
--   InfoStand / InfoText: el cartel de probabilidades de al lado abre ese panel con [F].
Config.LobbyRoulettes = {
	Wheels = {
		Classes = {
			Title = "RULETA DE CLASES",
			Subtitle = "La clase que sale reemplaza la de tu slot equipado",
			Position = Vector3.new(-30, 0, -57),
			Facing = Vector3.new(0, 0, 1),
			Side = -1, -- cartel de probabilidades a la izquierda (mirando la rueda)
			ReplacesStand = "Classes",
			InfoStand = "Classes",
			InfoText = "Clases y slots",
			Accent = Color3.fromRGB(170, 90, 255),
		},
		Skins = {
			Title = "RULETA DE SKINS",
			Subtitle = "Skins para tu linterna y tus armas · repetida = +100 💎",
			Position = Vector3.new(55, 0, -62),
			Facing = Vector3.new(0, 0, 1),
			Side = 1,
			ReplacesStand = "SkinBox",
			InfoStand = "SkinBox",
			InfoText = "Probabilidades y Robux",
			Accent = Color3.fromRGB(60, 210, 230),
			Repeat = 1, -- cada skin sale una vez en la rueda (15 sectores)
		},
	},
	Radius = 6.2, -- radio de la rueda (studs)
	HubHeight = 8.6, -- altura del eje
	ConsoleDistance = 7, -- la consola esta a esta distancia delante de la rueda
	MaxUseDistance = 14, -- distancia maxima de la consola para girar (el servidor lo comprueba)
	SpinSeconds = 6.5, -- duracion del giro
	Turns = 4, -- vueltas completas antes de frenar
	ResultSeconds = 4, -- el cartel del resultado sobre la rueda
}

----------------------------------------------------------------------
-- Mejoras permanentes (puesto MEJORAS del lobby; PermanentUpgradeService)
----------------------------------------------------------------------
-- Se compran con diamantes (o con puntos de mejora, que se gastan primero) y valen en
-- todas las partidas. Efecto pequeno y pocos niveles: los diamantes se venden con Robux.
--   Stat: multiplica esa estadistica (Config.Stats) por 1 + PerLevel * nivel
--         (se suma a la clase: Guardia con Vida 5 = 100 x 1.30 x 1.15).
--   StartCash: billetes extra al empezar cada partida (PerLevel por nivel).
--   Kit: objetos gratis al empezar cada partida; el nivel N da los N primeros.
-- Costs[n] = diamantes del nivel n (el numero de niveles es #Costs).
Config.PermanentUpgrades = {
	Health = {
		DisplayName = "Vida reforzada",
		Description = "+3% de vida máxima por nivel.",
		Stat = "Health",
		PerLevel = 0.03,
		Costs = { 90, 180, 300, 480, 720 },
	},
	Battery = {
		DisplayName = "Pila de repuesto",
		Description = "+5% de batería de linterna por nivel.",
		Stat = "Battery",
		PerLevel = 0.05,
		Costs = { 60, 120, 210, 330, 480 },
	},
	Stamina = {
		DisplayName = "Buen aliento",
		Description = "+4% de estamina por nivel.",
		Stat = "Stamina",
		PerLevel = 0.04,
		Costs = { 60, 120, 210, 330, 480 },
	},
	WalkSpeed = {
		DisplayName = "Paso ligero",
		Description = "+2% de velocidad al caminar por nivel.",
		Stat = "WalkSpeed",
		PerLevel = 0.02,
		Costs = { 400, 900, 1600 },
	},
	StartCash = {
		DisplayName = "Adelanto de sueldo",
		Description = "+50 billetes al empezar cada partida por nivel.",
		StartCash = 50,
		Costs = { 90, 180, 300, 480 },
	},
	StarterKit = {
		DisplayName = "Kit de inicio",
		Description = "Objetos gratis al empezar cada partida: batería, luego botiquín, luego bengala.",
		Kit = { "Battery", "Medkit", "Flare" },
		Costs = { 120, 240, 420 },
	},
} :: { [string]: any }

Config.PermanentUpgradeOrder = { "Health", "Stamina", "Battery", "WalkSpeed", "StartCash", "StarterKit" }

-- Diamantes del siguiente nivel (nil = nivel maximo o mejora invalida).
function Config.getPermanentCost(upgradeId: string, currentLevel: number): number?
	local upgrade = Config.PermanentUpgrades[upgradeId]
	return upgrade and upgrade.Costs[currentLevel + 1]
end

-- Diamantes gastados en total para llegar a `level` (lo que devuelve el reinicio).
function Config.getPermanentSpent(upgradeId: string, level: number): number
	local upgrade = Config.PermanentUpgrades[upgradeId]
	local total = 0
	if upgrade then
		for n = 1, math.min(level, #upgrade.Costs) do
			total += upgrade.Costs[n]
		end
	end
	return total
end

-- Texto del efecto con `level` niveles (para el panel): "+9% de vida", "+100 billetes"...
function Config.getPermanentEffectText(upgradeId: string, level: number): string
	local upgrade = Config.PermanentUpgrades[upgradeId]
	if not upgrade or level <= 0 then
		return "Sin mejora"
	end
	if upgrade.Stat then
		local stat = Config.Stats[upgrade.Stat]
		return string.format("+%d%% de %s", math.floor(upgrade.PerLevel * level * 100 + 0.5), string.lower(stat.DisplayName))
	elseif upgrade.StartCash then
		return string.format("+%d billetes al empezar", upgrade.StartCash * level)
	elseif upgrade.Kit then
		local names = {}
		for n = 1, math.min(level, #upgrade.Kit) do
			local item = Config.ShopItems[upgrade.Kit[n]]
			table.insert(names, if item then item.DisplayName else upgrade.Kit[n])
		end
		return table.concat(names, " + ")
	end
	return ""
end

----------------------------------------------------------------------
-- Taquilla del conserje (puesto TAQUILLA del lobby; LockerService)
----------------------------------------------------------------------
-- Consumibles que se compran con diamantes y se guardan en tu taquilla
-- (data.Locker[objeto] = cantidad). Al empezar cada partida en el mall se entrega
-- 1 de cada objeto guardado (si cabe en la mochila); el resto espera. Sin azar.
Config.Locker = {
	PerRun = 1, -- de cada objeto, al empezar cada partida
	Items = {
		Battery = { Price = 15, Max = 10 },
		Firecracker = { Price = 15, Max = 10 },
		Flare = { Price = 20, Max = 10 },
		Medkit = { Price = 25, Max = 10 },
	} :: { [string]: { Price: number, Max: number } },
	Order = { "Battery", "Firecracker", "Flare", "Medkit" },
}

-- Orden de los exclusivos del Mercader en la mochila (despues de los de ShopOrder)
Config.MerchantOrder = {
	"BigMedkit",
	"MagnesiumFlare",
	"LithiumBattery",
	"BigFirecracker",
	"SmokeBomb",
	"MysterySoda",
}

Config.ShopOrder = {
	"Battery",
	"Medkit",
	"Flare",
	"Firecracker",
	"FlashlightPro",
	"Taser",
	"Extinguisher",
	"WetFloorSign",
	"UVFlashlight",
	"Mop",
	"Machete",
}

-- Precio de un objeto de la tienda. buys = veces que ya lo compraste en esta partida
-- (solo cuenta para los que tienen RebuyGrowth, como el taser). Redondeado a 50.
function Config.getShopPrice(itemId: string, buys: number?): number
	local item = Config.ShopItems[itemId]
	if not item then
		return 0
	end
	local growth = item.RebuyGrowth
	if not growth or not buys or buys <= 0 then
		return item.Price
	end
	return math.floor(item.Price * (1 + growth) ^ buys / 50 + 0.5) * 50
end

-- Armas (WeaponService). Uses = usos (nil = infinitos). Cooldown en segundos.
-- Casi todas son defensas temporales: aturden o apartan. Las de la Fase 16 (Machete y
-- Pistola) hieren y matan (Config.Combat); el muerto reaparece al minuto.
Config.Weapons = {
	Taser = {
		Uses = 10,
		Cooldown = 8,
		Range = 14, -- alcance del disparo (el enemigo mas cercano delante de ti)
		HalfAngle = 25, -- grados del cono de apuntado
		StunSeconds = 10,
		Tier3StunSeconds = 1, -- contra enemigos de nivel 3 apenas sirve
	},
	Extinguisher = {
		Uses = 6,
		Cooldown = 6,
		Range = 10, -- a que distancia delante de ti se forma la nube
		Radius = 9,
		Duration = 5, -- los enemigos no ven a quien este dentro ni ven desde dentro
	},
	WetFloorSign = {
		Uses = 3,
		Cooldown = 4,
		Radius = 9,
		SpeedMultiplier = 0.3, -- los enemigos dentro van al 30% de su velocidad
		Duration = 45,
	},
	UVFlashlight = {
		Cooldown = 0.5, -- [R] enciende / apaga la luz UV
		Range = 60, -- revela a esta distancia (la linterna normal llega a Config.Flashlight.Range)
		RevealSeconds = 3, -- cuanto dura marcado el enemigo revelado
		DrainMultiplier = 1.8, -- la bateria baja mas rapido con la UV encendida
	},
	Mop = {
		Cooldown = 10,
		Range = 7,
		StunSeconds = 1.5, -- menos que el Porrazo del Guardia
		Distance = 7, -- studs que retroceden
	},
	-- Con dano (Config.Combat.HitsToKill)
	Machete = {
		Uses = 40, -- golpes antes de romperse (se vuelve a comprar)
		Cooldown = 1,
		Range = 7,
		HalfAngle = 50, -- grados: el enemigo tiene que estar delante
		HitStunSeconds = 0.4, -- el golpe lo frena un instante
	},
	Pistol = {
		Uses = 12, -- balas por noche (el pase las recarga al empezar cada noche)
		Cooldown = 0.45,
		Range = 100,
		-- Radio alrededor del eje del enemigo que cuenta como impacto. Sin ayuda al apuntar:
		-- ~el ancho del cuerpo y no crece con la distancia (la bala va solo a la mirilla)
		HitRadius = 1.2,
		HitRadiusPerStud = 0,
		MaxAimAngle = 70, -- grados entre la mirilla y hacia donde mira el personaje (anti-trampas)
		HitStunSeconds = 0.25,
	},
	-- Pase Escopeta: perdigones en cono. Da a TODOS los enemigos cuyo cuerpo quede dentro
	-- del circulo de la mirilla (SpreadAngle) hasta Range studs, sin paredes de por medio.
	Shotgun = {
		Uses = 6, -- cartuchos por noche (el pase los recarga al empezar cada noche)
		Cooldown = 1.1, -- recarga lenta (bombeo)
		Range = 25, -- corto alcance (la pistola llega a 100)
		SpreadAngle = 4.5, -- grados del centro al borde de la mirilla circular (client/Crosshair)
		BodyRadius = 1.2, -- el cuerpo cuenta si cualquier parte suya entra en el circulo
		Pellets = 9, -- trazos de perdigones que se ven
		MaxAimAngle = 70, -- como la pistola (anti-trampas)
		HitStunSeconds = 0.5,
	},
}

-- Armas con dano (Fase 16): vida de los enemigos y lo que pasa al matarlos.
Config.Combat = {
	-- Golpes / tiros para matar a un enemigo segun su nivel (1, 2, 3)
	HitsToKill = {
		Machete = { 3, 5, 9 },
		Pistol = { 2, 3, 6 },
		-- Triple de dano que la pistola (a cada enemigo dentro del circulo de la mirilla)
		Shotgun = { 1, 1, 2 },
	},
	RespawnSeconds = 60, -- el muerto vuelve a aparecer lejos de los jugadores
	-- Billetes al FONDO COMUN del equipo por cada muerte (se reparte al ganar la noche, como
	-- las tareas). Pocos a proposito: matar sirve para sobrevivir, no para farmear.
	KillReward = 10,
	HealthBarSeconds = 4, -- la barra de vida se ve unos segundos tras cada golpe
	-- No se pueden herir: jefes, la Estatua (solo la paran las bengalas) y los sin cuerpo
	Unkillable = {
		Statue = true,
		Manager = true,
		Luni = true,
		Collector = true,
		Intercom = true,
		Reflection = true,
	},
}

Config.FlashlightPro = {
	ExtraAngle = 15, -- grados extra del haz visible
	ExtraDetectAngle = 8, -- grados extra del cono que afecta a enemigos
	DrainMultiplier = 0.75,
}

Config.ShopRange = 14 -- distancia maxima al mostrador para comprar

----------------------------------------------------------------------
-- Defensa contra las entidades (DefenseService)
----------------------------------------------------------------------
-- Defenderse cuesta recursos y es temporal: el juego sigue siendo de terror.
Config.Defense = {
	-- [G] Destello de linterna: gasta bateria de golpe y aturde a los enemigos del cono.
	-- El Apagon huye al instante; el Maniqui queda congelado aunque nadie lo mire.
	Flash = {
		BatteryCost = 25, -- segundos de bateria (x FlashCostMultiplier del Electricista)
		Cooldown = 10, -- (x FlashCooldownMultiplier)
		StunSeconds = 4,
		RangeMultiplier = 1.15, -- alcance respecto a Config.Flashlight.Range
		ExtraHalfAngle = 10, -- grados extra sobre el cono normal de la linterna
	},
	-- [Q] Porrazo del Guardia (Perk Shove): empuja y aturde a los enemigos de enfrente.
	Shove = {
		Range = 9,
		Distance = 12, -- studs que retroceden
		StunSeconds = 2.5,
		Cooldown = 25,
	},
	-- Bengala: zona iluminada. El Apagon no entra y no siente a quien este dentro;
	-- el Maniqui se ve dentro aunque la zona este a oscuras.
	Flare = {
		Duration = 20,
		Radius = 18,
		ThrowRange = 18,
	},
	-- Petardo: tras la mecha, atrae a los enemigos cercanos que no esten encima de alguien.
	Firecracker = {
		Fuse = 1.5,
		Duration = 7,
		Radius = 70,
		ThrowRange = 30,
		IgnoreIfTargetWithin = 12, -- si el enemigo ya esta a esta distancia de su presa, no se distrae
	},
	-- Escondites (tag HidingSpot): rompen la persecucion si el enemigo no te vio entrar.
	Hiding = {
		MaxSeconds = 30, -- luego sales solo (te falta el aire)
		Cooldown = 4,
		PromptDistance = 6,
		SeenEnteringWindow = 0.5, -- si un enemigo que te perseguia te vio en este margen, sabe donde estas
		-- Recuperar el aliento (2026-11-30): escondido, la resistencia de correr se recarga
		-- StaminaRegenMultiplier veces mas rapido (client/Movement) y recuperas vida a
		-- HealPerSecond, como mucho HealMaxFractionPerNight de tu vida maxima por noche.
		StaminaRegenMultiplier = 3,
		HealPerSecond = 2,
		HealMaxFractionPerNight = 0.15,
	},
}

----------------------------------------------------------------------
-- Maquinas expendedoras
----------------------------------------------------------------------
-- Effects: { Stat = multiplicador } o banderas especiales; Duration en segundos.
-- (2026-11-25: las positivas duran el doble que antes: 30/45/20/20 -> 60/90/40/40)
Config.SodaEffects = {
	-- Positivos
	Speed = {
		DisplayName = "Turbo",
		Description = "+25% de velocidad.",
		Positive = true,
		Duration = 60,
		Modifiers = { WalkSpeed = 1.25 },
	},
	Vision = {
		DisplayName = "Ojos de gato",
		Description = "Ves en la oscuridad.",
		Positive = true,
		Duration = 90,
		Flags = { NightVision = true },
	},
	Regen = {
		DisplayName = "Regeneracion",
		Description = "+4 de vida por segundo.",
		Positive = true,
		Duration = 40,
		Flags = { RegenPerSecond = 4 },
	},
	InfiniteStamina = {
		DisplayName = "Estamina infinita",
		Description = "Corres sin cansarte.",
		Positive = true,
		Duration = 40,
		Flags = { InfiniteStamina = true },
	},
	-- Negativos
	Slow = { DisplayName = "Pesadez", Positive = false, Duration = 20, Modifiers = { WalkSpeed = 0.75 } },
	Blurry = { DisplayName = "Vision borrosa", Positive = false, Duration = 20, Flags = { BlurryVision = true } },
	Tired = { DisplayName = "Cansancio", Positive = false, Duration = 25, Modifiers = { Stamina = 0.6 } },
}

-- Soda a eleccion (Robux, producto Config.DevProducts.PremiumSoda) en las maquinas "Premium":
-- el jugador ELIGE el efecto antes de pagar, asi que no es un objeto aleatorio de pago.
Config.ChoiceSoda = {
	DisplayName = "Soda a elección",
	Effects = { "Speed", "Vision", "Regen", "InfiniteStamina" },
	DurationMultiplier = 2, -- la de Robux dura el doble que la normal (era x1.5)
}

-- Las probabilidades se muestran en la maquina (politica de Roblox para objetos aleatorios).
-- Positivas: una a la vez (otra positiva reemplaza a la anterior).
-- Negativas: se acumulan, cada una con su tiempo; repetir la misma SUMA su duracion.
Config.VendingMachines = {
	Cheap = {
		DisplayName = "Soda misteriosa",
		Price = 50,
		Weights = { Speed = 15, Vision = 15, Regen = 10, InfiniteStamina = 10, Slow = 20, Blurry = 15, Tired = 15 },
	},
	Premium = {
		DisplayName = "Soda premium",
		Price = 250,
		Weights = { Speed = 30, Vision = 25, Regen = 25, InfiniteStamina = 20 },
	},
}

----------------------------------------------------------------------
-- Misiones
----------------------------------------------------------------------
-- Reward va al fondo del equipo. Duration = segundos manteniendo E (por paso en las de varios pasos).
-- Count = pasos en las misiones de varios puntos. Las que caducan (TimeLimit) fallan y potencian enemigos.
Config.Missions = {
	FixLights = { DisplayName = "Reparar luces", Weight = 25, TimeLimit = 120, Reward = 40, Duration = 4 },
	CleanSpill = { DisplayName = "Limpiar derrame", Weight = 25, TimeLimit = 110, Reward = 30, Duration = 3 },
	TakeOutTrash = { DisplayName = "Sacar la basura", Weight = 18, TimeLimit = 150, Reward = 40, Duration = 2 },
	RestartGenerator = {
		DisplayName = "Reiniciar generador",
		Weight = 8,
		TimeLimit = 150,
		Reward = 70,
		Duration = 6,
	},
	LockDoors = { DisplayName = "Bajar persianas", Weight = 12, TimeLimit = 150, Reward = 55, Duration = 2, Count = 3 },
	RestockStore = { DisplayName = "Reponer tienda", Weight = 14, TimeLimit = 160, Reward = 50, Duration = 2 },
	CheckCameras = { DisplayName = "Revisar cámaras", Weight = 8, TimeLimit = 120, Reward = 45, Duration = 4 },
	UnclogToilet = { DisplayName = "Desatascar baño", Weight = 10, TimeLimit = 120, Reward = 40, Duration = 5 },
	SilenceAlarm = { DisplayName = "Apagar alarma", Weight = 10, TimeLimit = 75, Reward = 45, Duration = 3 },
	LostItem = { DisplayName = "Objeto perdido", Weight = 10, TimeLimit = 160, Reward = 45, Duration = 1 },
	WaterPlants = { DisplayName = "Regar plantas", Weight = 10, TimeLimit = 150, Reward = 40, Duration = 2, Count = 3 },
	-- Nuevas (2026-11-25)
	RefillVending = { DisplayName = "Rellenar máquina", Weight = 10, TimeLimit = 160, Reward = 50, Duration = 2 },
	ResetRegisters = { DisplayName = "Reiniciar cajas", Weight = 10, TimeLimit = 150, Reward = 50, Duration = 2, Count = 3 },
	TurnOffDisplays = { DisplayName = "Apagar escaparates", Weight = 10, TimeLimit = 150, Reward = 45, Duration = 1.5, Count = 3 },
	ClearTrays = { DisplayName = "Recoger bandejas", Weight = 10, TimeLimit = 140, Reward = 45, Duration = 1, Count = 3 },
	CollectCarts = { DisplayName = "Juntar carritos", Weight = 10, TimeLimit = 160, Reward = 55, Duration = 1.5, Count = 3 },
	-- Progresivas: varios lugares en orden (con mas tiempo y mas pago)
	SecurityRound = { DisplayName = "Ronda de seguridad", Weight = 8, TimeLimit = 240, Reward = 90, Duration = 2, Count = 3 },
	Delivery = { DisplayName = "Entrega de paquete", Weight = 8, TimeLimit = 240, Reward = 90, Duration = 2 },
	-- Tanda 2 (2026-11-25)
	CloseFaucets = { DisplayName = "Cerrar grifos", Weight = 10, TimeLimit = 130, Reward = 45, Duration = 1.5, Count = 3 },
	ResetArcade = { DisplayName = "Reiniciar recreativas", Weight = 10, TimeLimit = 130, Reward = 50, Duration = 2, Count = 3 },
	TurnOffProjector = { DisplayName = "Apagar proyector", Weight = 9, TimeLimit = 140, Reward = 45, Duration = 4 },
	CheckExtinguishers = { DisplayName = "Revisar extintores", Weight = 10, TimeLimit = 170, Reward = 55, Duration = 2, Count = 3 },
	PayPhone = { DisplayName = "Teléfono sonando", Weight = 8, TimeLimit = 60, Reward = 70, Duration = 0.5 },
	EmptyBins = { DisplayName = "Vaciar papeleras", Weight = 10, TimeLimit = 170, Reward = 55, Duration = 1.5, Count = 3 },
	Inventory = { DisplayName = "Inventario", Weight = 7, TimeLimit = 240, Reward = 90, Duration = 3, Count = 3 },
	PurgeBoiler = { DisplayName = "Purgar la caldera", Weight = 7, TimeLimit = 220, Reward = 85, Duration = 2, Count = 3 },
	-- Alas nuevas (2026-11-25): obra del Ala Sur, grandes almacenes y pasillo de servicio
	UnplugTools = { DisplayName = "Desenchufar herramientas", Weight = 10, TimeLimit = 150, Reward = 55, Duration = 2, Count = 3 },
	CoverMannequins = { DisplayName = "Tapar maniquíes", Weight = 9, TimeLimit = 160, Reward = 55, Duration = 2.5, Count = 3 },
	RestoreEmergencyLights = { DisplayName = "Luces de emergencia", Weight = 9, TimeLimit = 170, Reward = 55, Duration = 3, Count = 3 },
}

-- Detalles de algunas misiones
Config.MissionDetails = {
	SilenceAlarm = { LureRadius = 75 }, -- la alarma atrae a los enemigos mientras suena
	CheckCameras = { RevealSeconds = 6 }, -- al completarla, el equipo ve a todos los enemigos
	UnclogToilet = { PuddleSize = 6 }, -- el agua del baño es un derrame (la huele el Rastro)
	CloseFaucets = { PuddleSize = 6 }, -- si caduca, queda un charco en el baño (lo huele el Rastro)
	ResetArcade = { LureRadius = 55 }, -- cada recreativa encendida atrae a los enemigos cercanos
	PayPhone = { MarkerDistance = 25, RingDistance = 150 }, -- marcador solo de cerca; el timbre se oye lejos
	PurgeBoiler = { FinalHold = 4 }, -- segundos manteniendo E en el panel de la caldera
	UnplugTools = { LureRadius = 60 }, -- cada herramienta encendida en la obra atrae a los enemigos
	RestoreEmergencyLights = { Range = 20, Brightness = 0.9 }, -- luz que deja cada una (hasta la noche siguiente)
}

-- Brillo de todas las luces del mall (multiplica el Brightness de cada luz al construir
-- el mapa). 1 = como estaba diseñado; 0.4 = penumbra de mall cerrado (mas miedo).
Config.MallLightScale = 0.4

-- Zonas sin luz de ambiente (bodega, servicio, almacen y oficinas): siempre a oscuras,
-- solo luces de emergencia. Ahi se juega con la linterna. LightService las marca como
-- oscuras al empezar (no tienen misiones de "Reparar luces").
Config.DarkZones = {
	"Bodega",
	"Servicio",
	"Almacén alto",
	"Oficinas",
	"Escalera de servicio",
	"Administración",
	"Sala de descanso",
	"Baños P2",
	"Archivo",
	"Sala de máquinas",
	-- Mitades oeste del servicio y de las oficinas (las corta el pasaje al Ala Norte)
	"Servicio Oeste",
	"Oficinas Oeste",
	-- Pasillo de servicio detras de las tiendas del Ala Norte
	"Pasillo de servicio Oeste",
	"Pasillo de servicio Este",
	"Pasillo de servicio Norte",
	"Pasillo de servicio Oeste P2",
	"Pasillo de servicio Este P2",
	"Pasillo de servicio Norte P2",
	-- Tiendas cerradas del Ala Norte
	"Novias Azahar",
	"Disfraces Carnaval",
	-- Ala Sur entera: en obras y a oscuras
	"Acceso Ala Sur",
	"Acceso Ala Sur P2",
	"Ala Sur",
	"Ala Sur P2",
	"Local en obras 1",
	"Local en obras 2",
	"Local en obras 3",
	"Local en obras 4",
	"Local en obras 5",
	"Local en obras 6",
	"Local en obras 7",
	"Local en obras 8",
	"Almacenes Estrella",
	"Almacenes Estrella P2",
}

-- Tamano del mapa: el mall tiene 2 plantas (~1.8x de superficie). Multiplica (redondeando
-- hacia abajo) las misiones simultaneas y la cantidad de enemigos para que la densidad
-- sea parecida a la del mapa de una planta. 1 = sin escalar.
Config.MapScale = 1.5

-- Tareas a la vez en la lista: siempre las mismas (3, o 4 con GroupFrom jugadores o mas),
-- nunca mas de las que faltan para la cuota. Si una se completa o falla, sale otra a los
-- RefillInterval segundos.
Config.MissionSpawn = {
	FirstDelay = 8, -- segundos tras empezar la noche
	Visible = 3,
	VisibleGroup = 4,
	GroupFrom = 3,
	RefillInterval = 4, -- segundos entre una tarea nueva y la siguiente al rellenar la lista
	RewardPerNight = 0.10, -- +10% de recompensa por noche
	-- Donde sale cada tarea nueva (2026-11-30): prefiere puntos cerca de algun jugador vivo,
	-- sin prohibir los lejanos (recorta los peores casos: la otra punta y otra planta).
	-- Distancia = horizontal + FloorPenalty si esta en otra planta. Un punto a NearDistance
	-- o menos de alguien pesa 1; uno mas lejos pesa FarWeight. (Medido en el mapa: de una
	-- tarea a otra hay ~290 studs de media por ruta real, como mucho ~510.)
	NearDistance = 250,
	FloorPenalty = 60,
	FarWeight = 0.25,
}

function Config.getVisibleMissions(players: number?): number
	local s = Config.MissionSpawn
	return if (players or 1) >= s.GroupFrom then s.VisibleGroup else s.Visible
end

-- Cuanto se potencian los enemigos por cada mision fallada
Config.Threat = {
	SpeedPerFailedMission = 0.04, -- +4% velocidad a todos por mision fallada (con tope: Config.EnemySpeed)
	BlackoutPerFailedLights = 0.15, -- +15% velocidad/resistencia del Apagon por luces sin reparar
}

-- Maldicion del maletin perdido (server/CurseService, client/CurseFX): el maldito recibe
-- DamageMultiplier veces el dano. Dura hasta que caes (al revivir ya no estas maldito) o
-- hasta que acaba la noche.
Config.Curse = {
	DamageMultiplier = 2,
}

-- Lo que pasa ADEMAS al fallar algunas tareas (se dice en el aviso de "Tarea fallida").
Config.MissionFailEffects = {
	FixLights = "La zona se queda a oscuras y el Apagón se hace más fuerte.",
	RestartGenerator = "Esas zonas se quedan sin luz.",
	CleanSpill = "El charco se queda: el Rastro lo huele.",
	UnclogToilet = "Queda un charco que huele el Rastro.",
	CloseFaucets = "Queda un charco que huele el Rastro.",
}

-- La Garra (server/ClawService, client/ClawFX): entidad sin cuerpo que castiga dejar
-- caducar tareas. Al fallar el equipo FailsToTrigger tareas en la noche, se pega al
-- jugador vivo con MENOS tareas completadas esa noche (empate: al azar). Garras en su
-- pantalla y cuenta atras: si no completa EL MISMO Required tareas en Seconds, muere
-- (revivible como cualquier caida). Se va si las completa, si se llega a la cuota, si
-- cae por otra cosa o al acabar la noche. Cuando se va, la cuenta de falladas empieza
-- de cero (otras 3 y vuelve). Las falladas mientras esta pegada no cuentan.
Config.Claw = {
	DisplayName = "La Garra",
	UnlockNight = 3,
	FailsToTrigger = 3,
	Required = 2,
	Seconds = 60,
	-- Imagenes de la pantalla (dibujadas para el juego, assets/icons/claw_*.png)
	HandImage = "rbxassetid://77120250449575", -- mano con garras (sale del borde inferior)
	VignetteImage = "rbxassetid://75036844529475", -- oscuridad de los bordes
}

----------------------------------------------------------------------
-- Enemigos
----------------------------------------------------------------------
-- Cuantos y cuales aparecen lo decide el director por presupuesto (Config.SpawnDirector).
-- UnlockNight: primera noche en que puede salir. Tier: nivel de peligro (1-3, ver su coste).
-- MaxPerFloor: tope de ese tipo en cada planta.
-- (Sin aviso al aparecer: lo que es cada una y como contrarrestarla esta en el bestiario
-- del lobby, Config.Bestiary, que se desbloquea al toparse con ella.)
-- Animacion de movimiento de cada enemigo (server/EnemyAnimator). Las extremidades se
-- reconocen por el nombre de la pieza; solo se mueven al andar (quietos, quietos).
--   Biped: piernas y brazos alternados · Stiff: igual pero rigido y a tirones
--   ArmsOnly: solo los brazos · Quadruped: cuatro patas en diagonal
--   Crawler: patas de araña por turnos · Wheels: ruedas que giran
--   Float: fantasmas que flotan (siempre se mecen; brazos colgando; se inclinan al ir)
--   Golem: solo las piernas, pasos pesados (la Estatua: los brazos sostienen el hacha)
-- Sin animacion: Globo, Polillas, Megafonia, Mimico, Camaras.
-- (Las plantillas de ServerStorage.EnemyTemplates del mall estan separadas en piezas
-- con nombre: Torso, LeftArm, RightArm, LeftLeg, RightLeg, FrontLeftLeg...)
Config.EnemyAnimation = {
	Mannequin = "Stiff",
	Converted = "Stiff", -- (los maniquies del Coleccionista)
	Blackout = "Float",
	Hunter = "Biped",
	Manager = "Biped",
	Reflection = "Biped",
	Watcher = "Biped",
	Luni = "Biped",
	Cashier = "Biped",
	Collector = "ArmsOnly",
	Tracker = "Quadruped",
	Duct = "Crawler",
	Cart = "Wheels",
	Statue = "Golem", -- solo las piernas: los brazos sostienen el hacha
} :: { [string]: string }

Config.Enemies = {
	Mannequin = {
		DisplayName = "Maniqui",
		UnlockNight = 1,
		Tier = 1,
		MaxPerFloor = 3,
		Speed = 20,
		Damage = 35,
		AttackRange = 3.5,
		AttackCooldown = 1.5,
		ViewHalfAngle = 50, -- grados: cono de vision del jugador que lo congela
		ViewRange = 150,
	},
	Blackout = {
		DisplayName = "Apagon",
		UnlockNight = 2,
		Tier = 1,
		MaxPerFloor = 2,
		Speed = 11,
		Damage = 25,
		AttackRange = 4,
		AttackCooldown = 1.5,
		FloatLift = 1.5, -- flota a esta altura sobre el suelo (solo de aspecto: EnemyAnimator)
		DarkenDelay = 2.5, -- parpadeo antes de apagar la zona
		ExposureToFlee = 2.5, -- segundos de linterna para hacerlo huir
		FleeCooldown = 12,
		ZoneLinger = 15, -- segundos sin victimas antes de cambiar de zona
	},
	-- Carrito: si te ve en linea recta tiembla y embiste. Apartate; si choca con una pared queda aturdido.
	Cart = {
		DisplayName = "Carrito",
		UnlockNight = 3,
		Tier = 1,
		MaxPerFloor = 2,
		Speed = 9, -- buscando / patrullando (x0.6)
		ChargeRange = 40, -- distancia maxima para lanzarse
		WindupSeconds = 0.9, -- tiembla antes de embestir (aviso para apartarse)
		ChargeSpeed = 42,
		ChargeDistance = 55, -- recorrido maximo de una embestida
		HitRadius = 3.2,
		Damage = 30,
		WallStunSeconds = 4,
		RecoverSeconds = 2, -- pausa tras una embestida sin chocar
	},
	-- Globo: flota quieto. Si lo miras fijamente se hincha, revienta y atrae a los enemigos.
	-- Reventarlo de lejos (taser, destello, porrazo, trapeador) no hace ruido.
	Balloon = {
		DisplayName = "Globo",
		UnlockNight = 6,
		Tier = 1,
		MaxPerFloor = 2,
		HoverHeight = 6,
		LookRange = 70,
		LookHalfAngle = 15, -- grados: hay que mirarlo casi de frente
		PopSeconds = 3, -- segundos mirandolo hasta que revienta
		DeflatePerSecond = 0.25, -- lo que se deshincha por segundo si nadie lo mira (0..1)
		LureSeconds = 10,
		LureRadius = 90,
		SafeDistance = 15, -- reventarlo desde mas lejos que esto no hace ruido
		RespawnSeconds = 45,
		RespawnMinDistance = 35,
	},
	-- Polillas de luz: persiguen las linternas encendidas y les chupan la bateria (no hacen dano).
	-- Apagar la linterna las despista; una bengala o un petardo las atrae; el destello las dispersa.
	Moth = {
		DisplayName = "Polillas",
		UnlockNight = 8,
		Tier = 1,
		MaxPerFloor = 2,
		Speed = 6, -- revoloteando
		ChaseSpeed = 13,
		HoverHeight = 5,
		SenseRange = 70, -- ven una linterna encendida a esta distancia
		DrainRange = 6,
		DrainPerSecond = 5, -- segundos de bateria por segundo (aparte del consumo normal)
		LingerSeconds = 3, -- siguen a donde estaba la luz tras apagarla
		ScatterSeconds = 15, -- dispersas tras un destello
	},
	-- Eco: se hace pasar por un companero: copia el avatar y el nombre de otro jugador (jugando solo,
	-- el tuyo), linterna y pasos. Alumbrarlo lo revela y lo hace desaparecer; el destello lo hace al
	-- instante. Si te alcanza, golpea y se esfuma. (Anda con las animaciones de Roblox, no EnemyAnimator.)
	Echo = {
		DisplayName = "Eco",
		UnlockNight = 4,
		Tier = 2,
		MaxPerFloor = 2,
		Speed = 8, -- acechando
		LungeSpeed = 17, -- al acercarse sin que lo alumbren
		LungeDistance = 14,
		Damage = 30,
		AttackRange = 4,
		AttackCooldown = 2,
		SenseRange = 80, -- te "oye" a esta distancia, aunque haya paredes
		ExposureToVanish = 1, -- segundos alumbrado para desaparecer
		VanishSeconds = 10, -- tiempo desaparecido antes de volver
		ReappearMinDistance = 35, -- vuelve lejos de los jugadores
	},
	-- Reflejo: acecha dentro de los vidrios y espejos (tag ReflectiveSurface). Si lo miras fijamente,
	-- sale y te persigue un rato. La linterna UV lo marca; el destello lo devuelve al cristal.
	Reflection = {
		DisplayName = "Reflejo",
		UnlockNight = 9,
		Tier = 2,
		MaxPerFloor = 1,
		LurkRange = 45, -- elige vidrios a esta distancia de algun jugador
		RelocateSeconds = 12, -- cambia de vidrio cada tanto si nadie lo mira
		LookRange = 50,
		LookHalfAngle = 20, -- grados: hay que mirarlo casi de frente
		EmergeSeconds = 1.5, -- segundos mirandolo hasta que sale
		EmergeWindup = 0.7, -- aviso (sale del cristal) antes de perseguir
		ChaseSpeed = 16,
		ChaseSeconds = 12,
		Damage = 30,
		AttackRange = 4,
		VanishSeconds = 10, -- tras golpear o un destello, tarda esto en volver a un vidrio
		ReappearMinDistance = 30,
	},
	-- Ducto: se arrastra por las rejillas del techo (tag CeilingVent) y se le oye. Si corres cerca
	-- de una rejilla, la hace temblar y cae sobre ti. Caminar sin correr cerca de las rejillas lo evita.
	Duct = {
		DisplayName = "Ducto",
		UnlockNight = 11,
		Tier = 2,
		MaxPerFloor = 1,
		CrawlSpeed = 14, -- por dentro del techo
		HearRange = 55, -- oye a quien corre a esta distancia
		DropRange = 14, -- distancia horizontal a la rejilla para dejarse caer
		RattleSeconds = 1.3, -- la rejilla tiembla antes de caer (aviso)
		LandSeconds = 0.8, -- al caer se queda agazapado mirandote antes de perseguirte
		HuntSpeed = 17,
		HuntSeconds = 7,
		Damage = 35,
		AttackRange = 3.5,
		AttackCooldown = 1.5,
		ClimbCooldown = 6, -- tras volver a subir no baja enseguida
	},
	-- Cajero: no hace dano, persigue al que lleva billetes y le roba una parte. Si lo aturdes
	-- (destello, porrazo, taser, trapeador) antes de que escape, recuperas el dinero.
	Cashier = {
		DisplayName = "Cajero",
		UnlockNight = 6,
		Tier = 2,
		MaxPerFloor = 1,
		Speed = 10, -- patrullando
		ChaseSpeed = 15,
		FleeSpeed = 19,
		MinCash = 10, -- ignora a quien lleva menos
		StealFraction = 0.3,
		StealMin = 10,
		AttackRange = 3.5,
		FleeSeconds = 14, -- si no lo aturdes en este tiempo, se queda el dinero
		StealCooldown = 20,
		-- Va a por el jugador con mas billetes del mall (aunque no lo vea) y quien lo aturde
		-- se queda con todo lo que haya robado (2026-11-25).
	},
	-- Megafonia: no tiene cuerpo. Anuncia tareas falsas con su marca "!"; al acercarte, salta
	-- una alarma que atrae a los enemigos. Las falsas NO salen en tu lista de tareas.
	Intercom = {
		DisplayName = "Megafonía",
		UnlockNight = 12,
		Tier = 2,
		MaxPerFloor = 1,
		FirstDelay = 20, -- segundos hasta el primer anuncio
		Interval = { 45, 70 }, -- segundos entre anuncios
		FakeLifetime = 60, -- la tarea falsa desaparece sola
		MinDistance = 40, -- la pone a esta distancia de los jugadores (o mas)
		MaxDistance = 120,
		TriggerRange = 7,
		LureSeconds = 12,
		LureRadius = 110,
	},
	-- Rastro: si pisas un derrame te marca y te sigue a donde vayas (incluso a un escondite).
	-- Limpiar los derrames lo mantiene a raya. Cada derrame sin limpiar lo hace mas rapido.
	Tracker = {
		DisplayName = "Rastro",
		UnlockNight = 7,
		Tier = 2,
		MaxPerFloor = 1,
		Speed = 10, -- patrullando
		ChaseSpeed = 15, -- si te ve sin olor
		TrackSpeed = 18, -- siguiendo tu olor
		Damage = 30,
		AttackRange = 3.5,
		AttackCooldown = 1.5,
		MarkSeconds = 20, -- lo que dura el olor tras pisar un derrame
		SpeedPerDirtySpill = 0.08, -- +8% por cada derrame fallado esta noche
	},
	-- Estatua de la fuente: la estatua de la fuente central (tag FountainStatue) despierta y
	-- te sigue sin descanso; te siente a traves de las paredes. No le afectan el destello,
	-- el porrazo, el taser ni los petardos: SOLO la frena la luz de una bengala.
	Statue = {
		DisplayName = "Estatua",
		UnlockNight = 7,
		Tier = 3,
		MaxPerFloor = 1,
		MaxTotal = 1, -- solo hay una estatua
		TaserImmune = true,
		Speed = 9.5, -- mas lenta que caminar: se la deja atras, pero no para nunca
		SenseRange = 110, -- te siente (pasos) a esta distancia aunque haya paredes
		Damage = 50,
		AttackRange = 4.5,
		AttackCooldown = 2,
		-- Hachazo: levanta el hacha (aviso), la deja caer (el golpe, si sigues a su alcance)
		-- y la recupera. Mientras tanto no anda.
		SwingWindup = 0.5,
		SwingStrike = 0.15,
		SwingRecover = 0.5,
		SwingReach = 6.5, -- alcance del hachazo al caer (studs)
		WakeSeconds = 2.5, -- tiembla en la fuente antes de bajar
		FlareMargin = 3, -- se detiene a esta distancia del borde de la luz de una bengala
	},
	-- Mimico: una de las maquinas expendedoras del mall (tag VendingMachine) esta viva.
	-- No se mueve. Muerde a quien intenta comprar en ella o se queda delante. Pistas: sus
	-- luces parpadean y gotea; la linterna UV la delata y el destello la hace enseñar los dientes.
	Mimic = {
		DisplayName = "Mímico",
		UnlockNight = 9,
		Tier = 3,
		MaxPerFloor = 1,
		MaxTotal = 2,
		Damage = 60,
		BiteRange = 5, -- delante de la maquina
		LingerSeconds = 2.5, -- quedarse delante tanto tiempo tambien lo hace morder
		RelocateSeconds = 40, -- tras morder cambia de maquina (lejos de los jugadores)
		TellInterval = { 5, 10 }, -- segundos entre pistas (parpadeo / goteo) si hay alguien cerca
		TellRange = 30,
		RevealSeconds = 4, -- UV o destello: se le ven los dientes
	},
	-- Cazador: marca al jugador mas solo y lo persigue sabiendo siempre donde esta.
	-- Ignora a los demas. Reunirte con otro jugador (o esconderte lejos de el) rompe la marca.
	Hunter = {
		DisplayName = "Cazador",
		UnlockNight = 11,
		Tier = 3,
		MaxPerFloor = 1,
		MaxTotal = 1,
		Speed = 9, -- buscando presa
		ChaseSpeed = 15.5, -- algo mas rapido que caminar: hay que correr
		Damage = 45,
		AttackRange = 4,
		AttackCooldown = 2,
		LonelyDistance = 35, -- marca al que este a mas de esto del resto (o jugando solo)
		GroupDistance = 15, -- a esta distancia de otro jugador...
		GroupSeconds = 3, -- ...durante este tiempo, la marca se rompe
		HideEscapeDistance = 25, -- esconderse con el Cazador mas lejos que esto rompe la marca
		MarkSeconds = 35, -- la marca dura como mucho esto
		MarkCooldown = 15, -- pausa antes de marcar a otro
		RetreatSeconds = 20, -- tras golpear desaparece y vuelve lejos
	},
	-- JEFES (sin Tier: el director de aparicion no los saca; los pone BossService)
	-- El Gerente: patrulla con su walkie; si te ve, te marca y te persigue.
	Manager = {
		DisplayName = "El Gerente",
		Speed = 10,
		ChaseSpeed = 15.5,
		Damage = 40,
		AttackRange = 4,
		AttackCooldown = 1.8,
		StunSeconds = 2, -- destello, taser y empujones solo lo frenan un momento
	},
	-- Luni, la mascota gigante de Plaza Luna: corre detras del grupo mas numeroso (sabe
	-- donde esta). El destello, el taser y los empujones la FRENAN, pero no la paran.
	Luni = {
		DisplayName = "Luni",
		Speed = 12, -- buscando
		ChaseSpeed = 17, -- corre: mas que caminar, menos que correr (22)
		Damage = 45,
		AttackRange = 5.5,
		AttackCooldown = 1.5,
		GroupRadius = 25, -- jugadores a esta distancia cuentan como el mismo grupo
		SlowMultiplier = 0.4, -- frenada: va a esta fraccion de su velocidad...
		SlowSeconds = 3, -- ...durante este tiempo
	},
	-- El Coleccionista: altisimo, con mascara de porcelana. Persigue a quien ve; cada
	-- jugador que convierte en maniqui lo hace mas rapido.
	Collector = {
		DisplayName = "El Coleccionista",
		Speed = 9,
		ChaseSpeed = 13.5,
		SpeedPerConverted = 0.15, -- +15% por cada jugador convertido
		Damage = 35,
		AttackRange = 4,
		AttackCooldown = 1.6,
		StunSeconds = 2,
	},
	-- Maniqui convertido (un jugador caido del Coleccionista): se comporta como un Maniqui.
	Converted = {
		DisplayName = "Maniquí convertido",
	},
	-- Vigilante: patrulla y ve a traves de las camaras de seguridad (tag SecurityCamera).
	-- Esquiva sus haces rojos o ciega las camaras con el destello.
	Watcher = {
		DisplayName = "Vigilante",
		UnlockNight = 8,
		Tier = 3,
		MaxPerFloor = 1,
		Speed = 11,
		ChaseSpeed = 17,
		Damage = 40,
		AttackRange = 4,
		AttackCooldown = 1.8,
		AlertMemory = 10, -- segundos que va hacia donde una camara te vio
	},
}

----------------------------------------------------------------------
-- Bestiario (panel BESTIARIO del lobby)
----------------------------------------------------------------------
-- Empieza vacio: cada entidad se desbloquea (para siempre, en los datos del jugador)
-- la primera vez que se topa con ella en el mall (server/BestiaryService):
--   * con cuerpo: tenerla a la vista, de cerca y sin paredes en medio;
--   * Eco, Mimico, Megafonia y La Garra (se disfrazan o no tienen cuerpo): al sufrirla;
--   * jefes: al empezar su noche.
-- Photos: foto de cada entidad, sacada en el mall (assets/bestiary/*.png, subidas como Image
-- el 2026-11-26). La Garra usa su dibujo de la mano (Config.Claw.HandImage).
Config.Bestiary = {
	SeeRange = 30, -- studs: a esta distancia (o menos) y a la vista, cuenta como encontrada
	CloseRange = 8, -- tan cerca cuenta aunque no la estes mirando de frente
	ViewDot = 0.35, -- ~70 grados a cada lado de hacia donde miras
	CheckSeconds = 0.5,
	-- Tipos de enemigo que no se descubren por verlos (se disfrazan, no tienen cuerpo o
	-- son parte de otro): los descubre su propio modulo al sufrirlos.
	NotBySight = { Echo = true, Mimic = true, Intercom = true, SecurityCamera = true, Converted = true },
	Photos = {
		Mannequin = "rbxassetid://99401020032570",
		Blackout = "rbxassetid://87674493158599",
		Cart = "rbxassetid://118662214738337",
		Balloon = "rbxassetid://129338872831112",
		Echo = "rbxassetid://127960114838982",
		Claw = "rbxassetid://77120250449575",
		Moth = "rbxassetid://137930811462250",
		Reflection = "rbxassetid://91553475068571",
		Cashier = "rbxassetid://114779486741624",
		Duct = "rbxassetid://92377648504175",
		Tracker = "rbxassetid://97373458421431",
		Luni = "rbxassetid://99715678659053",
		Intercom = "rbxassetid://89392111433218",
		Statue = "rbxassetid://78422514948105",
		Watcher = "rbxassetid://140074764926630",
		Mimic = "rbxassetid://78516582833922",
		Hunter = "rbxassetid://106659802566824",
		Manager = "rbxassetid://122977971721115",
		Collector = "rbxassetid://117257794026492",
		Central = "rbxassetid://130370274494055",
	} :: { [string]: string },
	-- Por orden de llegada (calendario del 2026-11-30: una nueva por noche hasta la 4, luego dos)
	Order = {
		"Mannequin", "Blackout", "Cart", "Claw", "Echo",
		"Luni", "Balloon", "Cashier", "Tracker", "Statue",
		"Moth", "Watcher", "Reflection", "Mimic", "Manager",
		"Duct", "Hunter", "Intercom", "Collector", "Central",
	},
	Entries = {
		Mannequin = {
			Name = "Maniquí",
			Night = 1,
			Description = "Los maniquíes de los escaparates cobran vida de noche y se acercan sin hacer ruido.",
			Counter = "Solo se mueven cuando nadie los mira. Mantenlos a la vista y aléjate de espaldas.",
		},
		Blackout = {
			Name = "Apagón",
			Night = 2,
			Description = "Una sombra flotante que apaga las luces de la zona donde está.",
			Counter = "Alúmbralo con la linterna unos segundos o usa el destello: huye de la luz.",
		},
		Cart = {
			Name = "Carrito",
			Night = 3,
			Description = "Un carrito de la compra poseído que embiste en línea recta.",
			Counter = "Cuando tiemble, apártate de su camino. Si choca contra una pared, queda aturdido.",
		},
		Balloon = {
			Name = "Globo",
			Night = 6,
			Description = "Un globo que flota quieto en los pasillos. Si se hincha demasiado, revienta.",
			Counter = "No lo mires fijamente: el estallido atrae a todos los enemigos. Reviéntalo de lejos.",
		},
		Echo = {
			Name = "Eco",
			Night = 4,
			Description = "Copia el aspecto de tus compañeros (o el tuyo si juegas solo) para acercarse.",
			Counter = "Si un \"compañero\" se te acerca sin decir nada, alúmbralo con la linterna: desaparece.",
		},
		Claw = {
			Name = "La Garra",
			Night = 3,
			Description = "Castiga al equipo que deja caducar tareas: se agarra a quien menos haya hecho.",
			Counter = "No dejen caducar 3 tareas. Si te agarra, completa 2 tareas en 1 minuto.",
		},
		Moth = {
			Name = "Polillas",
			Night = 8,
			Description = "Un enjambre que persigue las linternas encendidas y les chupa la batería.",
			Counter = "Apaga la linterna para despistarlas, o lánzales una bengala o un petardo.",
		},
		Reflection = {
			Name = "Reflejo",
			Night = 9,
			Description = "Vive dentro de los vidrios y los espejos del mall. Sale si lo miras.",
			Counter = "Si ves una silueta en un cristal, no la mires fijamente. El destello lo devuelve al vidrio.",
		},
		Cashier = {
			Name = "Cajero",
			Night = 6,
			Description = "No hace daño: va a por quien lleve más billetes y le roba una parte.",
			Counter = "Atúrdelo mientras huye (destello, porrazo, taser...) y te quedas con todo lo que robó.",
		},
		Duct = {
			Name = "Ducto",
			Night = 11,
			Description = "Se arrastra por dentro del techo. Se le oye moverse en las rejillas.",
			Counter = "Si oyes ruido arriba, camina sin correr: correr cerca de una rejilla lo hace caer sobre ti.",
		},
		Tracker = {
			Name = "Rastro",
			Night = 7,
			Description = "Huele los derrames. A quien pisa uno lo sigue a donde vaya, incluso a un escondite.",
			Counter = "Limpia los derrames y no los pises. El extintor tapa tu olor.",
		},
		Luni = {
			Name = "Luni, la mascota",
			Night = 5,
			Boss = true,
			Description = "La mascota gigante de Plaza Luna. Corre detrás del grupo más numeroso.",
			Counter = "Atráiganla al cuarto del generador y activen el apagón de sector con ella dentro.",
		},
		Intercom = {
			Name = "Megafonía",
			Night = 12,
			Description = "La voz de los altavoces pone marcas de tareas que no existen.",
			Counter = "Si ves una marca de tarea que no está en tu lista, no vayas: es una trampa que atrae a los enemigos. La linterna UV la delata.",
		},
		Statue = {
			Name = "Estatua",
			Night = 7,
			Description = "La estatua de la fuente despierta y te sigue sin descanso, aunque haya paredes.",
			Counter = "Es lenta: déjala atrás. Nada la detiene salvo la luz de una bengala.",
		},
		Watcher = {
			Name = "Vigilante",
			Night = 8,
			Description = "Patrulla el mall y ve a través de las cámaras de seguridad.",
			Counter = "Evita los haces rojos de las cámaras o ciégalas con el destello.",
		},
		Mimic = {
			Name = "Mímico",
			Night = 9,
			Description = "Una de las máquinas expendedoras está viva y muerde.",
			Counter = "Si sus luces parpadean o gotea, no compres en ella. La linterna UV la delata.",
		},
		Hunter = {
			Name = "Cazador",
			Night = 11,
			Description = "Marca al jugador que esté más solo y lo persigue sabiendo siempre dónde está.",
			Counter = "Si te marca, reúnete con tu equipo o escóndete lejos de él.",
		},
		Manager = {
			Name = "El Gerente",
			Night = 10,
			Boss = true,
			Description = "Patrulla con su walkie y da órdenes: refuerzos y persianas cerradas.",
			Counter = "Destruyan sus radios escondidas: no se ven de lejos, búsquenlas por el sonido.",
		},
		Collector = {
			Name = "El Coleccionista",
			Night = 15,
			Boss = true,
			Description = "Altísimo, con máscara de porcelana. Convierte a los caídos en maniquíes.",
			Counter = "Devuelvan los objetos perdidos a sus tiendas y revivan rápido a los caídos.",
		},
		Central = {
			Name = "La Central",
			Night = 20,
			Boss = true,
			Description = "El sistema del mall se vuelve contra ustedes: luces, persianas y megafonía.",
			Counter = "Reinicien sus servidores casi a la vez: tendrán que separarse por plantas.",
		},
	},
}

-- La noche de cada entrada sale del desbloqueo real (Config.Enemies / Config.Claw), asi el
-- panel ("Aparece desde la noche X") no se desfasa si se cambia el calendario.
for id, entry in Config.Bestiary.Entries do
	local enemy = Config.Enemies[id]
	if enemy and enemy.UnlockNight then
		entry.Night = enemy.UnlockNight
	elseif id == "Claw" then
		entry.Night = Config.Claw.UnlockNight
	end
end

-- Notas del antiguo vigilante (server/NoteService, client/NotesFX, client/NoteReader,
-- 2026-11-30). Cada noche aparece en un sitio al azar del mall la siguiente que te falta
-- (solo la ves tu); al cogerla se lee y queda en BESTIARIO > NOTAS del lobby.
-- Son paginas viejas: Date = cuando las escribio (1997-98); Margin = lo que anoto a mano
-- otro que las encontro años despues (no es la primera vez que pasa).
Config.Notes = {
	MinDistance = 45, -- studs de ti a los que aparece (como minimo)...
	MaxDistance = 220, -- ...y como maximo
	PickDistance = 8,
	-- Nota secreta (un guiño): no es del vigilante ni cuenta para las 12. Cada noche, con
	-- Chance, la pagina que te sale es esta (si aun no la tienes y ya encontraste MinFound
	-- de las normales). Da el titulo «Vida tranquila» (Config.Titles.QuietLife).
	Secret = { Id = "NoteQuiet", Chance = 0.1, MinFound = 3 },
	Order = {
		"Note1", "Note2", "Note3", "Note4", "Note5", "Note6",
		"Note7", "Note8", "Note9", "Note10", "Note11", "Note12",
	},
	Entries = {
		Note1 = {
			Title = "Primer turno",
			Date = "3 de marzo de 1997",
			Text = "Me contrataron para el turno de noche de Plaza Luna. Me dijeron una sola regla: haz tus tareas antes de las 6 AM. Me pareció raro que lo repitieran tres veces.",
		},
		Note2 = {
			Title = "Los escaparates",
			Date = "9 de marzo de 1997",
			Text = "Los maniquíes de la tienda de ropa no están donde los dejé. Lo apunto para estar seguro: al cerrar miraban al pasillo. Ahora miran hacia mí.",
		},
		Note3 = {
			Title = "El ala sur",
			Date = "17 de marzo de 1997",
			Text = "El ala sur lleva años «en obras». Nadie trabaja ahí. Esta noche había luz dentro y se oían herramientas, aunque no hay electricidad en esa parte.",
			Margin = "Sigue en obras. — 2004",
		},
		Note4 = {
			Title = "La mascota",
			Date = "2 de abril de 1997",
			Text = "Encontré cajas con disfraces de Luni, la mascota de la inauguración. Uno estaba vacío y abierto por la espalda, como si alguien hubiera salido de él. Dejé las cajas cerradas. Ya no están.",
		},
		Note5 = {
			Title = "Un compañero",
			Date = "20 de abril de 1997",
			Text = "Anoche un compañero perdió las 3 tareas. Antes de las 6 algo se lo llevó delante de mí, y nadie en la mañana recuerda su nombre. Desde entonces no dejo ni una sin hacer.",
			Margin = "Al mío también. — 2009",
		},
		Note6 = {
			Title = "La fuente",
			Date = "11 de mayo de 1997",
			Text = "La estatua de la fuente tenía el hacha en alto. Hoy la tiene apoyada en el suelo, y el agua del estanque está quieta, sin una onda. No me acerco a la fuente después de las 3.",
		},
		Note7 = {
			Title = "El Gerente",
			Date = "29 de mayo de 1997",
			Text = "He visto al gerente a las 4 de la mañana, con su walkie, dando órdenes a nadie. Las persianas bajaban a su paso. Mañana pregunto en la oficina. (No hay nadie en la oficina por la mañana. Nunca lo hay.)",
		},
		Note8 = {
			Title = "Los espejos",
			Date = "14 de junio de 1997",
			Text = "En el probador mi reflejo tardó un segundo en levantar la mano. Tapé el espejo con una sábana. Al volver, la sábana estaba doblada en el suelo, muy bien doblada.",
			Margin = "No mires. — 2011",
		},
		Note9 = {
			Title = "La colección",
			Date = "2 de agosto de 1997",
			Text = "Faltan compañeros del turno de noche, pero en la tienda de ropa hay maniquíes nuevos. Uno lleva mi placa de hace dos años, la que perdí. Alguien los está coleccionando.",
			Margin = "Ahora hay más. — 2016",
		},
		Note10 = {
			Title = "La Central",
			Date = "30 de octubre de 1997",
			Text = "Las cámaras se encienden solas y la megafonía dice tareas que no existen. El sistema del mall no está estropeado: aprende. Sabe dónde estoy, sabe cuándo me escondo.",
		},
		Note11 = {
			Title = "Lo que quiere el mall",
			Date = "24 de diciembre de 1997",
			Text = "Ya lo entiendo. A Plaza Luna no le importa si sobrevivimos. Le importa que el trabajo se haga. Mientras se cumple la cuota, duerme a medias. Cuando fallamos, despierta.",
		},
		Note12 = {
			Title = "Si estás leyendo esto",
			Date = "1998",
			Text = "No pude terminar mi último turno. Si encuentras esta nota, eres el nuevo. Haz las tareas, no te separes del grupo, no mires los espejos y, pase lo que pase, llega a las 6 AM. A las 6 se duerme todo. Casi todo.",
			Margin = "Yo la encontré en 2019. Seguimos aquí.",
		},
		-- Secreta (Config.Notes.Secret): de un empleado de la seccion de caballeros
		NoteQuiet = {
			Title = "Una vida tranquila",
			Date = "1999",
			Text = "Tengo 33 años. Trabajo en la sección de caballeros de Plaza Luna y salgo a las 8 en punto: nunca hago horas extra. No fumo, bebo un vaso de leche caliente antes de dormir y duermo ocho horas exactas. Me levanto sin cansancio, como un recién nacido. Solo quiero una vida tranquila.",
			Secret = true,
		},
	},
}

-- Primera noche guiada (server/Tutorial + client/TutorialUI, 2026-11-30). Para todos los
-- que no la terminaron ni la saltaron (data.TutorialDone), tambien veteranos. Cada uno
-- la ve en su pantalla durante la noche real; los pasos van en orden y cada uno se cumple
-- al hacerlo o, si no, pasado su Timeout (segundos). {Accion} = tecla segun el dispositivo
-- (client/InputHints; en tactil, "su botón").
Config.Tutorial = {
	Steps = {
		{
			Id = "Flashlight",
			Title = "Está oscuro",
			Text = "Enciende la linterna {Flashlight}. Gasta batería: apágala cuando no la necesites.",
			Timeout = 40,
		},
		{
			Id = "Task",
			Title = "Las tareas",
			Text = "Mira la lista de la derecha y sigue la marca ! de una tarea. Entre todos hay que cumplir la cuota antes de las 6 AM.",
			Timeout = 150,
		},
		{
			Id = "Hide",
			Title = "Si algo te persigue",
			Text = "Corre {Sprint} y escóndete: al acercarte a un escondite sale la opción «Esconderse». Si no te vieron entrar, no te encuentran.",
			Timeout = 90,
		},
		{
			Id = "Flash",
			Title = "El destello",
			Text = "Si te alcanzan, el destello {Flash} aturde a los que estén cerca. Luego tarda en recargarse.",
			Timeout = 60,
		},
		{
			Id = "Done",
			Title = "¡Ya sabes lo básico!",
			Text = "Cumplan la cuota y sobrevivan hasta las 6 AM. Entre noches mejoren su equipo. ¡Suerte!",
			Timeout = 12,
		},
	},
}

-- Pistas por radio (server/RadioHints, 2026-11-30): la primera vez en la partida que sale
-- una entidad que aun NO tienes en el bestiario, "Seguridad" dice una frase que insinua la
-- contramedida sin nombrarla. Delay: segundos tras aparecer; Gap: separacion minima entre
-- dos pistas al mismo jugador (si salen varias a la vez, van en cola).
Config.RadioHints = {
	Delay = 6,
	Gap = 8,
	Speaker = "Seguridad",
	Lines = {
		Mannequin = "Algo se mueve en los escaparates cuando nadie mira. No le quites ojo.",
		Blackout = "Las luces se apagan solas en algunas zonas... y a esa sombra no le gusta la linterna.",
		Cart = "Se oyen ruedas por los pasillos. Si algo tiembla delante de ti, apártate.",
		Claw = "Cada tarea que se pierde, algo la apunta. Y se la cobra al que menos haya trabajado.",
		Echo = "Si un compañero se te acerca sin decir nada, ilumínale la cara antes de dejarlo llegar.",
		Balloon = "Hay globos flotando en los pasillos. No te quedes mirándolos.",
		Cashier = "Alguien va detrás del dinero. Si te roba, no lo dejes escapar sin un buen susto.",
		Tracker = "Algo olfatea los derrames. Mejor no pisarlos... y limpiarlos.",
		Statue = "La fuente está vacía. Es lenta, pero no se cansa: solo la luz de una bengala la para.",
		Moth = "Algo revolotea buscando la luz. Si te persigue, apaga la linterna.",
		Watcher = "Las cámaras se han encendido solas. Si ves un haz rojo, no te pongas delante.",
		Reflection = "No te quedes mirando los cristales. Hay alguien al otro lado.",
		Mimic = "No te fíes de todas las máquinas expendedoras. Si una parpadea o gotea, no compres.",
		Duct = "Algo se arrastra por el techo. Cerca de las rejillas, no corras.",
		Hunter = "Esta noche algo va a por quien ande solo. No se separen.",
		Intercom = "La megafonía dice cosas raras. Fíate solo de tu lista de tareas.",
	} :: { [string]: string },
}

----------------------------------------------------------------------
-- Eventos de la noche (EventDirector, un modulo por evento en server/Events)
----------------------------------------------------------------------
-- Uno cada 2-3 minutos, como mucho 1 activo, y un numero maximo por noche (PerNight).
-- Cada evento tiene su enfriamiento (Cooldown, en segundos de juego).
-- Weight: probabilidad relativa. Los mas fuertes (Apagon general, Oleada, Megafonia hackeada,
-- Hora de oro, Suministros, Camaras amigas) tienen menos peso que los normales (8-10).
-- Kind: "Bad" | "Good" | "Mixed" (color del aviso). Floor: true = ocurre en una planta
-- (la de mas jugadores, con algo de azar); false = en todo el mall.
-- Las "misiones de evento" no cuentan para la cuota, no pagan y no avanzan el reloj;
-- si caducan, el evento sigue (se prolonga).
Config.EventDirector = {
	FirstDelay = 60, -- segundos desde el inicio de la noche hasta el primer evento
	Interval = { 120, 180 }, -- segundos entre el inicio de un evento y el siguiente
	GapAfterEnd = 20, -- y al menos esto tras terminar el anterior
	-- Eventos por noche. Cada noche se decide al empezar cuantos habra: hay Max huecos y
	-- cada uno sale con probabilidad Chance (asi no esta asegurado que salgan todos).
	-- GuaranteedBad: cuantos de ellos seran negativos seguro.
	PerNight = {
		{ UpToNight = 4, Max = 1, Chance = 0.65 }, -- noches 1-4: como mucho 1
		{ UpToNight = 10, Max = 2, Chance = 0.7 }, -- noches 5-10: como mucho 2
		{ UpToNight = math.huge, Max = 3, Chance = 1, GuaranteedBad = 2 }, -- 11+: 3, 2 negativos
	},
	-- Los negativos salen algo mas que los positivos, y los positivos cada vez menos:
	-- peso de un positivo x max(GoodMin, 1 - GoodFadePerNight * (noche - 1)).
	BadWeightMultiplier = 1.25,
	GoodFadePerNight = 0.06,
	GoodMin = 0.35,
}

Config.Events = {
	GeneralBlackout = {
		DisplayName = "Apagón general",
		Kind = "Bad",
		Description = "Todo el mall se queda a oscuras. Reinicien los generadores principales.",
		MinNight = 4,
		Weight = 5, -- de los mas fuertes: sale menos
		Cooldown = 600,
		Floor = false,
		MaxSeconds = 240, -- si nadie arregla nada, vuelve la luz a los 4 minutos
		MissionSeconds = 90, -- tiempo de cada mision de generador (al caducar se renueva)
		HoldSeconds = 6,
	},
	Fog = {
		DisplayName = "Neblina",
		Kind = "Bad",
		Description = "Una niebla densa entra en el mall. Ni tú ni ellos verán lejos.",
		MinNight = 3,
		Weight = 10,
		Cooldown = 420,
		Floor = false,
		Duration = 90,
		FadeSeconds = 10,
		SenseMultiplier = 0.6, -- los enemigos ven a menos distancia
	},
	WeakBatteries = {
		DisplayName = "Baterías débiles",
		Kind = "Bad",
		Description = "Las linternas gastan el doble de batería durante 2 minutos.",
		MinNight = 2,
		Weight = 10,
		Cooldown = 420,
		Floor = false,
		Duration = 120,
		DrainMultiplier = 2,
	},
	Wave = {
		DisplayName = "Oleada",
		Kind = "Bad",
		Description = "Una horda de entidades aparece en tu planta durante 60 segundos.",
		MinNight = 3,
		Weight = 5, -- de los mas fuertes: sale menos
		Cooldown = 480,
		Floor = true,
		Duration = 60,
		BaseCount = 3,
		PerNights = 3, -- +1 enemigo cada 3 noches
		MaxCount = 8,
	},
	MarkedPlayer = {
		DisplayName = "Jugador marcado",
		Kind = "Bad",
		Description = "Un jugador atrae a los enemigos. Se anula acercándose a un compañero.",
		MinNight = 2,
		Weight = 8,
		Cooldown = 420,
		Floor = false,
		Duration = 45,
		LureRadius = 80,
		ClearDistance = 10, -- junto a un companero a esta distancia...
		ClearSeconds = 10, -- ...durante este tiempo seguido (era 1.5: se quitaba demasiado facil)
	},
	HackedIntercom = {
		DisplayName = "Megafonía hackeada",
		Kind = "Bad",
		Description = "La megafonía anuncia tareas falsas. Fíate solo de tu lista.",
		MinNight = 5,
		Weight = 4, -- de los mas fuertes: sale menos
		Cooldown = 600,
		Floor = true,
		Duration = 120,
		Interval = { 20, 30 }, -- anuncia mucho mas seguido que la Megafonia normal
	},
	-- ¡Escondanse! (2026-11-30, para que los escondites importen): sirena y WarningSeconds de
	-- aviso con los escondites libres mas cercanos marcados en pantalla; luego algo barre el
	-- mall SweepSeconds y quien no este escondido pierde DamageFraction de su vida maxima
	-- (una vez). client/HideNowFX pinta las marcas, la luz roja y los sonidos.
	HideNow = {
		DisplayName = "¡Escóndanse!",
		Kind = "Bad",
		Description = "Suena la sirena: algo va a barrer el mall. Escóndete antes de que llegue.",
		MinNight = 3,
		Weight = 8,
		Cooldown = 480,
		Floor = false,
		WarningSeconds = 20,
		SweepSeconds = 6,
		DamageFraction = 0.6,
		MarkNearest = 3, -- escondites libres marcados en pantalla durante el aviso
	},
	FireAlarm = {
		DisplayName = "Alarma de incendio",
		Kind = "Bad",
		Description = "Los rociadores mojan una zona: allí vas más lento y las bengalas se apagan. Apaguen la alarma.",
		MinNight = 4,
		Weight = 8,
		Cooldown = 480,
		Floor = true,
		Duration = 90,
		Radius = 40, -- zona mojada alrededor de donde salta (junto a un jugador de la planta)
		WalkMultiplier = 0.6, -- suelo mojado (tambien al correr)
		HoldSeconds = 3,
	},
	GoldenHour = {
		DisplayName = "Hora de oro",
		Kind = "Good",
		Description = "Las tareas pagan el doble 2 minutos... pero los enemigos van más rápido.",
		MinNight = 1,
		Weight = 6, -- de los mas fuertes: sale menos
		Cooldown = 480,
		Floor = false,
		Duration = 120,
		RewardMultiplier = 2,
		EnemySpeedMultiplier = 1.15,
	},
	Supplies = {
		DisplayName = "Suministros",
		Kind = "Good",
		Description = "Ha caído una caja de suministros. Ábrela antes de que se la lleven.",
		MinNight = 1,
		Weight = 6, -- de los mas fuertes: sale menos
		Cooldown = 360,
		Floor = true,
		MissionSeconds = 90,
		HoldSeconds = 1.5,
		Items = { Flare = 1, Battery = 1, Medkit = 1 }, -- para quien la abre
	},
	FriendlyCameras = {
		DisplayName = "Cámaras amigas",
		Kind = "Good",
		Description = "Las cámaras de seguridad funcionan: úsalas para ver a todas las entidades.",
		MinNight = 2,
		Weight = 6, -- de los mas fuertes: sale menos
		Cooldown = 420,
		Floor = false,
		MissionSeconds = 75,
		HoldSeconds = 2,
		RevealSeconds = 10,
	},
	IsolatedFloor = {
		DisplayName = "Piso aislado",
		Kind = "Bad",
		Description = "Unas rejas bloquean las escaleras: tu planta queda cortada. Desbloqueen el acceso.",
		MinNight = 3,
		Weight = 7,
		Cooldown = 480,
		Floor = true, -- la planta que queda aislada
		MaxSeconds = 450, -- si nadie la arregla, las rejas suben solas (7,5 min)
		MissionSeconds = 225, -- al caducar, otra oportunidad
		HoldSeconds = 15, -- cuesta desbloquear la reja
	},
	ShuttersClosed = {
		DisplayName = "Persianas cerradas",
		Kind = "Bad",
		Description = "Varias tiendas se sellan. Ábranlas desde su persiana (también desde dentro).",
		MinNight = 2,
		Weight = 8,
		Cooldown = 420,
		Floor = true,
		Stores = 6,
		MaxSeconds = 150,
		MissionSeconds = 75,
		HoldSeconds = 3,
	},
	NightMerchant = {
		DisplayName = "Mercader nocturno",
		Kind = "Good",
		Description = "Un mercader aparece un minuto con ofertas raras. Búscalo por su marca $.",
		MinNight = 2,
		Weight = 6,
		Cooldown = 480,
		Floor = true,
		Duration = 60,
		OffersShown = 3,
		-- Solo cosas importantes: armas (algunas mejoradas) y exclusivos del mercader.
		-- Cada jugador puede comprar cada oferta una vez.
		--   Item = clave de Config.ShopItems (+ Amount)
		--   Weapon = clave de Config.Weapons (+ Uses: usos de esta version; si ya la llevas, se recarga)
		Offers = {
			-- (precios de armas en proporcion a los de la tienda, 2026-11-24)
			{ Weapon = "Taser", Uses = 20, Price = 3800, Label = "Taser cargado (20 usos)" },
			{ Weapon = "Extinguisher", Uses = 12, Price = 1400, Label = "Extintor doble (12 usos)" },
			{ Weapon = "UVFlashlight", Price = 1100, Label = "Linterna UV (rebajada)" },
			{ Weapon = "WetFloorSign", Uses = 6, Price = 1000, Label = "Carteles de piso mojado (6 usos)" },
			{ Item = "FlashlightPro", Amount = 1, Price = 700, Label = "Linterna Pro (rebajada)" },
			-- Exclusivos
			{ Item = "BigMedkit", Amount = 1, Price = 250 },
			{ Item = "MagnesiumFlare", Amount = 1, Price = 220 },
			{ Item = "LithiumBattery", Amount = 1, Price = 180 },
			{ Item = "BigFirecracker", Amount = 1, Price = 160 },
			{ Item = "SmokeBomb", Amount = 1, Price = 200 },
			{ Item = "MysterySoda", Amount = 1, Price = 150 },
		},
	},
	LostBriefcase = {
		DisplayName = "Maletín perdido",
		Kind = "Mixed",
		-- Entregarlo: +Reward para quien lo entrega. Quedarselo (mientras lo llevas): +Reward y
		-- quedas maldito tu solo. Si se acaba el tiempo y nadie hizo nada: malditos todos.
		-- (Config.Curse: doble de dano hasta caer o hasta el final de la noche)
		Description = "Hay un maletín con billetes en una zona oscura. Entrégalo en Objetos perdidos, o quédatelo y quedarás maldito. Si nadie hace nada, malditos todos.",
		MinNight = 2,
		Weight = 7,
		Cooldown = 420,
		Floor = true,
		MaxSeconds = 150,
		Reward = 500, -- para quien lo entrega
		RewardPerNight = 0,
		CarryWalkMultiplier = 0.75,
	},
	OpenStore = {
		DisplayName = "Tienda abierta",
		Kind = "Mixed",
		Description = "Una tienda se abrió con botín dentro... pero tiene alarma.",
		MinNight = 3,
		Weight = 7,
		Cooldown = 420,
		Floor = true,
		Duration = 90,
		Bags = 3,
		BagValue = { 40, 80 }, -- billetes por bolsa (para quien la coge)
		BagValuePerNight = 10,
		LureSeconds = 15,
		LureRadius = 110,
	},
}

----------------------------------------------------------------------
-- Jefes (BossService, un modulo por jefe en server/Bosses)
----------------------------------------------------------------------
-- Un jefe cada Every noches, en el orden de Order (y se repiten). Si el jefe de esa
-- noche aun no tiene modulo, la noche es normal. En la noche de jefe:
--   * enemigos con la mitad del presupuesto (Config.SpawnDirector.BossBudgetMultiplier)
--     y la mitad de tareas (GoalMultiplier); no hay eventos al azar;
--   * para llegar a las 6 AM hay que completar las tareas Y vencer al jefe;
--   * sus misiones son misiones de evento (no pagan ni avanzan el reloj);
--   * al vencerlo: Reward billetes a cada uno, Lifetime.BossesDefeated y Boss_<Id> (+ logro).
Config.Bosses = {
	Every = 5,
	-- De mas facil a mas dificil: Luni (noche 5), Gerente (10), Coleccionista (15), Central (20)
	Order = { "Luni", "Manager", "Collector", "Central" },
	-- Despues del ultimo jefe (noche Every x #Order = 20), cada Every noches salen DOS jefes
	-- a la vez, en este orden (25 Luni + Gerente, 30 Gerente + Coleccionista...), y se
	-- repiten. Cada vuelta por las parejas (25-40 = vuelta 1, 45-60 = vuelta 2...) los
	-- refuerza (Scaling): sus cuerpos van mas rapido y tienen mas objetivos (ExtraField de
	-- cada jefe). Hay que vencer a los dos; cada uno da su premio y cuenta para su logro.
	Pairs = {
		{ "Luni", "Manager" },
		{ "Manager", "Collector" },
		{ "Collector", "Central" },
		{ "Central", "Luni" },
	},
	Scaling = {
		SpeedPerRound = 0.15, -- +15% de velocidad por vuelta...
		MaxSpeed = 0.6, -- ...hasta +60%
		ExtraPerRound = 1, -- +1 objetivo por vuelta...
		MaxExtra = 3, -- ...hasta +3
	},
	GoalMultiplier = 0.5,
	-- Diamantes al vencer a un jefe que ya habias vencido antes: esta fraccion de los
	-- diamantes de su logro (la primera vez se cobran reclamando el logro en el lobby).
	RepeatDiamondFraction = 0.75,
	-- Despues del ultimo jefe (noche Every x #Order = 20): cada Every noches de la partida
	-- que se sobreviven (25, 30...), estos diamantes para cada uno.
	PostBossDiamonds = 300,
	-- Musica de la noche de jefe: un SoundId de audio (rbxassetid://...). Vacio = un latido
	-- grave de los sonidos de Roblox. ("A Wrathful Spirit", DistroKid)
	MusicSoundId = "rbxassetid://106712288593501",
	Manager = {
		DisplayName = "El Gerente",
		Objective = "Destruyan sus {n} radios escondidas por el mall. No se ven de lejos: búsquenlas por el sonido del walkie.", -- {n} = Radios (con el refuerzo)
		Reward = 500,
		-- 5 radios escondidas (2026-11-25): no se ven de lejos (marcador solo a RadioMarkerDistance)
		-- pero suenan (voces de walkie, Config.Sounds.Missions.ManagerRadio) hasta RadioSoundDistance.
		Radios = 5,
		RadioMarkerDistance = 5,
		RadioSoundDistance = 40,
		ExtraField = "Radios", -- (refuerzo desde la noche 25: +1 radio por vuelta)
		-- Mas rapido tambien en sus ordenes: estos tiempos se dividen por el refuerzo
		FasterFields = { "CallSeconds", "ShutterSeconds" },
		RadioHoldSeconds = 4,
		RadioMinDistance = 30, -- las radios aparecen a esta distancia de los jugadores (o mas)
		CallSeconds = 30, -- cada 30 s pide refuerzos (tantos como radios le quedan)
		ReinforcementSeconds = 50, -- lo que duran los refuerzos (se solapan como mucho 2 tandas)
		ReinforcementTiers = { 1, 2 }, -- de nivel 1 y 2 (los que ya pueden salir esa noche)
		-- Los que no sirven de refuerzo: sin cuerpo, del techo, quietos o que no atacan (Cajero).
		-- (El Reflejo si: aparece en los cristales cerca de los jugadores.)
		ReinforcementExclude = { Intercom = true, Duct = true, Balloon = true, Cashier = true },
		ShutterSeconds = 50, -- cada tanto ordena cerrar persianas...
		ShutterStores = 2, -- ...de tantas tiendas...
		ShutterCloseSeconds = 30, -- ...durante este tiempo
	},
	Luni = {
		DisplayName = "Luni, la mascota",
		Objective = "Atráiganla al cuarto del generador y activen el apagón de sector con ella dentro.",
		-- Con varios apagones (desde la noche 25)
		ObjectiveMany = "Atráiganla a un generador y activen el apagón de sector con ella dentro, {n} veces (cada vez en otro generador).",
		Reward = 400,
		RoomRadius = 22, -- Luni tiene que estar a esta distancia del panel del generador
		HoldSeconds = 3, -- mantener E en el panel (con Luni dentro), jugando en equipo
		SoloHoldSeconds = 0.5, -- jugando solo (si no, es imposible: te alcanza mientras aprietas)
		Blackouts = 1, -- apagones que hacen falta (desde la noche 25, +1 por vuelta)
		ExtraField = "Blackouts",
		RecoverSeconds = 10, -- tras un apagon que no la vence, se levanta a los 10 s
		-- Al vencerla, el apagon se extiende a TODO el mall (2026-11-25): solo quedan las luces de
		-- emergencia y las de salida hasta reiniciar MallBlackoutGenerators generadores (tareas
		-- de evento, mantener E RestartHoldSeconds). Si no, dura hasta el final de la noche.
		MallBlackoutGenerators = 2,
		RestartHoldSeconds = 6,
	},
	Collector = {
		DisplayName = "El Coleccionista",
		Objective = "Devuelvan {n} objetos perdidos a sus tiendas. Revivan a los caídos antes de que se conviertan en maniquíes.",
		Reward = 600,
		Offerings = 3,
		ExtraField = "Offerings", -- (refuerzo desde la noche 25: +1 objeto por vuelta)
		OfferingMinDistance = 30, -- los objetos aparecen a esta distancia de los jugadores (o mas)
		PickupHold = 0.5,
		DeliverHold = 2,
		DeliverRadius = 6, -- el pedestal de la tienda
		TransformSeconds = 30, -- un caido se convierte en maniqui si no lo reviven en este tiempo
	},
	Central = {
		DisplayName = "La Central",
		Objective = "Reinicien sus {n} servidores (en plantas distintas) casi a la vez: tendrán que separarse.",
		Reward = 800,
		Servers = 3,
		ExtraField = "Servers", -- (refuerzo desde la noche 25: +1 servidor por vuelta)
		-- No tiene cuerpo: su refuerzo de velocidad es actuar mas a menudo
		FasterFields = { "ActionSeconds" },
		RestartHold = 5, -- mantener E en cada servidor
		SyncSeconds = 30, -- tras reiniciar el primero, tiempo para reiniciar los demas (en equipo)
		SoloSyncSeconds = 120, -- jugando solo
		ServerMinSpacing = 60, -- distancia minima entre servidores
		ActionSeconds = 35, -- cada tanto la Central hace algo (luces, persianas o megafonia)
		LightsOutSeconds = 20,
		ShutterStores = 2,
		ShutterCloseSeconds = 25,
		IntercomSeconds = 60,
		IntercomInterval = { 15, 25 },
		CameraLureSeconds = 8, -- si una camara te ve, los enemigos van a tu posicion
		CameraLureRadius = 90,
	},
}

-- Camaras de seguridad (las usa el Vigilante; solo funcionan las noches en que hay Vigilante)
Config.SecurityCameras = {
	Range = 50,
	HalfAngle = 20, -- grados del cono de vision
	SweepDegrees = 80, -- barrido total de lado a lado
	SweepSeconds = 7,
	DetectSeconds = 0.8, -- tiempo viendote para avisar al Vigilante (x DetectionDelay de la Sombra)
	DisabledSeconds = 20, -- cegada por un destello
}

-- Plantas del mall: por debajo de SplitY es la planta baja (1), por encima la alta (2).
-- (La planta alta esta a 18 studs; sirve para spawns y para la posicion de los jugadores.)
Config.Floors = {
	SplitY = 10,
}

function Config.getFloor(y: number): number
	return if y >= Config.Floors.SplitY then 2 else 1
end

-- Director de aparicion por presupuesto (SpawnDirector). Cada noche:
--   1. Presupuesto = (Base + PerNight * (noche - 1)) x (1 + PerExtraPlayer por jugador extra) x MapScale.
--   2. Se sortea el nivel de cada enemigo con TierOdds (la fila de la noche) y se paga su TierCost.
--      Si un nivel no tiene enemigos disponibles (por UnlockNight o topes) se reparte entre los demas.
--   3. Topes: Tier3Max(noche) de nivel 3 y MaxPerFloor de cada tipo por planta.
--   4. Cada enemigo va a una planta segun cuantos jugadores hay en cada una.
--   5. InitialShare del presupuesto aparece al empezar; el resto, uno cada StaggerSeconds.
--      Los de nivel 3 nunca aparecen al principio.
-- Valores de partida para ajustar jugando.
Config.SpawnDirector = {
	TierCost = { 1, 3, 6 },
	-- Con 3 jugadores: noche 1 = 4, noche 2 = 8, noche 3 = 12, noche 5 = 21 (solo: 3, 6, 9, 15).
	Budget = {
		Base = 1,
		PerNight = 1,
		PerExtraPlayer = 0.2,
		Max = 60,
	},
	-- x2 enemigos (2026-11-25: salian poquisimos, y con las alas nuevas el mapa es mas grande).
	-- CountMultiplier multiplica el presupuesto; CapMultiplier, los topes por planta
	-- (MaxPerFloor) de los niveles 1 y 2, para que el doble quepa. El nivel 3 sigue igual.
	CountMultiplier = 2,
	CapMultiplier = 2,
	-- { desde la noche, { % nivel 1, % nivel 2, % nivel 3 } } (tabla del documento de diseno)
	TierOdds = {
		{ 1, { 85, 15, 0 } },
		{ 3, { 60, 35, 5 } },
		{ 5, { 40, 40, 20 } },
		{ 8, { 25, 45, 30 } },
		{ 11, { 15, 40, 45 } },
	},
	InitialShare = 0.5,
	StaggerSeconds = 25,
	EmptyFloorWeight = 0.5, -- peso de una planta sin jugadores al repartir (para que no quede vacia)
	BossBudgetMultiplier = 0.5, -- las noches de jefe (Fase 9) usan la mitad
}

-- Maximo de enemigos de nivel 3 a la vez.
function Config.getTier3Max(night: number): number
	if Config.Debug.Tier3MaxOverride then
		return Config.Debug.Tier3MaxOverride
	end
	return if night >= 11 then 2 else 1
end

-- Presupuesto de peligro de la noche.
function Config.getDangerBudget(night: number, players: number, multiplier: number?): number
	local b = Config.SpawnDirector.Budget
	local base = b.Base + b.PerNight * math.max(night - 1, 0)
	local playerFactor = 1 + b.PerExtraPlayer * math.max(players - 1, 0)
	local count = Config.SpawnDirector.CountMultiplier or 1
	local budget = math.floor(base * playerFactor * Config.MapScale * count * (multiplier or 1))
	return math.clamp(budget, 1, b.Max)
end

-- % de cada nivel en esta noche ({ n1, n2, n3 }).
function Config.getTierOdds(night: number): { number }
	local odds = Config.SpawnDirector.TierOdds[1][2]
	for _, row in Config.SpawnDirector.TierOdds do
		if night >= row[1] then
			odds = row[2]
		end
	end
	return odds
end

-- Dificultad progresiva: las primeras noches los enemigos van mas lentos, hacen menos dano
-- y te ven desde menos lejos. Suben poco a poco hasta lo normal en la noche RampNights.
Config.Difficulty = {
	RampNights = 8,
	StartSpeed = 0.6, -- noche 1: 60 % de velocidad...
	StartDamage = 0.4, -- ...40 % de dano...
	StartSense = 0.5, -- ...y te ven a la mitad de distancia (45 de 90 studs)
	-- Rebaja de las noches avanzadas (2026-11-30: "baja la dificultad despues de la noche 7
	-- al 75 %"): velocidad y dano x LateScale desde la noche LateFull. Entra poco a poco desde
	-- LateFrom para que ninguna noche sea mas facil que la anterior (5: 94 %, 6: 87,5 %,
	-- 7: 81 %, 8+: 75 %).
	LateScale = 0.75,
	LateFrom = 4, -- (la noche 4 todavia al 100 %)
	LateFull = 8,
}

-- Topes de velocidad de los enemigos (2026-11-30). Sin ellos, noche x horas extra x tareas
-- falladas x Hora de oro se apilaban sin limite y nadie podia escapar.
Config.EnemySpeed = {
	-- Todo junto (noche, horas extra, tareas falladas, Hora de oro) como mucho esto. El
	-- refuerzo de los jefes desde la noche 25 (BossSpeed) y lo propio de cada enemigo (poder
	-- del Apagon, olor del Rastro...) van aparte, pero siguen bajo el techo de abajo.
	MaxMultiplier = 1.5,
	-- Techo de persecucion: ningun enemigo se mueve a mas de esta fraccion de la carrera base
	-- del jugador (Stats.WalkSpeed.Base x Movement.SprintMultiplier = 22.4 -> 21.3), asi que
	-- corriendo siempre se escapa. Salvo los ataques sorpresa (Mover.Uncapped): Maniqui
	-- (solo se mueve sin mirarlo), salto del Eco, carga del Carrito y caida del Ducto (estos
	-- dos no usan el Mover).
	ChaseCapFraction = 0.95,
}

-- nightmare: modo pesadilla (los enemigos te alcanzan corriendo: hay que esconderse)
function Config.getEnemyChaseCap(nightmare: boolean?): number
	local fraction = if nightmare then Config.Nightmare.ChaseCapFraction else Config.EnemySpeed.ChaseCapFraction
	return Config.Stats.WalkSpeed.Base * Config.Movement.SprintMultiplier * fraction
end

-- Modo pesadilla (2026-11-30): el anfitrion lo activa en su sala del lobby si alguien del
-- grupo sobrevivio la noche UnlockNight. La partida lo sabe por GameState.Nightmare.
--   * enemigos SpeedMultiplier / DamageMultiplier mas rapidos y fuertes (tambien su tope
--     MaxMultiplier) y su techo de persecucion sube a ChaseCapFraction de tu carrera
--   * sin revivir pagando (Robux ni fichas); el Medico si revive
--   * mas oscuro: lamparas a LampBrightness y la pantalla GradeBrightness mas oscura
--   * diamantes ganados en la partida x DiamondMultiplier y record aparte (BestNightmare)
Config.Nightmare = {
	-- Para entrar en un cuadro de pesadilla hay que haber sobrevivido esta noche (record)
	UnlockNight = 10,
	-- Cuadros de sala del lobby (atributo PadId) que son SIEMPRE de pesadilla (rojos).
	-- Los demas son siempre de modo normal.
	Pads = { 3, 6 },
	-- false: entre noches no se recupera la vida (los caidos vuelven con
	-- RespawnHealthFraction). true = como en el modo normal.
	HealBetweenNights = false,
	RespawnHealthFraction = 0.2, -- vida con la que reaparece en la siguiente noche quien cayo
	SpeedMultiplier = 1.3,
	DamageMultiplier = 1.6, -- (era 1.3; el usuario pidio mas daño)
	DetectionMultiplier = 1.5, -- te detectan un 50 % mas rapido...
	SenseMultiplier = 1.35, -- ...y te ven desde un 35 % mas lejos
	BudgetNights = 4, -- enemigos de 4 noches mas adelante (la noche 1 con el presupuesto de la 5)
	ChaseCapFraction = 1.05,
	LampBrightness = 0.55,
	GradeBrightness = -0.07,
	DiamondMultiplier = 2,
	-- Musica de espera y mejoras (client/Audio): algo distorsionada (0..1) y mas grave (octava)
	-- (y las campanas del inicio de la noche)
	MusicDistortion = 0.5,
	MusicPitch = 0.88,
}

-- Diamantes ganados en la partida (cada 5 noches, jefes): x2 en modo pesadilla.
function Config.runDiamonds(amount: number, nightmare: boolean): number
	return if nightmare then amount * Config.Nightmare.DiamondMultiplier else amount
end

-- Multiplicador de dificultad por noche (la cantidad la decide el director).
-- SpeedMultiplier sigue subiendo +5 % por noche despues de la rampa.
function Config.getDifficulty(night: number)
	local n = math.max(night - 1, 0)
	local d = Config.Difficulty
	local t = math.clamp(n / math.max(d.RampNights - 1, 1), 0, 1)
	local function ramp(start: number): number
		return start + (1 - start) * t
	end
	local lateT = math.clamp((night - d.LateFrom) / math.max(d.LateFull - d.LateFrom, 1), 0, 1)
	local late = 1 - (1 - d.LateScale) * lateT
	return {
		SpeedMultiplier = math.min(1 + 0.05 * n, 1.6) * ramp(d.StartSpeed) * late,
		DetectionMultiplier = math.min(1 + 0.10 * n, 2.5),
		DamageMultiplier = ramp(d.StartDamage) * late,
		SenseMultiplier = ramp(d.StartSense),
	}
end

----------------------------------------------------------------------
-- Monetizacion (IDs de la web de Roblox; 0 = aun no creado)
----------------------------------------------------------------------
-- Creados el 2026-11-23 (precio inicial: 199 / 149 / 249 R$; se cambia en el Creator Dashboard)
Config.GamePasses = {
	DoubleMoney = 2098534334,
	PremiumFlashlight = 2100340312,
	VIP = 2100244294,
	InfiniteTaser = 2099530964, -- (199) creado el 2026-11-24
	Fumigator = 2098846971, -- (350) creado el 2026-11-24
	Pistol = 2101050207, -- (399) creado el 2026-11-26 (Fase 16)
	Shotgun = 2102083705, -- (599) creado el 2026-11-30
}

-- Lo que se muestra en la tienda del lobby para cada pase (orden = Config.GamePassOrder)
Config.GamePassInfo = {
	DoubleMoney = {
		DisplayName = "x2 Billetes",
		Description = "Cobras el doble cada noche, en todas tus partidas.",
	},
	PremiumFlashlight = {
		DisplayName = "Linterna Premium",
		Description = "Empiezas cada vida con la Linterna Pro, con un haz dorado.",
	},
	VIP = {
		DisplayName = "VIP",
		Description = "50 💎 gratis cada día, ruleta 20% más barata, [VIP] en el chat y nombre dorado.",
	},
	InfiniteTaser = {
		DisplayName = "Taser infinito",
		Description = "El taser que compres en el mall no se gasta nunca. Mismo efecto y enfriamiento.",
	},
	Fumigator = {
		DisplayName = "Fumigador de entidades",
		Description = "Una vez por noche, fumiga a un enemigo de cerca: desaparecen todos los de su tipo durante 60 s. No sirve con jefes.",
	},
	Pistol = {
		DisplayName = "Pistola",
		Description = "Empiezas cada noche con una pistola de 12 balas. Apunta con la mirilla: mata a los enemigos (no a los jefes ni a la Estatua).",
	},
	Shotgun = {
		DisplayName = "Escopeta",
		Description = "Empiezas cada noche con una escopeta de 6 cartuchos. Corto alcance: da a todos en su mirilla circular, con el triple de daño.",
	},
}
Config.GamePassOrder = { "DoubleMoney", "PremiumFlashlight", "VIP", "InfiniteTaser", "Fumigator", "Pistol", "Shotgun" }

-- Vitrina premium del conserje (mall): los pases que se usan en la partida, a la venta
-- dentro del mall (vitrina de la Tienda del conserje, tag PremiumCounter). El cliente
-- (client/PremiumShopUI) muestra cada uno con su modelo 3D (HeldModels: ModelId) y la
-- compra va por RequestBuyPass, como en la tienda del lobby.
Config.PremiumShop = {
	Passes = {
		{ Pass = "Pistol", ModelId = "Pistol" },
		{ Pass = "Shotgun", ModelId = "Shotgun" },
		{ Pass = "Fumigator", ModelId = "Fumigator" },
		{ Pass = "InfiniteTaser", ModelId = "Taser" },
	},
	PromptDistance = 8,
}

-- Fumigador de entidades (pase Fumigator): una vez por noche, rocia al enemigo que tengas
-- delante (cerca) sin moverte ni recibir dano y desaparecen TODOS los de su tipo durante
-- SuppressSeconds; luego vuelven. No sirve con jefes.
Config.Fumigator = {
	Range = 10, -- distancia maxima al enemigo
	HalfAngle = 30, -- grados: tiene que estar delante
	ChannelSeconds = { 2, 4, 8 }, -- segun el nivel del enemigo (1, 2, 3)
	MoveTolerance = 2, -- si te mueves mas de esto, se cancela
	SuppressSeconds = 60, -- segundos sin ningun enemigo del tipo fumigado
	-- No se pueden fumigar: jefes y lo que no tiene cuerpo
	Immune = { Luni = true, Manager = true, Collector = true, Intercom = true },
}

-- Developer Products (se crean en create.roblox.com -> tu experiencia -> Monetization).
-- El precio en Robux se define alli; aqui solo va el ID.
-- Creados el 2026-11-23 (precio inicial en R$ entre parentesis)
Config.DevProducts = {
	Revive = 3735454697, -- (25) revivir (a ti mismo o a un companero)
	ClassSlot = 3735454585, -- (99) +1 slot de clase (hasta Config.Roulette.MaxSlots)
	PremiumSoda = 3735454715, -- (15) soda a eleccion (Config.ChoiceSoda)
	LuckySpin = 3735454677, -- (49) tiro afortunado: garantiza clase Epica o superior (lobby)
	TaserRecharge = 3735754732, -- (15) +10 usos al taser que llevas (mall). Creado el 2026-11-24
	TaserRechargeUses = 10,
	CosmeticSpin = 3735759341, -- (79) un giro de la caja de cosmeticos (lobby). Creado el 2026-11-24
	PermanentReset = 3735927922, -- (99) creado el 2026-11-24. Reinicia las mejoras permanentes y devuelve lo gastado en puntos (lobby)
	DiamondPacks = {
		{ Id = 3735454464, Amount = 100 }, -- (49)
		{ Id = 3735454548, Amount = 550 }, -- (199)
		{ Id = 3735454564, Amount = 1200 }, -- (399)
	},
}

----------------------------------------------------------------------
-- Datos guardados
----------------------------------------------------------------------
Config.Data = {
	StoreName = "PlayerData_v1",
	-- (Sin autoguardado: se guarda al salir, al cerrar el servidor y tras compras, giros y reclamos)
}

-- Solo lo PERMANENTE. Billetes, mejoras y objetos son por partida (RunState / ShopService).
Config.DefaultData = {
	Version = 3,
	Diamonds = 0, -- total de diamantes
	PaidDiamonds = 0, -- cuantos de ellos se compraron con Robux (politica de objetos aleatorios)
	ClassSlots = { Config.DefaultClass }, -- clase en cada slot
	MaxSlots = Config.Roulette.DefaultSlots,
	EquippedSlot = 1,
	-- Slots bloqueados: no se puede girar sobre ellos (evita cambiar la clase sin querer).
	-- Claves en texto ("1".."5"): el DataStore no guarda bien tablas numericas con huecos.
	LockedSlots = {},
	ReviveTokens = 0, -- revivires comprados que no se pudieron usar
	SodaTokens = 0, -- sodas a eleccion compradas que no se pudieron usar
	ProcessedReceipts = {}, -- compras de Robux ya entregadas (evita entregarlas dos veces)
	BestNight = 0,
	Achievements = {}, -- [id] = true: desbloqueado
	ClaimedAchievements = {}, -- [id] = true: ya se cobraron sus diamantes
	VipDailyDay = 0, -- dia (UTC, os.time() // 86400) del ultimo bono diario VIP
	Skins = {}, -- ["<objeto>:<skin>"] = true: skins que tienes (Config.Cosmetics)
	EquippedSkins = {}, -- [objeto] = skin equipada
	PassSkinsGiven = {}, -- [pase] = true: ya se regalo la skin de ese pase (Config.Cosmetics.PassSkins)
	PermanentUpgrades = {}, -- [mejora] = nivel (Config.PermanentUpgrades, puesto MEJORAS)
	UpgradePoints = 0, -- puntos de mejora (del reinicio con Robux); se gastan antes que los diamantes
	ClassMastery = {}, -- [clase] = noches sobrevividas con ella equipada (Config.ClassMastery)
	Locker = {}, -- [objeto] = cantidad guardada en la taquilla del conserje (Config.Locker)
	Bestiary = {}, -- [entidad] = true: ya encontrada (Config.Bestiary)
	TutorialDone = false, -- primera noche guiada terminada o saltada (server/Tutorial)
	OnboardingTracked = false, -- jugador nuevo cuyo embudo de entrada se mide (server/Analytics)
	-- Encargos (server/QuestService): Day/Week = dia y semana UTC de los sorteados;
	-- Daily/Weekly = { { Id, Progress, Claimed } }
	Quests = { Day = 0, Week = 0, Daily = {}, Weekly = {} },
	Notes = {}, -- [nota] = true: notas del antiguo vigilante encontradas (Config.Notes)
	BestNightmare = 0, -- noche record en modo pesadilla (Config.Nightmare, ranking aparte)
	EquippedTitle = "", -- titulo equipado (Config.Titles) o "" sin titulo
	-- Invitar amigos (server/InviteService): InvitedBy = UserId de quien te invito (0 = nadie),
	-- InviteRewarded = ya cobraste por sobrevivir tu primera noche; Invites = amigos tuyos ya
	-- premiados ([UserId] = true) y cuantos (Count)
	InvitedBy = 0,
	InviteRewarded = false,
	Invites = { Count = 0, Rewarded = {} },
	Lifetime = {
		NightsSurvived = 0,
		MissionsCompleted = 0,
		Deaths = 0,
		MoneyEarned = 0,
		DiamondsEarned = 0,
		RunsPlayed = 0,
		BossesDefeated = 0, -- lo suma el sistema de jefes (tabla "Jefes vencidos")
		-- (2026-11-30, para los titulos; los suma NightManager)
		EnemiesKilled = 0,
		Revives = 0, -- compañeros revividos (no cuenta revivirse a uno mismo)
		Hides = 0, -- veces escondido
		Boss_Manager = 0, -- veces que venciste a cada jefe (logros)
		Boss_Luni = 0,
		Boss_Collector = 0,
		Boss_Central = 0,
	},
} :: Types.PlayerData

----------------------------------------------------------------------
-- Tablas de clasificacion (pantallas del fondo de la plaza; LeaderboardService)
----------------------------------------------------------------------
-- Cada tabla es un OrderedDataStore global. Stat = atributo del Player que se sube.
Config.Leaderboards = {
	Top = 5, -- jugadores por pantalla (mas filas no se leen bien desde la plaza)
	RefreshSeconds = 60, -- cada cuanto se releen en el lobby
	Boards = {
		BestNight = {
			Title = "NOCHE RÉCORD",
			Store = "Leaderboard_BestNight_v1",
			Stat = "BestNight",
			Format = "Noche %d",
			Empty = "¡Sé el primero en sobrevivir una noche!",
		},
		BossesDefeated = {
			Title = "JEFES VENCIDOS",
			Store = "Leaderboard_BossesDefeated_v1",
			Stat = "BossesDefeated",
			Format = "%d jefes",
			FormatOne = "%d jefe",
			Empty = "Aún nadie ha vencido a un jefe.",
		},
		-- Modo pesadilla (Config.Nightmare): su propio record. Pantalla de la plaza con el
		-- atributo Board = "BestNightmare".
		BestNightmare = {
			Title = "☠ PESADILLA",
			Store = "Leaderboard_BestNightmare_v1",
			Stat = "BestNightmare",
			Format = "Noche %d",
			Empty = "Nadie ha sobrevivido aún a una pesadilla.",
		},
	},
}

----------------------------------------------------------------------
-- Iluminacion de terror (server/LightService)
----------------------------------------------------------------------
Config.Lighting = {
	-- El mall se va pudriendo: en la noche 1 la luz es la normal (blanca, BaseGrade, sin
	-- tubos que fallen) y va cambiando poco a poco hasta el aspecto de abajo, completo
	-- desde la noche FullFromNight. (Todo lo de abajo se aplica en proporcion.)
	FullFromNight = 7,
	-- Luz enfermiza: las lamparas (tag Light) se tiñen hacia un fluorescente amarillo
	-- verdoso y alumbran menos. TintAmount 0 = como estaban; 1 = del todo.
	LampColor = Color3.fromRGB(215, 230, 160), -- color del tubo (la pieza de neon)
	LightColor = Color3.fromRGB(225, 240, 175), -- color de la luz que da
	TintAmount = 0.55,
	LampBrightness = 0.7, -- multiplica el brillo de cada luz
	-- Postprocesado de pantalla (ColorCorrection "MallGrade"): de BaseGrade (noche 1) a
	-- Grade (FullFromNight): mas contraste, menos color, un toque verdoso
	BaseGrade = {
		Brightness = 0.02,
		Contrast = 0.12,
		Saturation = -0.12,
		Tint = Color3.fromRGB(238, 242, 255),
	},
	Grade = {
		Brightness = -0.02,
		Contrast = 0.22,
		Saturation = -0.3,
		Tint = Color3.fromRGB(232, 245, 222),
	},
	-- Tubos que fallan (solo de noche; en proporcion: en la noche 1 ninguno)
	DeadFraction = 0.07, -- lamparas muertas toda la noche (se eligen al empezar cada noche)
	FlickerEvery = { 3, 8 }, -- segundos entre parpadeos (siempre una lampara cerca de alguien)
	FlickerSeconds = { 0.6, 2.5 }, -- cuanto dura un parpadeo
	FlickerNearPlayers = 70, -- studs: solo parpadean lamparas a esta distancia de un jugador
	FlickerDieChance = 0.15, -- probabilidad de que el tubo se muera al terminar de parpadear
}

----------------------------------------------------------------------
-- Sonido y ambientacion
----------------------------------------------------------------------
-- Todos los audios del juego en un sitio, para cambiarlos facilmente. Son gratuitos de la
-- Creator Store con licencia para cualquier experiencia (APM Music, Pro Sound Effects,
-- DistroKid) o sonidos incluidos en Roblox (rbxasset://sounds/...).
--   Musica: client/Audio (cambia con un fundido segun la fase; el jefe: BossAlert)
--   Ambiente: client/Audio (bucles suaves y sonidos sueltos al azar alrededor)
--   Sfx: sonidos de acciones. El servidor los toca en 3D (SfxService.PlayAt) o solo
--        para un jugador (SfxService.PlayFor -> remote PlaySfx)
--   Enemies: server/EnemySounds (bucle, voz al azar y golpe de cada enemigo)
-- Cada sonido: { Id, Volume, Pitch? }. Volume 0 = apagado.
local function snd(id: string, volume: number, pitch: number?)
	return { Id = id, Volume = volume, Pitch = pitch or 1 }
end

Config.Sounds = {
	FadeSeconds = 2, -- fundido entre pistas de musica
	Music = {
		-- "Dead Mall Dreamz" (DistroKid). Sustituye a "Rooftop Isolation" (135587479626467), que
		-- la moderacion de Roblox rechazo y ya no se oia. Volumen igualado con Preparation (un poco
		-- mas bajo): esta pista suena ~1,6 veces mas fuerte que "Eerie Music Box".
		Lobby = snd("rbxassetid://121398228645785", 0.1),
		Preparation = snd("rbxassetid://139053896078359", 0.18), -- "Eerie Music Box" (APM)
		Night = snd("rbxassetid://138890398994853", 0.35), -- "Horror Cinematic Dark Scary Ambience" (DistroKid)
		LateNight = snd("rbxassetid://102615842265981", 0.35), -- desde LateNightFrom
		GameOver = snd("rbxasset://sounds/HalloweenGhost.wav", 0.8, 0.5), -- golpe, no se repite
	},
	LateNightFrom = 10, -- noche desde la que suena la musica LateNight
	Ambience = {
		-- Bucles 2D suaves (Preparation y Night)
		Hum = snd("rbxassetid://9112823813", 0.08), -- zumbido de fluorescentes
		Interior = snd("rbxassetid://9114872242", 0.12), -- nave grande con eco (solo de noche)
		-- Sueltos 3D al azar a tu alrededor durante la noche
		Random = {
			snd("rbxassetid://9114226496", 0.6), -- goteo con eco
			snd("rbxassetid://9114226523", 0.6),
			snd("rbxassetid://9116549258", 0.7), -- metal crujiendo a lo lejos
			snd("rbxassetid://9116502193", 0.5, 0.8), -- golpe de bidon metalico
			snd("rbxassetid://9120829478", 0.5, 0.8), -- crujido de madera
			snd("rbxassetid://9125712159", 0.25), -- voces de pesadilla (raro, largo)
		},
		RandomEvery = { 7, 18 }, -- segundos entre sueltos (al azar)
		RandomDistance = { 18, 45 }, -- studs a los que suenan
	},
	Sfx = {
		Buy = snd("rbxassetid://91609406292294", 0.6), -- caja registradora
		Use = snd("rbxasset://sounds/button.wav", 0.6), -- usar un objeto (generico)
		Heal = snd("rbxasset://sounds/victory.wav", 0.4, 1.4),
		Battery = snd("rbxasset://sounds/unsheath.wav", 0.6, 1.3), -- pila nueva
		Soda = snd("rbxasset://sounds/snap.wav", 0.8, 0.8), -- lata abierta
		Pickup = snd("rbxassetid://135007011020313", 0.6), -- recoger dinero u objetos
		MissionDone = snd("rbxasset://sounds/electronicpingshort.wav", 0.7, 1.3),
		NightStart = snd("rbxassetid://119445319966378", 0.6), -- campanas
		NightEnd = snd("rbxasset://sounds/victory.wav", 0.6), -- las 6 AM
		Death = snd("rbxasset://sounds/HalloweenGhost.wav", 0.8, 0.7),
		Revive = snd("rbxasset://sounds/victory.wav", 0.5, 0.8),
		Hide = snd("rbxassetid://9119632719", 0.7, 1.2), -- taquilla de metal
		Flash = snd("rbxasset://sounds/flashbulb.wav", 0.9),
		Flare = snd("rbxasset://sounds/Rocket whoosh 01.wav", 0.4, 1.6), -- bengala encendida
		Firecracker = snd("rbxassetid://137000765623636", 1), -- explosion del petardo
		Smoke = snd("rbxassetid://118575157735306", 0.7, 0.8),
		Shove = snd("rbxasset://sounds/swordlunge.wav", 0.8, 0.8), -- porrazo del Guardia
		Taser = snd("rbxassetid://9114238222", 0.8),
		Extinguisher = snd("rbxassetid://118575157735306", 0.8),
		Mop = snd("rbxasset://sounds/swordslash.wav", 0.8, 0.7),
		WetFloorSign = snd("rbxasset://sounds/action_jump_land.mp3", 1, 0.8),
		UV = snd("rbxasset://sounds/clickfast.wav", 0.7),
		TubeFlicker = snd("rbxassetid://9114238222", 0.35, 1.4), -- chispazo de un tubo que falla
		Machete = snd("rbxasset://sounds/swordslash.wav", 0.9, 1.15), -- tajo del machete
		Pistol = snd("rbxassetid://18267120562", 0.8), -- disparo de la pistola ("revolver shot")
		Shotgun = snd("rbxassetid://18267120562", 1, 0.62), -- escopeta: el mismo disparo, mas grave y fuerte
		EnemyHit = snd("rbxassetid://9113980319", 0.5, 1.6), -- un enemigo herido
		EnemyKill = snd("rbxasset://sounds/HalloweenGhost.wav", 0.7, 1.3), -- un enemigo muere
		ClawGrab = snd("rbxassetid://9113980319", 0.9, 0.75), -- La Garra se agarra a alguien
		ClawKill = snd("rbxassetid://9113980319", 1, 0.55), -- La Garra mata (se acabo el minuto)
	},
	-- Evento ¡Escondanse! (client/HideNowFX): sirena durante el aviso y retumbe del barrido
	HideNow = {
		Siren = snd("rbxassetid://9113073796", 0.55), -- "Air Raid Siren Old Fashioned 2" (Pro Sound Effects, 30 s)
		Sweep = snd("rbxassetid://9114344079", 1, 0.8), -- "Energy Presence 7": retumbe que pasa (Pro Sound Effects)
	},
	-- Ruletas de la plaza (client/LobbyRoulettes) y ventana del premio (client/RewardPopup)
	Roulette = {
		-- Clic de cada clavija que pasa por la lengueta: en 3D en la rueda para todos y,
		-- para quien gira, tambien sin distancia (lo oye claro este donde este la camara)
		Tick = snd("rbxasset://sounds/clickfast.wav", 0.55),
		-- Al abrirse la ventana del premio (solo quien gano)
		Win = snd("rbxassetid://96659579913194", 0.7), -- "PathComplete" (comunidad), 1.6 s: tipo logro de Minecraft
		-- (antes: "Everything Works Out - Tag2" de APM, rbxassetid://1848281810)
	},
	-- Bucles 3D de las misiones (suenan en su sitio mientras la tarea esta activa)
	Missions = {
		PhoneRing = snd("rbxassetid://9117303963", 1), -- telefono antiguo sonando (Pro Sound Effects)
		Faucet = snd("rbxassetid://9113368238", 0.5), -- grifo abierto (Pro Sound Effects)
		Arcade = snd("rbxassetid://118038510431692", 0.45), -- "Midnight Arcade" (DistroKid): recreativa en demo
		Projector = snd("rbxassetid://9112890982", 0.4), -- maquina traqueteando (proyector, Pro Sound Effects)
		-- Caldera: maquina grande con zumbido y siseo, en bucle (Pro Sound Effects). El anterior
		-- ("Steam Pipe Hissing Blood", DistroKid) sonaba a guitarra: era musica.
		Steam = snd("rbxassetid://9112839813", 0.5), -- "Oil Refinery Ambience 1"
		PowerTool = snd("rbxassetid://9112761348", 0.6), -- herramientas electricas en la obra (Pro Sound Effects)
		ManagerRadio = snd("rbxassetid://9120457641", 0.8), -- radios del Gerente: voces de walkie con estatica (Pro Sound Effects)
		-- (los timbres con pausas sonaban a telefono: ahora alarmas continuas)
		Alarm = snd("rbxassetid://9113089577", 0.45), -- alarma de 2 tonos rapida y continua (mision Apagar alarma, Pro Sound Effects)
		FireAlarm = snd("rbxassetid://9114373423", 0.55), -- pitidos rapidos continuos (evento Alarma de incendio, Pro Sound Effects)
	},
	-- La Garra (Config.Claw): solo los oye el jugador agarrado (client/ClawFX). Al agarrar
	-- y al matar suenan en 3D para todos: Sfx.ClawGrab y Sfx.ClawKill.
	Claw = {
		Breath = snd("rbxassetid://9112863325", 0.6), -- respiracion gruñida en bucle (Pro Sound Effects)
		Heartbeat = snd("rbxassetid://9043365842", 0.7), -- latido 96 BPM (APM); se acelera al acabarse el tiempo
	},
	-- Enemigos. Loop: suena en bucle (Moving = solo mientras anda). Voice: uno al azar
	-- cada VoiceEvery segundos. Attack: al golpear (Common.playAttack).
	Enemies = {
		Default = { Attack = snd("rbxasset://sounds/swordlunge.wav", 0.7, 0.7) },
		Mannequin = { Loop = snd("rbxassetid://9120829478", 0.5, 1.2), Moving = true, Attack = snd("rbxasset://sounds/swordlunge.wav", 0.7, 0.9) },
		Blackout = { Loop = snd("rbxassetid://9112889082", 0.45) }, -- zumbido electrico
		Cart = { Loop = snd("rbxassetid://9120264358", 0.8), Moving = true },
		Balloon = { Voice = { snd("rbxassetid://9120184209", 0.5, 0.7) }, VoiceEvery = { 8, 16 } },
		Moth = { Loop = snd("rbxassetid://9113978349", 0.5) }, -- aleteo
		Reflection = { Loop = snd("rbxassetid://9125711735", 0.25) }, -- susurros
		Duct = { Attack = snd("rbxassetid://9113980319", 0.9) },
		Cashier = { Voice = { snd("rbxasset://sounds/electronicpingshort.wav", 0.35, 0.6) }, VoiceEvery = { 5, 10 } },
		Tracker = { Voice = { snd("rbxassetid://9113980319", 0.5, 1.3) }, VoiceEvery = { 6, 12 }, Attack = snd("rbxassetid://9113980319", 0.9, 1.1) },
		Statue = { Loop = snd("rbxassetid://9125883538", 0.5, 0.7), Moving = true }, -- piedra arrastrandose
		Hunter = { Voice = { snd("rbxassetid://9113760225", 0.6, 0.8) }, VoiceEvery = { 2, 4 } }, -- cadena del farol
		Watcher = { Voice = { snd("rbxassetid://9119015572", 0.6) }, VoiceEvery = { 4, 9 } }, -- servo de la camara
		Manager = { Voice = { snd("rbxassetid://9113734085", 0.35) }, VoiceEvery = { 10, 20 } }, -- walkie
		Collector = { Loop = snd("rbxassetid://139053896078359", 0.35, 0.9) }, -- caja de musica
		Luni = { Attack = snd("rbxasset://sounds/bass.mp3", 1, 0.6) },
	},
}

return Config
