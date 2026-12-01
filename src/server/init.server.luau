--!strict
-- Punto de entrada del servidor. Arranca los servicios en orden.
--
-- El mismo codigo corre en los dos places (ver shared/Place):
--   * Lobby: plaza (PlazaService), ruleta, slots, compras con Robux y salas (LobbyService).
--     La plaza se modela en Studio (Workspace.Lobby); si no existe, LobbyMapBuilder
--     construye el lobby de prueba.
--   * Mall:  la partida completa + RoomService (registro de la sala).
--
-- IMPORTANTE: DataService va al final. Los demas servicios se suscriben a
-- DataService.ProfileLoaded en su Start(), y tienen que estar conectados
-- antes de que se cargue el primer perfil.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Place = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Place"))

local services: { any }
if Place.IsLobby then
	require(script.LobbyMapBuilder).BuildIfNeeded()
	services = {
		require(script.RunState),
		require(script.PlazaService),
		require(script.PlayerStats),
		require(script.ClassService),
		require(script.CosmeticsService), -- puesto COSMETICOS: caja de skins, compra y equipar
		require(script.RouletteService), -- ruletas fisicas de la plaza (clases y skins)
		require(script.PermanentUpgradeService), -- puesto MEJORAS: mejoras permanentes
		require(script.LockerService), -- puesto TAQUILLA: consumibles para la proxima partida
		require(script.PassService),
		require(script.MonetizationService),
		require(script.LobbyService),
		require(script.PadService), -- cuadros de sala (usa LobbyService)
		require(script.AchievementService), -- reclamar logros y bono diario VIP
		require(script.LeaderboardService), -- pantallas de clasificacion
		require(script.Analytics), -- embudo de entrada (paso 1 al cargar el perfil)
		require(script.QuestService), -- encargos diarios y semanales: panel ENCARGOS
		require(script.TitleService), -- titulos equipables (LOGROS > TITULOS)
		require(script.InviteService), -- invitar amigos: quien entra invitado y premios pendientes
		require(script.DataService),
	}
else
	require(script.MallBuilder).BuildIfNeeded()
	services = {
		require(script.RunState),
		require(script.LightService),
		require(script.FlashlightService),
		require(script.PlayerStats),
		require(script.ClassService),
		require(script.ReviveService),
		require(script.PassService),
		require(script.MonetizationService),
		require(script.DefenseService),
		require(script.WeaponService), -- armas [R] (taser, extintor, cartel, UV, trapeador)
		require(script.ShopService),
		require(script.BackpackService), -- objetos y arma en la mochila nativa de Roblox
		require(script.VendingService),
		require(script.MissionService),
		require(script.EnemyService),
		require(script.FumigatorService), -- pase Fumigador de entidades (1 uso por noche)
		require(script.ClawService), -- La Garra: castiga dejar caducar tareas (Config.Claw)
		require(script.CurseService), -- maldicion del maletin perdido (Config.Curse)
		require(script.EventDirector), -- eventos de la noche (server/Events)
		require(script.BossService), -- jefes cada 5 noches (server/Bosses)
		require(script.BestiaryService), -- entradas del bestiario al toparse con cada entidad
		require(script.RadioHints), -- pistas por radio de las entidades que aun no conoces
		require(script.NightRoles), -- roles de la noche en la victoria (Config.NightRoles)
		require(script.NightManager),
		require(script.RoomService),
		require(script.LeaderboardService), -- sube los records (noche, jefes)
		require(script.Analytics), -- eventos del Creator Dashboard (solo en el juego publicado)
		require(script.Tutorial), -- primera noche guiada para jugadores nuevos (Config.Tutorial)
		require(script.QuestService), -- encargos: avanzan jugando (se reclaman en el lobby)
		require(script.NoteService), -- notas del antiguo vigilante (una pagina por noche)
		require(script.TitleService), -- titulos: etiqueta sobre la cabeza en el mall
		require(script.InviteService), -- invitar amigos: premio al sobrevivir la primera noche
		require(script.DataService),
	}
end

for _, service in services do
	(service :: any).Start()
end

print(string.format("[Server] Sobreviviendo en el Mall: servidor iniciado (%s)", Place.Role))
