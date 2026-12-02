--!strict
-- Strings: textos del juego en cada idioma (plan de traduccion, PLAN_FASES "T0"-"T8").
--
-- Cada clave tiene es (original), en (ingles) y pt (portugues de Brasil). Los datos van
-- entre llaves: "Noche {night}" -> Lang.t("hud.night", { night = 3 }).
-- Si falta un idioma se usa el español. Se usa con shared/Lang (no directamente).
-- Las claves se agrupan por zona: hud.*, night.*, lobby.*, tutorial.*...

return {
	-- Prueba de la T0: fases del HUD y anuncio del comienzo de la noche
	["hud.phase.Waiting"] = { es = "Esperando jugadores", en = "Waiting for players", pt = "Aguardando jogadores" },
	["hud.phase.Preparation"] = { es = "Preparación", en = "Preparation", pt = "Preparação" },
	["hud.phase.Night"] = { es = "Turno nocturno", en = "Night shift", pt = "Turno da noite" },
	["hud.phase.GameOver"] = { es = "Fin del turno", en = "End of shift", pt = "Fim do turno" },
	["hud.upgrades"] = { es = "Mejoras", en = "Upgrades", pt = "Melhorias" },
	["hud.night"] ={ es = "NOCHE {night}", en = "NIGHT {night}", pt = "NOITE {night}" },
	["hud.nightmare"] = { es = "☠ PESADILLA", en = "☠ NIGHTMARE", pt = "☠ PESADELO" },
	["hud.overtime"] = {
		es = "¡HORAS EXTRA!  ·  cumplan la cuota",
		en = "OVERTIME!  ·  meet the quota",
		pt = "HORA EXTRA!  ·  cumpram a meta",
	},
	["night.banner.tag"] = { es = "TURNO NOCTURNO", en = "NIGHT SHIFT", pt = "TURNO DA NOITE" },
	["night.banner.goal"] = {
		es = "Completen {goal} tareas en equipo antes de las 6 AM.",
		en = "Complete {goal} tasks as a team before 6 AM.",
		pt = "Completem {goal} tarefas em equipe antes das 6 AM.",
	},
	["night.banner.survive"] = {
		es = "Sobrevivan hasta las 6 AM.",
		en = "Survive until 6 AM.",
		pt = "Sobrevivam até as 6 AM.",
	},
	["night.start"] = {
		es = "Noche {night}: completen {goal} tareas en equipo antes de las 6 AM.",
		en = "Night {night}: complete {goal} tasks as a team before 6 AM.",
		pt = "Noite {night}: completem {goal} tarefas em equipe antes das 6 AM.",
	},
	["night.overtime"] = {
		es = "Son las 6 AM y falta la cuota: ¡HORAS EXTRA! Las cosas del mall se impacientan.",
		en = "It's 6 AM and the quota isn't met: OVERTIME! The things in the mall are getting impatient.",
		pt = "São 6 AM e a meta não foi cumprida: HORA EXTRA! As coisas do shopping estão ficando impacientes.",
	},
	----------------------------------------------------------------------
	-- T1: botones del lobby
	----------------------------------------------------------------------
	["lobby.btn.shop"] = { es = "TIENDA", en = "SHOP", pt = "LOJA" },
	["lobby.btn.achievements"] = { es = "LOGROS", en = "ACHIEVEMENTS", pt = "CONQUISTAS" },
	["lobby.btn.quests"] = { es = "ENCARGOS", en = "QUESTS", pt = "MISSÕES" },
	["lobby.btn.bestiary"] = { es = "BESTIARIO", en = "BESTIARY", pt = "BESTIÁRIO" },
	["lobby.btn.invite"] = { es = "INVITAR", en = "INVITE", pt = "CONVIDAR" },

	----------------------------------------------------------------------
	-- T1: cuadros de sala (PadUI / PadService)
	----------------------------------------------------------------------
	["pad.create"] = { es = "Crear sala", en = "Create room", pt = "Criar sala" },
	["pad.public"] = { es = "🌐 Pública", en = "🌐 Public", pt = "🌐 Pública" },
	["pad.friends"] = { es = "🔒 Solo amigos", en = "🔒 Friends only", pt = "🔒 Só amigos" },
	["pad.start"] = { es = "INICIAR PARTIDA", en = "START GAME", pt = "INICIAR PARTIDA" },
	["pad.jumpToLeave"] = { es = "Salta para salir de la sala", en = "Jump to leave the room", pt = "Pule para sair da sala" },
	["pad.chooseHint"] = {
		es = "Salta para salir · pública en {s} s",
		en = "Jump to leave · public in {s} s",
		pt = "Pule para sair · pública em {s} s",
	},
	["pad.roomOf"] = {
		es = "Sala de {host}  {icon}{skull}",
		en = "{host}'s room  {icon}{skull}",
		pt = "Sala de {host}  {icon}{skull}",
	},
	["pad.info.traveling"] = {
		es = "{count}/{max} jugadores · ¡viajando al mall!",
		en = "{count}/{max} players · heading to the mall!",
		pt = "{count}/{max} jogadores · indo para o shopping!",
	},
	["pad.info.starts"] = {
		es = "{count}/{max} jugadores · empieza en {s} s",
		en = "{count}/{max} players · starts in {s} s",
		pt = "{count}/{max} jogadores · começa em {s} s",
	},
	["pad.nightmare.off"] = { es = "☠ Pesadilla: no", en = "☠ Nightmare: no", pt = "☠ Pesadelo: não" },
	["pad.nightmare.on"] = { es = "☠ PESADILLA: SÍ", en = "☠ NIGHTMARE: YES", pt = "☠ PESADELO: SIM" },
	["pad.nightmare.locked"] = {
		es = "🔒 Pesadilla (noche {night})",
		en = "🔒 Nightmare (night {night})",
		pt = "🔒 Pesadelo (noite {night})",
	},
	["pad.nightmare.enabled"] = {
		es = "☠ Modo PESADILLA: enemigos más duros, más oscuro y sin revivir pagando. Diamantes x2.",
		en = "☠ NIGHTMARE mode: tougher enemies, darker, and no paid revives. Diamonds x2.",
		pt = "☠ Modo PESADELO: inimigos mais duros, mais escuro e sem reviver pagando. Diamantes x2.",
	},
	["pad.nightmare.disabled"] = { es = "Modo pesadilla desactivado.", en = "Nightmare mode off.", pt = "Modo pesadelo desativado." },
	["pad.created.public"] = {
		es = "Sala pública creada. Salta para salir.",
		en = "Public room created. Jump to leave.",
		pt = "Sala pública criada. Pule para sair.",
	},
	["pad.created.friends"] = {
		es = "Sala solo para amigos creada. Salta para salir.",
		en = "Friends-only room created. Jump to leave.",
		pt = "Sala só para amigos criada. Pule para sair.",
	},
	["pad.created.ok"] = { es = "Sala creada.", en = "Room created.", pt = "Sala criada." },
	["pad.joined"] = {
		es = "Entraste a la sala de {host}. Salta para salir.",
		en = "You joined {host}'s room. Jump to leave.",
		pt = "Você entrou na sala de {host}. Pule para sair.",
	},
	["pad.err.cantChange"] = {
		es = "La sala no se puede cambiar ahora.",
		en = "The room can't be changed right now.",
		pt = "A sala não pode ser alterada agora.",
	},
	["pad.err.nightmareLocked"] = {
		es = "Alguien de la sala tiene que haber sobrevivido la noche {night}.",
		en = "Someone in the room must have survived night {night}.",
		pt = "Alguém da sala precisa ter sobrevivido à noite {night}.",
	},
	["pad.err.cantCreate"] = {
		es = "Ya no puedes crear la sala en este cuadro.",
		en = "You can no longer create a room on this pad.",
		pt = "Você não pode mais criar a sala neste quadrado.",
	},
	["pad.err.leftBeforeCreate"] = {
		es = "Saliste del cuadro antes de crear la sala.",
		en = "You left the pad before the room was created.",
		pt = "Você saiu do quadrado antes de a sala ser criada.",
	},
	["pad.err.cantStart"] = {
		es = "La sala no se puede iniciar ahora.",
		en = "The room can't be started right now.",
		pt = "A sala não pode ser iniciada agora.",
	},
	["pad.err.friendsOnly"] = {
		es = "Esta sala es solo para amigos de {host}.",
		en = "This room is for {host}'s friends only.",
		pt = "Esta sala é só para amigos de {host}.",
	},
	["pad.err.alreadyTraveling"] = {
		es = "Esta sala ya va hacia el mall.",
		en = "This room is already heading to the mall.",
		pt = "Esta sala já está indo para o shopping.",
	},
	["pad.err.stepOnFree"] = {
		es = "Súbete a un cuadro libre para crear una sala.",
		en = "Step on a free pad to create a room.",
		pt = "Suba em um quadrado livre para criar uma sala.",
	},
	["pad.err.wait"] = { es = "Espera un momento.", en = "Wait a moment.", pt = "Aguarde um momento." },
	["pad.err.hostNightmare"] = {
		es = "Solo el anfitrión de la sala puede elegir el modo pesadilla.",
		en = "Only the room host can choose nightmare mode.",
		pt = "Só o anfitrião da sala pode escolher o modo pesadelo.",
	},

	----------------------------------------------------------------------
	-- T1: salas (LobbyService / Rooms)
	----------------------------------------------------------------------
	["room.notIn"] = { es = "No estás en ninguna sala.", en = "You're not in a room.", pt = "Você não está em nenhuma sala." },
	["room.left"] = { es = "Saliste de la sala.", en = "You left the room.", pt = "Você saiu da sala." },
	["room.dataLoading"] = {
		es = "Tus datos aún se están cargando.",
		en = "Your data is still loading.",
		pt = "Seus dados ainda estão carregando.",
	},
	["room.noMallId"] = {
		es = "Falta el ID del place del mall (Config.Places.MallPlaceId).",
		en = "The mall place ID is missing (Config.Places.MallPlaceId).",
		pt = "Falta o ID do place do shopping (Config.Places.MallPlaceId).",
	},
	["room.createFailed"] = {
		es = "No se pudo crear la sala. Inténtalo de nuevo.",
		en = "The room couldn't be created. Try again.",
		pt = "Não foi possível criar a sala. Tente de novo.",
	},
	["room.codeFailed"] = {
		es = "No se pudo generar un código. Inténtalo de nuevo.",
		en = "A code couldn't be generated. Try again.",
		pt = "Não foi possível gerar um código. Tente de novo.",
	},
	["room.serviceDown"] = {
		es = "El servicio de salas no responde. Inténtalo en un momento.",
		en = "The room service isn't responding. Try again in a moment.",
		pt = "O serviço de salas não está respondendo. Tente em instantes.",
	},
	["room.created"] = { es = "Sala creada. Código: {code}", en = "Room created. Code: {code}", pt = "Sala criada. Código: {code}" },
	["room.noTeleportStudio"] = {
		es = "Los teleports no funcionan en Studio. Publica el juego y pruébalo desde Roblox.",
		en = "Teleports don't work in Studio. Publish the game and test it from Roblox.",
		pt = "Teleportes não funcionam no Studio. Publique o jogo e teste pelo Roblox.",
	},
	["room.gone"] = { es = "La sala ya no existe.", en = "The room no longer exists.", pt = "A sala não existe mais." },
	["room.alreadyStarting"] = {
		es = "La partida ya está empezando.",
		en = "The game is already starting.",
		pt = "A partida já está começando.",
	},
	["room.hostOnlyStart"] = {
		es = "Solo el anfitrión puede iniciar la partida.",
		en = "Only the host can start the game.",
		pt = "Só o anfitrião pode iniciar a partida.",
	},
	["room.startFailed"] = {
		es = "No se pudo iniciar. Inténtalo de nuevo.",
		en = "It couldn't be started. Try again.",
		pt = "Não foi possível iniciar. Tente de novo.",
	},
	["room.starting"] = {
		es = "¡Empieza la partida! Viajando al mall...",
		en = "The game is starting! Heading to the mall...",
		pt = "A partida vai começar! Indo para o shopping...",
	},
	["room.alreadyIn"] = { es = "Ya estás en esta sala.", en = "You're already in this room.", pt = "Você já está nesta sala." },
	["room.alreadyStarted"] = {
		es = "La partida de esa sala ya empezó.",
		en = "That room's game has already started.",
		pt = "A partida dessa sala já começou.",
	},
	["room.full"] = { es = "La sala está llena.", en = "The room is full.", pt = "A sala está cheia." },
	["room.joinFailed"] = {
		es = "No se pudo entrar a la sala.",
		en = "You couldn't join the room.",
		pt = "Não foi possível entrar na sala.",
	},
	["room.joined"] = { es = "Entraste a {name}.", en = "You joined {name}.", pt = "Você entrou em {name}." },
	["room.invalid"] = { es = "Sala inválida.", en = "Invalid room.", pt = "Sala inválida." },
	["room.codeLength"] = {
		es = "El código tiene {n} letras o números.",
		en = "The code has {n} letters or numbers.",
		pt = "O código tem {n} letras ou números.",
	},
	["room.noCode"] = {
		es = "No hay ninguna sala con ese código.",
		en = "There's no room with that code.",
		pt = "Não há nenhuma sala com esse código.",
	},
	["room.flooded"] = {
		es = "Demasiados intentos. Espera unos segundos.",
		en = "Too many attempts. Wait a few seconds.",
		pt = "Tentativas demais. Aguarde alguns segundos.",
	},
	["room.unauthorized"] = {
		es = "No tienes permiso para entrar a esa sala.",
		en = "You don't have permission to join that room.",
		pt = "Você não tem permissão para entrar nessa sala.",
	},
	["room.travelFailed"] = {
		es = "No se pudo viajar{detail}",
		en = "The trip failed{detail}",
		pt = "Não foi possível viajar{detail}",
	},

	----------------------------------------------------------------------
	-- T1: primera noche guiada (TutorialUI; los textos de Config.Tutorial son el original en español)
	----------------------------------------------------------------------
	["tutorial.touchKey"] = { es = "(con su botón)", en = "(with its button)", pt = "(com o botão)" },
	["tutorial.skip"] = { es = "Saltar tutorial", en = "Skip tutorial", pt = "Pular tutorial" },
	["tutorial.counter"] = {
		es = "PRIMERA NOCHE  ·  {n}/{total}",
		en = "FIRST NIGHT  ·  {n}/{total}",
		pt = "PRIMEIRA NOITE  ·  {n}/{total}",
	},
	["tutorial.Flashlight.title"] = { es = "Está oscuro", en = "It's dark", pt = "Está escuro" },
	["tutorial.Flashlight.text"] = {
		es = "Enciende la linterna {Flashlight}. Gasta batería: apágala cuando no la necesites.",
		en = "Turn on your flashlight {Flashlight}. It drains the battery: turn it off when you don't need it.",
		pt = "Ligue a lanterna {Flashlight}. Ela gasta bateria: desligue-a quando não precisar.",
	},
	["tutorial.Task.title"] = { es = "Las tareas", en = "Tasks", pt = "As tarefas" },
	["tutorial.Task.text"] = {
		es = "Mira la lista de la derecha y sigue la marca ! de una tarea. Entre todos hay que cumplir la cuota antes de las 6 AM.",
		en = "Check the list on the right and follow the ! marker of a task. Together you must meet the quota before 6 AM.",
		pt = "Olhe a lista à direita e siga a marca ! de uma tarefa. Todos juntos precisam cumprir a meta antes das 6 AM.",
	},
	["tutorial.Hide.title"] = { es = "Si algo te persigue", en = "If something chases you", pt = "Se algo te perseguir" },
	["tutorial.Hide.text"] = {
		es = "Corre {Sprint} y escóndete: al acercarte a un escondite sale la opción «Esconderse». Si no te vieron entrar, no te encuentran.",
		en = "Run {Sprint} and hide: near a hiding spot the «Hide» option appears. If they didn't see you go in, they won't find you.",
		pt = "Corra {Sprint} e esconda-se: perto de um esconderijo aparece a opção «Esconder-se». Se não viram você entrar, não te encontram.",
	},
	["tutorial.Flash.title"] = { es = "El destello", en = "The flash", pt = "O clarão" },
	["tutorial.Flash.text"] = {
		es = "Si te alcanzan, el destello {Flash} aturde a los que estén cerca. Luego tarda en recargarse.",
		en = "If they catch you, the flash {Flash} stuns anything nearby. Then it takes a while to recharge.",
		pt = "Se te alcançarem, o clarão {Flash} atordoa quem estiver perto. Depois demora para recarregar.",
	},
	["tutorial.Done.title"] = { es = "¡Ya sabes lo básico!", en = "You know the basics!", pt = "Você já sabe o básico!" },
	["tutorial.Done.text"] = {
		es = "Cumplan la cuota y sobrevivan hasta las 6 AM. Entre noches mejoren su equipo. ¡Suerte!",
		en = "Meet the quota and survive until 6 AM. Upgrade your gear between nights. Good luck!",
		pt = "Cumpram a meta e sobrevivam até as 6 AM. Entre as noites, melhorem o equipamento. Boa sorte!",
	},

	----------------------------------------------------------------------
	-- T1: HUD del mall
	----------------------------------------------------------------------
	["hud.floor.1"] = { es = "planta baja", en = "ground floor", pt = "andar térreo" },
	["hud.floor.2"] = { es = "planta alta", en = "upper floor", pt = "andar superior" },
	["hud.bar.health"] = { es = "VIDA", en = "HEALTH", pt = "VIDA" },
	["hud.bar.stamina"] = { es = "ESTAMINA", en = "STAMINA", pt = "ENERGIA" },
	["hud.bar.exhausted"] = { es = "AGOTADO", en = "EXHAUSTED", pt = "EXAUSTO" },
	["hud.bar.battery"] = { es = "BATERÍA", en = "BATTERY", pt = "BATERIA" },
	["hud.tasks"] = { es = "TAREAS", en = "TASKS", pt = "TAREFAS" },
	["hud.teamTasks"] = {
		es = 'TAREAS DEL EQUIPO  <font color="#FFC850">{done}/{goal}</font>',
		en = 'TEAM TASKS  <font color="#FFC850">{done}/{goal}</font>',
		pt = 'TAREFAS DA EQUIPE  <font color="#FFC850">{done}/{goal}</font>',
	},
	["hud.eventPrefix"] = { es = "★ EVENTO · ", en = "★ EVENT · ", pt = "★ EVENTO · " },
	["hud.noPay"] = { es = "sin pago", en = "unpaid", pt = "sem pagamento" },
	["hud.bossDefeated"] = { es = "✓ {name} VENCIDO", en = "✓ {name} DEFEATED", pt = "✓ {name} DERROTADO" },
	["hud.dead.title"] = { es = "HAS CAÍDO", en = "YOU FELL", pt = "VOCÊ CAIU" },
	["hud.dead.wipe"] = {
		es = "Todo el equipo cayó. {s} s para revivir.",
		en = "The whole team fell. {s} s to revive.",
		pt = "Toda a equipe caiu. {s} s para reviver.",
	},
	["hud.dead.nightmare"] = {
		es = "☠ Pesadilla: solo un Médico puede revivirte. Si no, volverás en la próxima noche.",
		en = "☠ Nightmare: only a Medic can revive you. Otherwise you'll be back next night.",
		pt = "☠ Pesadelo: só um Médico pode te reviver. Senão, você volta na próxima noite.",
	},
	["hud.dead.medic"] = {
		es = "Un Médico puede revivirte gratis, o con Robux. Si no, volverás en la próxima noche.",
		en = "A Medic can revive you for free, or you can use Robux. Otherwise you'll be back next night.",
		pt = "Um Médico pode te reviver de graça, ou com Robux. Senão, você volta na próxima noite.",
	},
	["hud.revive.robux"] = { es = "Revivir (Robux)", en = "Revive (Robux)", pt = "Reviver (Robux)" },
	["hud.revive.token"] = {
		es = "Revivir (ficha, tienes {n})",
		en = "Revive (token, you have {n})",
		pt = "Reviver (ficha, você tem {n})",
	},
	["hud.revive.spectate"] = {
		es = "No revivir · ver a un compañero",
		en = "Don't revive · watch a teammate",
		pt = "Não reviver · ver um colega",
	},
	["hud.results.gameOver"] = { es = "FIN DEL TURNO", en = "END OF SHIFT", pt = "FIM DO TURNO" },
	["hud.results.fell"] = { es = "CAÍSTE EN LA NOCHE {night}", en = "YOU FELL ON NIGHT {night}", pt = "VOCÊ CAIU NA NOITE {night}" },
	["hud.results.teamFell"] = {
		es = "Todo el equipo cayó en la noche {night}.",
		en = "The whole team fell on night {night}.",
		pt = "Toda a equipe caiu na noite {night}.",
	},
	["hud.results.tasks"] = {
		es = "Tareas completadas: <b>{done}/{goal}</b>",
		en = "Tasks completed: <b>{done}/{goal}</b>",
		pt = "Tarefas concluídas: <b>{done}/{goal}</b>",
	},
	["hud.results.noPay"] = { es = "Sin pago esta noche.", en = "No pay tonight.", pt = "Sem pagamento esta noite." },
	["hud.results.backToLobby"] = {
		es = "Volviendo al lobby en breve...",
		en = "Returning to the lobby shortly...",
		pt = "Voltando ao lobby em breve...",
	},
	["hud.results.nextNight"] = {
		es = "Volverás en la próxima noche.",
		en = "You'll be back next night.",
		pt = "Você volta na próxima noite.",
	},
	["hud.weapon.uvOn"] = { es = "UV encendida", en = "UV on", pt = "UV ligada" },
	["hud.weapon.uvOff"] = { es = "UV apagada", en = "UV off", pt = "UV desligada" },
	["hud.weapon.uses"] = { es = "{n} usos", en = "{n} uses", pt = "{n} usos" },
	["hud.weapon.ready"] = { es = "lista", en = "ready", pt = "pronta" },
	["hud.sodas"] = { es = "Sodas: ", en = "Sodas: ", pt = "Refris: " },
	["hud.zone.noLight"] = { es = "SIN LUZ", en = "NO LIGHT", pt = "SEM LUZ" },
	["hud.zone.noLightService"] = {
		es = "SIN LUZ: enciende la linterna",
		en = "NO LIGHT: turn on your flashlight",
		pt = "SEM LUZ: ligue a lanterna",
	},
	["hud.fumigating"] = {
		es = '<font color="#8CFF8C">FUMIGANDO {s}s · no te muevas</font>',
		en = '<font color="#8CFF8C">FUMIGATING {s}s · don\'t move</font>',
		pt = '<font color="#8CFF8C">FUMIGANDO {s}s · não se mexa</font>',
	},
	["hud.protected"] = {
		es = '<font color="#8CD2FF">PROTEGIDO {s}s</font>',
		en = '<font color="#8CD2FF">PROTECTED {s}s</font>',
		pt = '<font color="#8CD2FF">PROTEGIDO {s}s</font>',
	},
	["hud.scent"] = { es = "OLOR A DERRAME {s}s", en = "SPILL SCENT {s}s", pt = "CHEIRO DE DERRAMAMENTO {s}s" },

	----------------------------------------------------------------------
	-- T1: victoria, espectador y jefe vencido
	----------------------------------------------------------------------
	["victory.title"] = { es = "¡SOBREVIVISTE!", en = "YOU SURVIVED!", pt = "VOCÊ SOBREVIVEU!" },
	["victory.night"] = { es = "NOCHE {night} SUPERADA", en = "NIGHT {night} CLEARED", pt = "NOITE {night} SUPERADA" },
	["victory.base"] = { es = "Pago base  <b>{v}</b>", en = "Base pay  <b>{v}</b>", pt = "Pagamento base  <b>{v}</b>" },
	["victory.missions"] = {
		es = 'Tareas  <b>{v}</b>  <font color="#9696A0">(tu parte de {pool} entre {n})</font>',
		en = 'Tasks  <b>{v}</b>  <font color="#9696A0">(your share of {pool} among {n})</font>',
		pt = 'Tarefas  <b>{v}</b>  <font color="#9696A0">(sua parte de {pool} entre {n})</font>',
	},
	["victory.survival"] = {
		es = "Noche completada  <b>{v}</b>",
		en = "Night completed  <b>{v}</b>",
		pt = "Noite concluída  <b>{v}</b>",
	},
	["victory.classBonus"] = { es = "Bonus de clase  <b>{v}</b>", en = "Class bonus  <b>{v}</b>", pt = "Bônus de classe  <b>{v}</b>" },
	["victory.passBonus"] = {
		es = '<font color="#FFC850">Pase x2 Billetes  <b>{v}</b></font>',
		en = '<font color="#FFC850">x2 Bills pass  <b>{v}</b></font>',
		pt = '<font color="#FFC850">Passe x2 Notas  <b>{v}</b></font>',
	},
	["victory.roleBonus"] = {
		es = '<font color="#FFC850">Tus roles  <b>{v}</b></font>',
		en = '<font color="#FFC850">Your roles  <b>{v}</b></font>',
		pt = '<font color="#FFC850">Seus papéis  <b>{v}</b></font>',
	},
	["victory.rolesHeader"] = {
		es = '<font color="#9696A0">— Roles de la noche —</font>',
		en = '<font color="#9696A0">— Night roles —</font>',
		pt = '<font color="#9696A0">— Papéis da noite —</font>',
	},
	["spectate.watching"] = { es = "Viendo a {name}", en = "Watching {name}", pt = "Assistindo {name}" },
	["spectate.back"] = { es = "Volver", en = "Back", pt = "Voltar" },
	["boss.defeated"] = { es = "JEFE VENCIDO", en = "BOSS DEFEATED", pt = "CHEFE DERROTADO" },
	["boss.defeatedHint"] = {
		es = "Completen las tareas para terminar el turno.",
		en = "Complete the tasks to finish the shift.",
		pt = "Completem as tarefas para terminar o turno.",
	},

	----------------------------------------------------------------------
	-- T1: habilidades y escondites (Defense)
	----------------------------------------------------------------------
	["defense.flash"] = { es = "Destello", en = "Flash", pt = "Clarão" },
	["defense.shove"] = { es = "Porrazo", en = "Shove", pt = "Empurrão" },
	["defense.noBattery"] = { es = "sin batería", en = "no battery", pt = "sem bateria" },
	["defense.ready"] = { es = "listo", en = "ready", pt = "pronto" },
	["defense.tapExit"] = { es = "toca Salir", en = "tap Exit", pt = "toque em Sair" },
	["defense.toExit"] = { es = "para salir", en = "to exit", pt = "para sair" },
	["defense.hidden"] = {
		es = "Escondido  ·  {exit}  ·  aire: {s}s",
		en = "Hiding  ·  {exit}  ·  air: {s}s",
		pt = "Escondido  ·  {exit}  ·  ar: {s}s",
	},
	["defense.exit"] = { es = "Salir", en = "Exit", pt = "Sair" },
	["defense.hide"] = { es = "Esconderse", en = "Hide", pt = "Esconder-se" },

	----------------------------------------------------------------------
	-- T1: avisos del ciclo de la noche (NightManager) y de revivir (ReviveService)
	----------------------------------------------------------------------
	["night.fell"] = { es = "{name} ha caído.", en = "{name} has fallen.", pt = "{name} caiu." },
	["night.prep"] = {
		es = "La noche {night} empieza en {s} segundos. Prepárense.",
		en = "Night {night} starts in {s} seconds. Get ready.",
		pt = "A noite {night} começa em {s} segundos. Preparem-se.",
	},
	["night.oneBoss"] = { es = "¡JEFE!", en = "BOSS!", pt = "CHEFE!" },
	["night.twoBosses"] = { es = "¡DOS JEFES!", en = "TWO BOSSES!", pt = "DOIS CHEFES!" },
	["night.bossStart"] = {
		es = "¡Noche {night}: {title} {name}. {objective} Y completen {goal} tareas.",
		en = "Night {night}: {title} {name}. {objective} And complete {goal} tasks.",
		pt = "Noite {night}: {title} {name}. {objective} E completem {goal} tarefas.",
	},
	["night.wipeGrace"] = {
		es = "Todo el equipo cayó. {s} segundos para revivir...",
		en = "The whole team fell. {s} seconds to revive...",
		pt = "Toda a equipe caiu. {s} segundos para reviver...",
	},
	["night.testMode"] = {
		es = "Modo prueba: el anfitrión inicia la partida.",
		en = "Test mode: the host starts the game.",
		pt = "Modo de teste: o anfitrião inicia a partida.",
	},
	["night.teamFell"] = {
		es = "Todo el equipo ha caído en la noche {night}.",
		en = "The whole team has fallen on night {night}.",
		pt = "Toda a equipe caiu na noite {night}.",
	},
	["night.complete"] = {
		es = "Son las 6 AM. ¡El equipo completó la noche {night}!",
		en = "It's 6 AM. The team completed night {night}!",
		pt = "São 6 AM. A equipe completou a noite {night}!",
	},
	["night.inProgress"] = {
		es = "Partida en curso. Entrarás en la próxima noche.",
		en = "Game in progress. You'll join next night.",
		pt = "Partida em andamento. Você entra na próxima noite.",
	},
	["night.hostOnly"] = {
		es = "Solo el anfitrión ({host}) puede iniciar la partida.",
		en = "Only the host ({host}) can start the game.",
		pt = "Só o anfitrião ({host}) pode iniciar a partida.",
	},
	["night.started"] = { es = "{name} inició la partida.", en = "{name} started the game.", pt = "{name} iniciou a partida." },
	["revive.protected"] = {
		es = "Los enemigos te ignoran durante {s} s.",
		en = "Enemies ignore you for {s} s.",
		pt = "Os inimigos te ignoram por {s} s.",
	},
	["revive.self"] = { es = "{name} volvió a la vida", en = "{name} came back to life", pt = "{name} voltou à vida" },
	["revive.other"] = { es = "{by} revivió a {name}", en = "{by} revived {name}", pt = "{by} reviveu {name}" },
	["revive.nightmare"] = {
		es = "☠ En modo pesadilla no se puede revivir pagando. Solo un Médico puede revivir.",
		en = "☠ In nightmare mode you can't pay to revive. Only a Medic can revive.",
		pt = "☠ No modo pesadelo não dá para reviver pagando. Só um Médico pode reviver.",
	},
	["revive.notConfigured"] = {
		es = "Revivir con Robux aún no está configurado (falta el ID del producto).",
		en = "Reviving with Robux isn't set up yet (the product ID is missing).",
		pt = "Reviver com Robux ainda não está configurado (falta o ID do produto).",
	},
	["revive.tokenSaved"] = {
		es = "No había nadie que revivir: te guardamos una ficha de revivir.",
		en = "There was nobody to revive: we saved a revive token for you.",
		pt = "Não havia ninguém para reviver: guardamos uma ficha de reviver para você.",
	},
}
