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
	----------------------------------------------------------------------
	-- T2 (1): servicios sueltos de server
	----------------------------------------------------------------------
	["ach.where.lobby"] = { es = "en LOGROS", en = "in ACHIEVEMENTS", pt = "em CONQUISTAS" },
	["ach.where.mall"] = { es = "en el lobby (LOGROS)", en = "in the lobby (ACHIEVEMENTS)", pt = "no lobby (CONQUISTAS)" },
	["ach.unlocked"] = {
		es = "¡Logro: {name}! Reclama tus diamantes {where}.",
		en = "Achievement: {name}! Claim your diamonds {where}.",
		pt = "Conquista: {name}! Resgate seus diamantes {where}.",
	},
	["bestiary.new"] = {
		es = "📖 Nueva entrada en el bestiario: {name} (léela en el lobby).",
		en = "📖 New bestiary entry: {name} (read it in the lobby).",
		pt = "📖 Nova entrada no bestiário: {name} (leia no lobby).",
	},
	["boss.repeat"] = { es = "Jefe repetido: +{n} diamantes.", en = "Repeat boss: +{n} diamonds.", pt = "Chefe repetido: +{n} diamantes." },
	["boss.first"] = {
		es = "¡Primera vez! Reclama el logro \"{name}\" en el lobby (+{n} diamantes).",
		en = "First time! Claim the \"{name}\" achievement in the lobby (+{n} diamonds).",
		pt = "Primeira vez! Resgate a conquista \"{name}\" no lobby (+{n} diamantes).",
	},
	["boss.beaten"] = {
		es = "¡Vencieron a {name}! +{v} para cada uno.",
		en = "You defeated {name}! +{v} each.",
		pt = "Vocês derrotaram {name}! +{v} para cada um.",
	},
	["boss.nightDone"] = {
		es = "¡Noche {night} superada! +{n} diamantes.",
		en = "Night {night} cleared! +{n} diamonds.",
		pt = "Noite {night} superada! +{n} diamantes.",
	},
	["class.mastery"] = {
		es = "¡Maestría de {name}: nivel {level}! Su bonificación mejora.",
		en = "{name} mastery: level {level}! Its bonus improves.",
		pt = "Maestria de {name}: nível {level}! O bônus melhora.",
	},
	["class.nights"] = {
		es = "¡{nights} noches sobrevividas! +{n} diamantes{x2}",
		en = "{nights} nights survived! +{n} diamonds{x2}",
		pt = "{nights} noites sobrevividas! +{n} diamantes{x2}",
	},
	["claw.released"] = { es = "La Garra soltó a {name}.", en = "The Claw let {name} go.", pt = "A Garra soltou {name}." },
	["claw.releasedQuota"] = {
		es = "La Garra te soltó: ya no quedan tareas.",
		en = "The Claw let you go: no tasks are left.",
		pt = "A Garra te soltou: não restam tarefas.",
	},
	["claw.tookAway"] = { es = "La Garra se llevó a {name}.", en = "The Claw took {name} away.", pt = "A Garra levou {name}." },
	["claw.grabbedYou"] = {
		es = "¡La Garra te atrapó! Completa {n} tareas tú mismo en {s} segundos o te llevará.",
		en = "The Claw grabbed you! Complete {n} tasks yourself within {s} seconds or it will take you.",
		pt = "A Garra te pegou! Complete {n} tarefas você mesmo em {s} segundos ou ela te levará.",
	},
	["claw.grabbedOther"] = {
		es = "La Garra atrapó a {name}: tiene {s} s para completar {n} tareas. ¡Cúbrele!",
		en = "The Claw grabbed {name}: they have {s} s to complete {n} tasks. Cover for them!",
		pt = "A Garra pegou {name}: tem {s} s para completar {n} tarefas. Cubram essa pessoa!",
	},
	["defense.flashNeeds"] = {
		es = "El destello necesita {n} de batería.",
		en = "The flash needs {n} battery.",
		pt = "O clarão precisa de {n} de bateria.",
	},
	["defense.shoveMiss"] = { es = "El porrazo no alcanzó a nadie.", en = "The shove hit nobody.", pt = "O empurrão não acertou ninguém." },
	["defense.hideWait"] = {
		es = "Espera un momento antes de volver a esconderte.",
		en = "Wait a moment before hiding again.",
		pt = "Aguarde um momento antes de se esconder de novo.",
	},
	["defense.spotTaken"] = { es = "Ya hay alguien escondido ahí.", en = "Someone is already hiding there.", pt = "Já há alguém escondido ali." },
	["defense.found"] = { es = "¡Te encontraron!", en = "They found you!", pt = "Te encontraram!" },
	["defense.noAir"] = {
		es = "Te falta el aire: sales del escondite.",
		en = "You're out of air: you leave the hiding spot.",
		pt = "Falta ar: você sai do esconderijo.",
	},
	["enemy.killed"] = {
		es = "Mataste a {name}: +{v} billetes para el equipo. Volverá en {s} s.",
		en = "You killed {name}: +{v} bills for the team. It will return in {s} s.",
		pt = "Você matou {name}: +{v} notas para a equipe. Volta em {s} s.",
	},
	["event.where"] = { es = " ({floor})", en = " ({floor})", pt = " ({floor})" },
	["event.announce"] = {
		es = "EVENTO: {name}{where}. {desc}",
		en = "EVENT: {name}{where}. {desc}",
		pt = "EVENTO: {name}{where}. {desc}",
	},
	["fumigator.used"] = { es = "El fumigador ya se usó esta noche.", en = "The fumigator was already used tonight.", pt = "O fumigador já foi usado esta noite." },
	["fumigator.getCloser"] = {
		es = "Acércate a un enemigo (a {n} studs) y apúntale.",
		en = "Get close to an enemy (within {n} studs) and aim at it.",
		pt = "Aproxime-se de um inimigo (a {n} studs) e mire nele.",
	},
	["fumigator.spraying"] = {
		es = "Fumigando a {name}: no te muevas ({s} s).",
		en = "Fumigating {name}: don't move ({s} s).",
		pt = "Fumigando {name}: não se mexa ({s} s).",
	},
	["fumigator.cancel"] = { es = "Fumigación cancelada.", en = "Fumigation cancelled.", pt = "Fumigação cancelada." },
	["fumigator.cancelHit"] = {
		es = "¡Te golpearon! Fumigación cancelada.",
		en = "You were hit! Fumigation cancelled.",
		pt = "Você foi atingido! Fumigação cancelada.",
	},
	["fumigator.cancelMoved"] = {
		es = "Te moviste: fumigación cancelada.",
		en = "You moved: fumigation cancelled.",
		pt = "Você se mexeu: fumigação cancelada.",
	},
	["fumigator.cancelFar"] = {
		es = "El enemigo se alejó: fumigación cancelada.",
		en = "The enemy moved away: fumigation cancelled.",
		pt = "O inimigo se afastou: fumigação cancelada.",
	},
	["fumigator.retry"] = {
		es = "{reason} Puedes volver a intentarlo.",
		en = "{reason} You can try again.",
		pt = "{reason} Você pode tentar de novo.",
	},
	["fumigator.done"] = {
		es = "{by} fumigó a {name}: desaparecen todos durante {s} s.",
		en = "{by} fumigated {name}: they all disappear for {s} s.",
		pt = "{by} fumigou {name}: todos somem por {s} s.",
	},
	["fumigator.over"] = {
		es = "Se acabó la fumigación: {name} vuelve.",
		en = "The fumigation is over: {name} is back.",
		pt = "A fumigação acabou: {name} voltou.",
	},
	["invite.yourFriend"] = { es = "Tu amigo", en = "Your friend", pt = "Seu amigo" },
	["invite.friendSurvived"] = {
		es = "👥 {name} sobrevivió su primera noche: +{n} 💎 por invitarle ({count}/{max}).",
		en = "👥 {name} survived their first night: +{n} 💎 for inviting them ({count}/{max}).",
		pt = "👥 {name} sobreviveu à primeira noite: +{n} 💎 por convidar ({count}/{max}).",
	},
	["invite.firstNight"] = {
		es = "👥 ¡Primera noche superada! +{n} 💎 por venir invitado por un amigo.",
		en = "👥 First night cleared! +{n} 💎 for joining through a friend's invite.",
		pt = "👥 Primeira noite superada! +{n} 💎 por vir convidado por um amigo.",
	},
	["invite.invitedHint"] = {
		es = "👥 Vienes invitado por un amigo: si sobrevives tu primera noche, los dos ganan {n} 💎.",
		en = "👥 You were invited by a friend: if you survive your first night, you both get {n} 💎.",
		pt = "👥 Você veio convidado por um amigo: se sobreviver à primeira noite, os dois ganham {n} 💎.",
	},
	["locker.from"] = { es = "De tu taquilla: {items}", en = "From your locker: {items}", pt = "Do seu armário: {items}" },
	-- Elementos de listas que el servidor manda sin unir (Lang traduce cada uno)
	["locker.item"] = { es = "{item} (quedan {n})", en = "{item} ({n} left)", pt = "{item} (restam {n})" },
	["upgrades.cash"] = { es = "+{n} billetes", en = "+{n} bills", pt = "+{n} notas" },
	["supplies.item"] = { es = "{item} x{n}", en = "{item} x{n}", pt = "{item} x{n}" },
	["data.loadFailed"] = {
		es = "No pudimos cargar tus datos. Vuelve a entrar en un momento.",
		en = "We couldn't load your data. Please rejoin in a moment.",
		pt = "Não conseguimos carregar seus dados. Entre de novo daqui a pouco.",
	},
	["ach.best"] = { es = "Tu mejor: {rarity}", en = "Your best: {rarity}", pt = "Seu melhor: {rarity}" },
	----------------------------------------------------------------------
	-- T2 (2): misiones, tienda, notas, pases, mejoras, encargos, radio, salas
	----------------------------------------------------------------------
	["mission.completed"] = {
		es = "{name} completó: {mission} (+{v} para el equipo)  ·  {done}/{goal}",
		en = "{name} completed: {mission} (+{v} for the team)  ·  {done}/{goal}",
		pt = "{name} completou: {mission} (+{v} para a equipe)  ·  {done}/{goal}",
	},
	["mission.solved"] = { es = "{name} resolvió: {mission}", en = "{name} solved: {mission}", pt = "{name} resolveu: {mission}" },
	["mission.fail"] = { es = "Tarea fallida: {mission}. {speed}", en = "Task failed: {mission}. {speed}", pt = "Tarefa falhada: {mission}. {speed}" },
	["mission.fail.extra"] = { es = "{text} {extra}", en = "{text} {extra}", pt = "{text} {extra}" },
	["mission.fail.capped"] = {
		es = "Los enemigos van un {added} % más rápido y ya están a su velocidad máxima (total esta noche: +{total} %).",
		en = "Enemies are {added}% faster and have reached their top speed (total tonight: +{total}%).",
		pt = "Os inimigos estão {added}% mais rápidos e já estão na velocidade máxima (total esta noite: +{total}%).",
	},
	["mission.fail.faster"] = {
		es = "Los enemigos van un {added} % más rápido (total esta noche: +{total} %).",
		en = "Enemies are {added}% faster (total tonight: +{total}%).",
		pt = "Os inimigos estão {added}% mais rápidos (total esta noite: +{total}%).",
	},
	["mission.fail.maxed"] = {
		es = "Los enemigos ya van a su velocidad máxima.",
		en = "Enemies are already at their top speed.",
		pt = "Os inimigos já estão na velocidade máxima.",
	},
	["mission.fail.impatient"] = { es = "Los enemigos se impacientan.", en = "The enemies are getting impatient.", pt = "Os inimigos estão ficando impacientes." },

	["shop.slotsAlreadyAll"] = {
		es = "Ya tenías todos los slots: recibiste diamantes a cambio.",
		en = "You already had all the slots: you got diamonds instead.",
		pt = "Você já tinha todos os slots: recebeu diamantes em troca.",
	},
	["shop.newSlot"] = { es = "¡Nuevo slot de clase! Ahora tienes {n}.", en = "New class slot! You now have {n}.", pt = "Novo slot de classe! Agora você tem {n}." },
	["shop.diamondsGained"] = { es = "+{n} diamantes", en = "+{n} diamonds", pt = "+{n} diamantes" },
	["shop.maxSlots"] = { es = "Ya tienes el máximo de slots.", en = "You already have the maximum slots.", pt = "Você já tem o máximo de slots." },
	["shop.noDiamondsSale"] = {
		es = "En tu país los diamantes no están a la venta (solo se ganan jugando).",
		en = "Diamonds aren't for sale in your country (they can only be earned by playing).",
		pt = "No seu país os diamantes não estão à venda (só se ganham jogando).",
	},
	["shop.noLucky"] = {
		es = "En tu país el tiro afortunado no está disponible.",
		en = "The lucky spin isn't available in your country.",
		pt = "A rodada da sorte não está disponível no seu país.",
	},
	["shop.noRobuxSpin"] = {
		es = "En tu país el giro con Robux no está disponible: gira con diamantes ganados jugando.",
		en = "Spinning with Robux isn't available in your country: spin with diamonds earned by playing.",
		pt = "Girar com Robux não está disponível no seu país: gire com diamantes ganhos jogando.",
	},
	["shop.noUpgradesToReset"] = {
		es = "No tienes mejoras permanentes que reiniciar.",
		en = "You have no permanent upgrades to reset.",
		pt = "Você não tem melhorias permanentes para reiniciar.",
	},
	["shop.needTaser"] = {
		es = "Necesitas llevar un taser para recargarlo.",
		en = "You need to be carrying a taser to recharge it.",
		pt = "Você precisa estar com um taser para recarregá-lo.",
	},
	["shop.taserInfinite"] = {
		es = "Tu taser es infinito: no necesita recarga.",
		en = "Your taser is infinite: it doesn't need a recharge.",
		pt = "Seu taser é infinito: não precisa de recarga.",
	},
	["shop.productNotConfigured"] = {
		es = "Este producto aún no está configurado (falta su ID en Config.DevProducts).",
		en = "This product isn't set up yet (its ID is missing in Config.DevProducts).",
		pt = "Este produto ainda não está configurado (falta o ID em Config.DevProducts).",
	},

	["note.secret"] = {
		es = "📜 Esta página no es del vigilante... Nuevo título: «Vida tranquila».",
		en = "📜 This page isn't from the night guard... New title: «Quiet Life».",
		pt = "📜 Esta página não é do vigia... Novo título: «Vida tranquila».",
	},
	["note.found"] = {
		es = "📜 Encontraste una página vieja ({found}/{total}). Puedes releerla en el lobby: BESTIARIO > NOTAS.",
		en = "📜 You found an old page ({found}/{total}). You can reread it in the lobby: BESTIARY > NOTES.",
		pt = "📜 Você encontrou uma página velha ({found}/{total}). Pode relê-la no lobby: BESTIÁRIO > NOTAS.",
	},
	["pass.gift"] = {
		es = "¡Regalo del pase! Skin {item} · {skin} ({rarity}), ya equipada.",
		en = "Pass gift! {item} skin · {skin} ({rarity}), already equipped.",
		pt = "Presente do passe! Skin {item} · {skin} ({rarity}), já equipada.",
	},
	["pass.alreadyOwned"] = { es = "Ya tienes este pase.", en = "You already own this pass.", pt = "Você já tem este passe." },
	["pass.notConfigured"] = {
		es = "Este pase aún no está configurado (falta su ID en Config.GamePasses).",
		en = "This pass isn't set up yet (its ID is missing in Config.GamePasses).",
		pt = "Este passe ainda não está configurado (falta o ID em Config.GamePasses).",
	},
	["pass.activated"] = { es = "¡Pase activado: {name}!", en = "Pass activated: {name}!", pt = "Passe ativado: {name}!" },
	["upgrades.reset"] = {
		es = "Mejoras reiniciadas: +{n} puntos de mejora para repartir.",
		en = "Upgrades reset: +{n} upgrade points to spend.",
		pt = "Melhorias reiniciadas: +{n} pontos de melhoria para distribuir.",
	},
	["upgrades.active"] = { es = "Mejoras permanentes: {items}", en = "Permanent upgrades: {items}", pt = "Melhorias permanentes: {items}" },
	["quest.where.lobby"] = { es = "en ENCARGOS", en = "in QUESTS", pt = "em MISSÕES" },
	["quest.where.mall"] = { es = "en el lobby (ENCARGOS)", en = "in the lobby (QUESTS)", pt = "no lobby (MISSÕES)" },
	["quest.done"] = {
		es = "📋 Encargo completado: {text}. Reclámalo {where}.",
		en = "📋 Quest completed: {text}. Claim it {where}.",
		pt = "📋 Missão concluída: {text}. Resgate {where}.",
	},
	["radio.speaker"] = { es = "Seguridad", en = "Security", pt = "Segurança" },
	["radio.line"] = { es = "📻 {speaker}: «{line}»", en = "📻 {speaker}: «{line}»", pt = "📻 {speaker}: «{line}»" },
	["room.noTeleportStudioShort"] = { es = "Los teleports no funcionan en Studio.", en = "Teleports don't work in Studio.", pt = "Teleportes não funcionam no Studio." },
	["room.noLobbyId"] = {
		es = "Falta el ID del place del lobby (Config.Places.LobbyPlaceId).",
		en = "The lobby place ID is missing (Config.Places.LobbyPlaceId).",
		pt = "Falta o ID do place do lobby (Config.Places.LobbyPlaceId).",
	},
	["room.backToLobby"] = { es = "Volviendo al lobby...", en = "Returning to the lobby...", pt = "Voltando ao lobby..." },
	["room.createInLobby"] = {
		es = "Las partidas se crean desde el lobby. Llevándote allí...",
		en = "Games are created from the lobby. Taking you there...",
		pt = "As partidas são criadas pelo lobby. Levando você até lá...",
	},
	["room.fullBack"] = {
		es = "La sala está llena. Volviendo al lobby...",
		en = "The room is full. Returning to the lobby...",
		pt = "A sala está cheia. Voltando ao lobby...",
	},
	["night.shiftEnd"] = {
		es = "Fin del turno. Volviendo al lobby...",
		en = "End of shift. Returning to the lobby...",
		pt = "Fim do turno. Voltando ao lobby...",
	},
	----------------------------------------------------------------------
	-- T2 (3): tienda del mall, maquinas, armas
	----------------------------------------------------------------------
	["shop.itemsRestored"] = { es = "Recuperaste tus objetos.", en = "You got your items back.", pt = "Você recuperou seus itens." },
	["shop.dontHave"] = {
		es = "No tienes {name}. Cómprala en la tienda del mall.",
		en = "You don't have {name}. Buy it at the mall shop.",
		pt = "Você não tem {name}. Compre na loja do shopping.",
	},
	["shop.batteryFull"] = { es = "La batería ya está llena.", en = "The battery is already full.", pt = "A bateria já está cheia." },
	["shop.flashlightRecharged"] = { es = "Linterna recargada.", en = "Flashlight recharged.", pt = "Lanterna recarregada." },
	["shop.healthFull"] = { es = "Ya tienes la vida completa.", en = "Your health is already full.", pt = "Sua vida já está completa." },
	["shop.healed"] = { es = "+{n} de vida.", en = "+{n} health.", pt = "+{n} de vida." },
	["shop.lithium"] = {
		es = "Linterna recargada: {s} s sin gastar batería.",
		en = "Flashlight recharged: {s} s without draining the battery.",
		pt = "Lanterna recarregada: {s} s sem gastar bateria.",
	},
	["shop.smoke"] = {
		es = "¡Bomba de humo! Los enemigos no te ven unos segundos.",
		en = "Smoke bomb! Enemies can't see you for a few seconds.",
		pt = "Bomba de fumaça! Os inimigos não te veem por alguns segundos.",
	},
	["shop.itemsLost"] = {
		es = "Perdiste tus objetos. Si te reviven pagando, los recuperas.",
		en = "You lost your items. If you're revived with payment, you get them back.",
		pt = "Você perdeu seus itens. Se te reviverem pagando, você os recupera.",
	},
	["shop.notEnoughCash"] = { es = "Billetes insuficientes.", en = "Not enough bills.", pt = "Notas insuficientes." },
	["soda.applied"] = { es = "{name} ({s}s)", en = "{name} ({s}s)", pt = "{name} ({s}s)" },
	["soda.extended"] = { es = "{name} +{s}s (total {total}s)", en = "{name} +{s}s (total {total}s)", pt = "{name} +{s}s (total {total}s)" },
	["soda.notConfigured"] = {
		es = "La soda a elección aún no está configurada (falta Config.DevProducts.PremiumSoda).",
		en = "The soda of your choice isn't set up yet (Config.DevProducts.PremiumSoda is missing).",
		pt = "O refri à escolha ainda não está configurado (falta Config.DevProducts.PremiumSoda).",
	},
	["soda.tokenSaved"] = {
		es = "Te guardamos una ficha de soda a elección: úsala en una máquina premium.",
		en = "We saved a choose-your-soda token for you: use it at a premium machine.",
		pt = "Guardamos uma ficha de refri à escolha: use em uma máquina premium.",
	},
	["weapon.taserRecharged"] = { es = "Taser recargado: +{n} usos.", en = "Taser recharged: +{n} uses.", pt = "Taser recarregado: +{n} usos." },
	["weapon.buyAnother"] = {
		es = " Puedes comprar otro en la tienda.",
		en = " You can buy another at the shop.",
		pt = " Você pode comprar outro na loja.",
	},
	["weapon.outOfUses"] = { es = "{name} se quedó sin usos.{more}", en = "{name} ran out of uses.{more}", pt = "{name} ficou sem usos.{more}" },
	["weapon.taserMiss"] = {
		es = "El taser no alcanza a ningún enemigo delante.",
		en = "The taser can't reach any enemy in front of you.",
		pt = "O taser não alcança nenhum inimigo à frente.",
	},
	["weapon.noEffect"] = { es = "¡No le hace nada!", en = "It has no effect!", pt = "Não faz nada nele!" },
	["weapon.barelyStunned"] = {
		es = "Apenas lo aturdiste: es demasiado fuerte.",
		en = "You barely stunned it: it's too strong.",
		pt = "Você mal o atordoou: ele é forte demais.",
	},
	["weapon.noSign"] = { es = "Aquí no se puede poner el cartel.", en = "You can't place the sign here.", pt = "Não dá para colocar a placa aqui." },
	["weapon.noBattery"] = { es = "La linterna no tiene batería.", en = "The flashlight has no battery.", pt = "A lanterna está sem bateria." },
	["weapon.mopMiss"] = { es = "El trapeador no alcanzó a nadie.", en = "The mop hit nobody.", pt = "O esfregão não acertou ninguém." },
	["weapon.none"] = {
		es = "No llevas ningún arma. Cómprala en la tienda del mall.",
		en = "You're not carrying a weapon. Buy one at the mall shop.",
		pt = "Você não está com nenhuma arma. Compre na loja do shopping.",
	},
	----------------------------------------------------------------------
	-- T2 (4): eventos de la noche
	----------------------------------------------------------------------
	["ev.sprinklers"] = { es = "Los rociadores se activaron.", en = "The sprinklers went off.", pt = "Os aspersores foram ativados." },
	["ev.sprinklers.zone"] = {
		es = "Los rociadores se activaron en {zone}.",
		en = "The sprinklers went off in {zone}.",
		pt = "Os aspersores foram ativados em {zone}.",
	},
	["ev.sprinklers.wet"] = { es = "El suelo está mojado: vas más lento.", en = "The floor is wet: you move slower.", pt = "O chão está molhado: você anda mais devagar." },
	["ev.sprinklers.flares"] = {
		es = "El agua de los rociadores apagó las bengalas.",
		en = "The sprinkler water put out the flares.",
		pt = "A água dos aspersores apagou os sinalizadores.",
	},
	["ev.cameras"] = {
		es = "Cámaras: {n} entidades a la vista durante {s} s.",
		en = "Cameras: {n} entities in sight for {s} s.",
		pt = "Câmeras: {n} entidades à vista por {s} s.",
	},
	["ev.blackout.restored"] = {
		es = "Generadores en marcha: vuelve la luz.",
		en = "Generators running: the lights are back.",
		pt = "Geradores funcionando: a luz voltou.",
	},
	["ev.blackout.remaining"] = {
		es = "Generador reiniciado. Falta {n}.",
		en = "Generator restarted. {n} to go.",
		pt = "Gerador reiniciado. Falta {n}.",
	},
	["ev.hidenow.hit"] = {
		es = "¡Te alcanzó el barrido! La próxima vez, escóndete.",
		en = "The sweep got you! Next time, hide.",
		pt = "A varredura te pegou! Da próxima vez, esconda-se.",
	},
	["ev.hidenow.passing"] = {
		es = "¡Ya pasa! No salgas del escondite.",
		en = "It's passing now! Stay in your hiding spot.",
		pt = "Está passando! Não saia do esconderijo.",
	},
	["ev.hidenow.over"] = { es = "El barrido terminó: ya pueden salir.", en = "The sweep is over: you can come out.", pt = "A varredura acabou: já podem sair." },
	["ev.isolated.open"] = {
		es = "Las rejas se abren: las plantas vuelven a estar conectadas.",
		en = "The gates open: the floors are connected again.",
		pt = "As grades se abrem: os andares estão conectados de novo.",
	},
	["ev.case.delivered"] = {
		es = "{name} entregó el maletín perdido: +{v}.",
		en = "{name} turned in the lost briefcase: +{v}.",
		pt = "{name} entregou a maleta perdida: +{v}.",
	},
	["ev.case.kept"] = {
		es = "Te quedaste el maletín: +{v}. Estás MALDITO: recibes el doble de daño hasta que caigas.",
		en = "You kept the briefcase: +{v}. You're CURSED: you take double damage until you fall.",
		pt = "Você ficou com a maleta: +{v}. Você está AMALDIÇOADO: recebe o dobro de dano até cair.",
	},
	["ev.case.keptOther"] = {
		es = "{name} se quedó el maletín y ahora está maldito.",
		en = "{name} kept the briefcase and is now cursed.",
		pt = "{name} ficou com a maleta e agora está amaldiçoado.",
	},
	["ev.case.carrying"] = {
		es = "Llevas el maletín (pesa). Entrégalo en Objetos perdidos, o quédatelo [F]: +{v} pero quedarás maldito.",
		en = "You're carrying the briefcase (it's heavy). Turn it in at Lost & Found, or keep it [F]: +{v} but you'll be cursed.",
		pt = "Você está levando a maleta (pesa). Entregue em Achados e Perdidos, ou fique com ela [F]: +{v}, mas ficará amaldiçoado.",
	},
	["ev.case.onlyKeep"] = {
		es = "Solo quien lleva el maletín puede quedárselo.",
		en = "Only whoever carries the briefcase can keep it.",
		pt = "Só quem leva a maleta pode ficar com ela.",
	},
	["ev.case.onlyDeliver"] = {
		es = "Solo quien lleva el maletín puede entregarlo.",
		en = "Only whoever carries the briefcase can turn it in.",
		pt = "Só quem leva a maleta pode entregá-la.",
	},
	["ev.case.alreadyCarrying"] = {
		es = "Ya llevas algo: entrégalo primero.",
		en = "You're already carrying something: turn it in first.",
		pt = "Você já está levando algo: entregue primeiro.",
	},
	["ev.case.nobody"] = {
		es = "Nadie entregó el maletín... Están todos MALDITOS: reciben el doble de daño hasta que caigan.",
		en = "Nobody turned in the briefcase... Everyone is CURSED: they take double damage until they fall.",
		pt = "Ninguém entregou a maleta... Todos estão AMALDIÇOADOS: recebem o dobro de dano até caírem.",
	},
	["ev.marked.you"] = {
		es = "¡Estás marcado! Los enemigos van a por ti. Ponte junto a un compañero.",
		en = "You're marked! Enemies are coming for you. Stand next to a teammate.",
		pt = "Você está marcado! Os inimigos vêm atrás de você. Fique perto de um colega.",
	},
	["ev.marked.other"] = {
		es = "{name} está marcado: acércate a él para anularlo.",
		en = "{name} is marked: get close to them to cancel it.",
		pt = "{name} está marcado: aproxime-se para anular.",
	},
	["ev.marked.cleared"] = {
		es = "La marca se anuló: ya nadie atrae a los enemigos.",
		en = "The mark is cleared: nobody is drawing the enemies now.",
		pt = "A marca foi anulada: ninguém atrai mais os inimigos.",
	},
	["merchant.alreadyBought"] = { es = "Ya compraste esta oferta.", en = "You already bought this offer.", pt = "Você já comprou esta oferta." },
	["merchant.alreadyArmed"] = { es = "Ya llevas esa arma cargada.", en = "You're already carrying that weapon loaded.", pt = "Você já está com essa arma carregada." },
	["merchant.noRoom"] = {
		es = "No te cabe: llevas demasiados {name}.",
		en = "You can't carry more: you have too many {name}.",
		pt = "Não cabe: você leva {name} demais.",
	},
	["merchant.bought"] = { es = "Compraste {title} al mercader.", en = "You bought {title} from the merchant.", pt = "Você comprou {title} do mercador." },
	["merchant.theMall"] = { es = "el mall", en = "the mall", pt = "o shopping" },
	["merchant.arrived"] = {
		es = "El mercader está en {zone}. Se irá en un minuto.",
		en = "The merchant is at {zone}. They'll leave in a minute.",
		pt = "O mercador está em {zone}. Vai embora em um minuto.",
	},
	["merchant.left"] = { es = "El mercader se ha ido.", en = "The merchant has left.", pt = "O mercador foi embora." },
	["ev.store.loot"] = { es = "+{v} del botín de {zone}.", en = "+{v} from the {zone} loot.", pt = "+{v} do butim de {zone}." },
	["ev.store.opened"] = {
		es = "La tienda {zone} se abrió con botín dentro...",
		en = "The {zone} store opened with loot inside...",
		pt = "A loja {zone} abriu com butim dentro...",
	},
	["ev.store.alarm"] = {
		es = "¡Saltó la alarma de {zone}! Los enemigos van hacia allí.",
		en = "The {zone} alarm went off! Enemies are heading there.",
		pt = "O alarme de {zone} disparou! Os inimigos vão para lá.",
	},
	["ev.shutters.locked"] = {
		es = "¡Te quedaste encerrado en {zone}! Abre la persiana desde dentro.",
		en = "You're locked in {zone}! Open the shutter from the inside.",
		pt = "Você ficou trancado em {zone}! Abra a persiana por dentro.",
	},
	["ev.shutters.sealed"] = { es = "Tiendas selladas: {names}.", en = "Sealed stores: {names}.", pt = "Lojas lacradas: {names}." },
	["ev.supplies.got"] = { es = "Suministros: {items}", en = "Supplies: {items}", pt = "Suprimentos: {items}" },
	["ev.supplies.full"] = {
		es = "La caja tenía cosas, pero ya no te caben.",
		en = "The crate had items, but you can't carry any more.",
		pt = "A caixa tinha coisas, mas você não consegue levar mais.",
	},
	["ev.supplies.gone"] = {
		es = "Nadie abrió la caja de suministros: desapareció.",
		en = "Nobody opened the supply crate: it vanished.",
		pt = "Ninguém abriu a caixa de suprimentos: ela sumiu.",
	},
	----------------------------------------------------------------------
	-- T2 (5): jefes
	----------------------------------------------------------------------
	["boss.central"] = { es = "CENTRAL: {text}", en = "CENTRAL: {text}", pt = "CENTRAL: {text}" },
	["boss.central.protocol"] = {
		es = "Protocolo de seguridad activado. Intrusos detectados.",
		en = "Security protocol activated. Intruders detected.",
		pt = "Protocolo de segurança ativado. Intrusos detectados.",
	},
	["boss.central.down"] = { es = "Sistema... descon...ectado.", en = "System... discon...nected.", pt = "Sistema... descone...ctado." },
	["boss.central.restoring"] = {
		es = "Reinicio detectado. Restaurando en {s} s...",
		en = "Restart detected. Restoring in {s} s...",
		pt = "Reinício detectado. Restaurando em {s} s...",
	},
	["boss.central.restarted"] = {
		es = "{name} reinició un servidor ({zone}). Faltan {n}.",
		en = "{name} restarted a server ({zone}). {n} left.",
		pt = "{name} reiniciou um servidor ({zone}). Faltam {n}.",
	},
	["boss.central.saving"] = { es = "Ahorro de energía en {zone}.", en = "Power saving in {zone}.", pt = "Economia de energia em {zone}." },
	["boss.central.lockdown"] = { es = "Cierre de seguridad: {names}.", en = "Security lockdown: {names}.", pt = "Bloqueio de segurança: {names}." },
	["boss.central.pa"] = {
		es = "Nuevas instrucciones por megafonía. Obedezcan.",
		en = "New instructions over the PA. Comply.",
		pt = "Novas instruções pelo alto-falante. Obedeçam.",
	},
	["boss.central.incomplete"] = {
		es = "Reinicio incompleto. Sistemas restaurados.",
		en = "Restart incomplete. Systems restored.",
		pt = "Reinício incompleto. Sistemas restaurados.",
	},
	["boss.collector.leaves"] = {
		es = "El Coleccionista recoge su colección y se va. Los maniquíes vuelven a quedarse quietos.",
		en = "The Collector gathers his collection and leaves. The mannequins go still again.",
		pt = "O Colecionador recolhe sua coleção e vai embora. Os manequins voltam a ficar parados.",
	},
	["boss.collector.bring"] = { es = "Llévalo al pedestal de {store}.", en = "Take it to the {store} pedestal.", pt = "Leve ao pedestal de {store}." },
	["boss.collector.onlyReturn"] = {
		es = "Solo quien lleva el objeto puede devolverlo.",
		en = "Only whoever carries the item can return it.",
		pt = "Só quem leva o objeto pode devolvê-lo.",
	},
	["boss.collector.offering"] = {
		es = "{name} devolvió una ofrenda. Quedan {n}.",
		en = "{name} returned an offering. {n} left.",
		pt = "{name} devolveu uma oferenda. Restam {n}.",
	},
	["boss.collector.reviveWarn"] = {
		es = "¡Revivan a {name} antes de {s} s o el Coleccionista lo convertirá en maniquí!",
		en = "Revive {name} within {s} s or the Collector will turn them into a mannequin!",
		pt = "Revivam {name} em até {s} s ou o Colecionador vai transformá-lo em manequim!",
	},
	["boss.collector.converted"] = {
		es = "{name} se ha convertido en un maniquí del Coleccionista. Ahora es más rápido.",
		en = "{name} has become one of the Collector's mannequins. They're faster now.",
		pt = "{name} virou um manequim do Colecionador. Agora é mais rápido.",
	},
	["boss.luni.lastGen"] = {
		es = "{name} reinició el último generador: ¡vuelve la luz al mall!",
		en = "{name} restarted the last generator: the lights are back in the mall!",
		pt = "{name} reiniciou o último gerador: a luz voltou ao shopping!",
	},
	["boss.luni.gen"] = {
		es = "{name} reinició un generador ({done}/{need}). Falta otro para que vuelva la luz.",
		en = "{name} restarted a generator ({done}/{need}). One more is needed to bring the lights back.",
		pt = "{name} reiniciou um gerador ({done}/{need}). Falta outro para a luz voltar.",
	},
	["boss.luni.spreads"] = {
		es = "¡El apagón se extiende a todo el mall! Reinicien {n} generadores para que vuelva la luz.",
		en = "The blackout spreads across the whole mall! Restart {n} generators to bring the lights back.",
		pt = "O apagão se espalha por todo o shopping! Reiniciem {n} geradores para a luz voltar.",
	},
	["boss.luni.otherFloor"] = {
		es = "Luni no está en esta planta: atráela hasta el cuarto del generador.",
		en = "Luni isn't on this floor: lure her to the generator room.",
		pt = "A Luni não está neste andar: atraia-a até a sala do gerador.",
	},
	["boss.luni.mustBeInside"] = {
		es = "Luni tiene que estar dentro del cuarto (está a {n} studs).",
		en = "Luni has to be inside the room (she's {n} studs away).",
		pt = "A Luni precisa estar dentro da sala (está a {n} studs).",
	},
	["boss.luni.sectorBlackout"] = {
		es = "¡{name} activó el apagón de sector! Luni se queda sin energía.",
		en = "{name} triggered the sector blackout! Luni runs out of power.",
		pt = "{name} ativou o apagão de setor! A Luni fica sem energia.",
	},
	["boss.luni.powerDown"] = {
		es = "¡{name} dejó a Luni sin energía! Se recuperará en {s} s: llévenla a otro generador ({done}/{total}).",
		en = "{name} drained Luni's power! She'll recover in {s} s: lure her to another generator ({done}/{total}).",
		pt = "{name} deixou a Luni sem energia! Ela se recupera em {s} s: levem-na a outro gerador ({done}/{total}).",
	},
	["boss.luni.recovered"] = { es = "¡Luni vuelve a tener energía!", en = "Luni has power again!", pt = "A Luni voltou a ter energia!" },
	["boss.luni.lure"] = {
		es = "Atraigan a Luni al cuarto del generador ({zone}) y activen el apagón de sector.",
		en = "Lure Luni to the generator room ({zone}) and trigger the sector blackout.",
		pt = "Atraiam a Luni até a sala do gerador ({zone}) e ativem o apagão de setor.",
	},
	["boss.manager.giveUp"] = {
		es = "Sin radios, el Gerente se rinde y se va del mall.",
		en = "Without radios, the Manager gives up and leaves the mall.",
		pt = "Sem rádios, o Gerente desiste e sai do shopping.",
	},
	["boss.manager.radio"] = {
		es = "{name} destruyó una radio del Gerente. Quedan {n}.",
		en = "{name} destroyed one of the Manager's radios. {n} left.",
		pt = "{name} destruiu um rádio do Gerente. Restam {n}.",
	},
	["boss.manager.reinforce"] = {
		es = "El Gerente pide refuerzos por el walkie ({n}).",
		en = "The Manager calls for reinforcements on the walkie-talkie ({n}).",
		pt = "O Gerente pede reforços pelo walkie-talkie ({n}).",
	},
	["boss.manager.shutters"] = {
		es = "El Gerente ordena cerrar persianas: {names}.",
		en = "The Manager orders the shutters closed: {names}.",
		pt = "O Gerente manda fechar as persianas: {names}.",
	},
	----------------------------------------------------------------------
	-- T2 (6): tareas con objetos y enemigos
	----------------------------------------------------------------------
	["boss.central.sawYou"] = {
		es = "¡LA CENTRAL te ha visto por una cámara! Los enemigos van hacia ti.",
		en = "THE CENTRAL saw you on a camera! Enemies are heading your way.",
		pt = "A CENTRAL te viu por uma câmera! Os inimigos vão em sua direção.",
	},
	["carry.missing"] = { es = "No llevas lo que hace falta aquí.", en = "You're not carrying what's needed here.", pt = "Você não está levando o que é preciso aqui." },
	["carry.already"] = { es = "Ya llevas algo. Entrégalo primero.", en = "You're already carrying something. Turn it in first.", pt = "Você já está levando algo. Entregue primeiro." },
	["mission.cameras"] = {
		es = "Cámaras revisadas: ves a todos los enemigos {s} s.",
		en = "Cameras checked: you can see every enemy for {s} s.",
		pt = "Câmeras verificadas: você vê todos os inimigos por {s} s.",
	},
	["mission.extinguisher"] = { es = "Tu extintor está recargado.", en = "Your extinguisher is recharged.", pt = "Seu extintor está recarregado." },
	["cam.seen"] = {
		es = "¡Una cámara te vio! El Vigilante viene hacia aquí.",
		en = "A camera spotted you! The Watcher is coming.",
		pt = "Uma câmera te viu! O Vigia está vindo.",
	},
	["cam.blinded"] = { es = "Cámara cegada {s} s.", en = "Camera blinded for {s} s.", pt = "Câmera cegada por {s} s." },
	["enemy.balloon.pop"] = {
		es = "¡PUM! Un globo reventó y los enemigos van hacia allí.",
		en = "POP! A balloon burst and enemies are heading there.",
		pt = "POW! Um balão estourou e os inimigos vão para lá.",
	},
	["enemy.cashier.escaped"] = { es = "El Cajero escapó con tus {v}.", en = "The Cashier escaped with your {v}.", pt = "O Caixa fugiu com suas {v}." },
	["enemy.duct.moving"] = {
		es = "¡Algo se mueve en la rejilla de arriba!",
		en = "Something is moving in the vent above!",
		pt = "Algo se mexe na grade lá em cima!",
	},
	["enemy.hunter.marked"] = {
		es = "El Cazador te ha marcado. ¡Corre o escóndete lejos de él!",
		en = "The Hunter has marked you. Run or hide far from him!",
		pt = "O Caçador te marcou. Corra ou esconda-se longe dele!",
	},
	["enemy.hunter.markedAlone"] = {
		es = "El Cazador te ha marcado por ir solo. ¡Reúnete con tu equipo!",
		en = "The Hunter marked you for being alone. Get back to your team!",
		pt = "O Caçador te marcou por estar sozinho. Junte-se à equipe!",
	},
	["enemy.hunter.lost"] = {
		es = "El Cazador pierde tu rastro... por ahora.",
		en = "The Hunter loses your trail... for now.",
		pt = "O Caçador perde seu rastro... por enquanto.",
	},
	["enemy.hunter.hid"] = {
		es = "Te escondiste a tiempo: el Cazador pierde tu rastro.",
		en = "You hid in time: the Hunter loses your trail.",
		pt = "Você se escondeu a tempo: o Caçador perde seu rastro.",
	},
	["enemy.hunter.grouped"] = {
		es = "Ya no estás solo: el Cazador te deja.",
		en = "You're not alone anymore: the Hunter leaves you.",
		pt = "Você não está mais sozinho: o Caçador te deixa.",
	},
	["enemy.intercom.fake"] = {
		es = "¡Era una tarea falsa de la Megafonía! Los enemigos vienen hacia aquí.",
		en = "It was a fake task from the PA system! Enemies are coming here.",
		pt = "Era uma tarefa falsa do alto-falante! Os inimigos estão vindo para cá.",
	},
	["enemy.intercom.gone"] = { es = "La tarea era falsa: la marca desapareció.", en = "The task was fake: the marker vanished.", pt = "A tarefa era falsa: a marca sumiu." },
	["enemy.manager.saw"] = {
		es = "¡El Gerente te ha visto! Te persigue: escóndete o despístalo.",
		en = "The Manager saw you! He's chasing you: hide or shake him off.",
		pt = "O Gerente te viu! Ele está te perseguindo: esconda-se ou despiste-o.",
	},
	["enemy.mimic.bit"] = { es = "¡La máquina te mordió! Era un Mímico.", en = "The machine bit you! It was a Mimic.", pt = "A máquina te mordeu! Era um Mímico." },
	["enemy.mimic.other"] = {
		es = "¡Una máquina expendedora era un Mímico!",
		en = "A vending machine was a Mimic!",
		pt = "Uma máquina de venda era um Mímico!",
	},
	["enemy.moth.drain"] = {
		es = "¡Las polillas te chupan la batería! Apaga la linterna.",
		en = "The moths are draining your battery! Turn off the flashlight.",
		pt = "As mariposas estão sugando sua bateria! Desligue a lanterna.",
	},
	["enemy.statue.creak"] = {
		es = "Se oye piedra crujir en la fuente central...",
		en = "Stone creaks in the central fountain...",
		pt = "Ouve-se pedra rangendo na fonte central...",
	},
	["enemy.tracker.scent"] = {
		es = "Pisaste un derrame: el Rastro sigue tu olor ({s} s).",
		en = "You stepped in a spill: the Tracker follows your scent ({s} s).",
		pt = "Você pisou em um derramamento: o Rastro segue seu cheiro ({s} s).",
	},
	["enemy.tracker.foam"] = {
		es = "La espuma del extintor tapó tu olor.",
		en = "The extinguisher foam covered your scent.",
		pt = "A espuma do extintor cobriu seu cheiro.",
	},
	["enemy.cashier.stole"] = {
		es = "¡El Cajero te robó {v}! Atúrdelo antes de que escape.",
		en = "The Cashier stole {v} from you! Stun him before he escapes.",
		pt = "O Caixa roubou {v} de você! Atordoe-o antes que ele fuja.",
	},
	["enemy.cashier.stunned"] = {
		es = "¡Aturdiste al Cajero! Te quedas con lo que llevaba: {v}.",
		en = "You stunned the Cashier! You keep what he was carrying: {v}.",
		pt = "Você atordoou o Caixa! Fica com o que ele levava: {v}.",
	},
	["room.closed"] = { es = "La sala se cerró.", en = "The room was closed.", pt = "A sala foi fechada." },
	["room.travelBackFailed"] = {
		es = "No pudiste viajar al mall. Vuelve a entrar a una sala.",
		en = "You couldn't travel to the mall. Join a room again.",
		pt = "Você não conseguiu viajar ao shopping. Entre em uma sala de novo.",
	},
	["room.travelMallFailed"] = {
		es = "No se pudo viajar al mall: {err}",
		en = "The trip to the mall failed: {err}",
		pt = "Não foi possível viajar ao shopping: {err}",
	},
	-- T4: mensajes que los servicios devuelven a los paneles
	["class.obtained"] = {
		es = "¡Obtuviste {new}! Reemplazó a {old} en el slot {slot}.",
		en = "You got {new}! It replaced {old} in slot {slot}.",
		pt = "Você conseguiu {new}! Substituiu {old} no slot {slot}.",
	},
	["class.slotLocked"] = {
		es = "El slot {slot} está bloqueado. Desbloquéalo (🔒) para girar.",
		en = "Slot {slot} is locked. Unlock it (🔒) to spin.",
		pt = "O slot {slot} está bloqueado. Desbloqueie-o (🔒) para girar.",
	},
	["class.equipped"] = {
		es = "Clase equipada: {name}",
		en = "Class equipped: {name}",
		pt = "Classe equipada: {name}",
	},
	["class.slotLockedMsg"] = {
		es = "Slot {slot} bloqueado: {name} no se puede reemplazar al girar.",
		en = "Slot {slot} locked: {name} can't be replaced when spinning.",
		pt = "Slot {slot} bloqueado: {name} não pode ser substituída ao girar.",
	},
	["class.slotUnlockedMsg"] = {
		es = "Slot {slot} desbloqueado: ya puedes girar sobre {name}.",
		en = "Slot {slot} unlocked: you can now spin over {name}.",
		pt = "Slot {slot} desbloqueado: agora você pode girar sobre {name}.",
	},
	["skin.new"] = {
		es = "¡Nueva skin! {name}",
		en = "New skin! {name}",
		pt = "Nova skin! {name}",
	},
	["skin.needPass"] = {
		es = "Necesitas el pase {pass} para tener skins de esta arma.",
		en = "You need the {pass} pass to have skins for this weapon.",
		pt = "Você precisa do passe {pass} para ter skins desta arma.",
	},
	["locker.full"] = {
		es = "Tu taquilla ya tiene {n} (el máximo)",
		en = "Your locker already has {n} (the maximum)",
		pt = "Seu armário já tem {n} (o máximo)",
	},
	["locker.stored"] = {
		es = "{item} guardado en tu taquilla ({n}).",
		en = "{item} stored in your locker ({n}).",
		pt = "{item} guardado no seu armário ({n}).",
	},
	["role.tasks.one"] = { es = "{n} tarea", en = "{n} task", pt = "{n} tarefa" },
	["role.tasks.many"] = { es = "{n} tareas", en = "{n} tasks", pt = "{n} tarefas" },
	["role.revives.one"] = { es = "{n} revivido", en = "{n} revived", pt = "{n} reanimado" },
	["role.revives.many"] = { es = "{n} revividos", en = "{n} revived", pt = "{n} reanimados" },
	["role.kills.one"] = { es = "{n} enemigo", en = "{n} enemy", pt = "{n} inimigo" },
	["role.kills.many"] = { es = "{n} enemigos", en = "{n} enemies", pt = "{n} inimigos" },
	["role.damage.none"] = { es = "sin un rasguño", en = "without a scratch", pt = "sem um arranhão" },
	["role.damage.some"] = { es = "solo {n} de daño", en = "only {n} damage", pt = "apenas {n} de dano" },
	["ret.diamondsFor"] = {
		es = "+{n} diamantes: {name}",
		en = "+{n} diamonds: {name}",
		pt = "+{n} diamantes: {name}",
	},
	["ret.vipBonus"] = {
		es = "Bono VIP: +{n} diamantes",
		en = "VIP bonus: +{n} diamonds",
		pt = "Bônus VIP: +{n} diamantes",
	},
	["ret.skinBought"] = {
		es = "Compraste {name} (equipada).",
		en = "You bought {name} (equipped).",
		pt = "Você comprou {name} (equipada).",
	},
	["ret.permBought"] = {
		es = "{name} nivel {level}: {effect}",
		en = "{name} level {level}: {effect}",
		pt = "{name} nível {level}: {effect}",
	},
	["ret.bought"] = {
		es = "Compraste: {name}",
		en = "You bought: {name}",
		pt = "Você comprou: {name}",
	},
	["ret.boughtBackpack"] = {
		es = "Compraste: {name} (en tu mochila)",
		en = "You bought: {name} (in your backpack)",
		pt = "Você comprou: {name} (na sua mochila)",
	},
	["ret.maxStack"] = {
		es = "Solo puedes llevar {n}",
		en = "You can only carry {n}",
		pt = "Você só pode carregar {n}",
	},
	["ret.titleEquipped"] = {
		es = "Título equipado: {name}",
		en = "Title equipped: {name}",
		pt = "Título equipado: {name}",
	},
	["perm.effect.none"] = { es = "Sin mejora", en = "No upgrade", pt = "Sem melhoria" },
	["perm.effect.stat"] = { es = "+{pct}% de {stat}", en = "+{pct}% {stat}", pt = "+{pct}% de {stat}" },
	["perm.effect.cash"] = { es = "+{n} billetes al empezar", en = "+{n} bills at the start", pt = "+{n} notas no início" },
	-- T6: textos del mundo compuestos por el servidor (cuadros de sala)
	["world.pad.creating"] = {
		es = "{name} está creando una sala...",
		en = "{name} is creating a room...",
		pt = "{name} está criando uma sala...",
	},
	["world.pad.open"] = {
		es = "Sala de {name} · empieza en {s} s",
		en = "{name}'s room · starts in {s} s",
		pt = "Sala de {name} · começa em {s} s",
	},
	["world.pad.nightmare"] = { es = "☠ PESADILLA · ", en = "☠ NIGHTMARE · ", pt = "☠ PESADELO · " },
	["enemy.cashier.victim"] = {
		es = "{name} se quedó con tus {v} al aturdir al Cajero.",
		en = "{name} kept your {v} after stunning the Cashier.",
		pt = "{name} ficou com seus {v} ao atordoar o Caixa.",
	},
}
