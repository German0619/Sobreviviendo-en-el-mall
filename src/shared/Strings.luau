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
}
