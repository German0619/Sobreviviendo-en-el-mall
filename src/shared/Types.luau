--!strict
-- Tipos compartidos entre servidor y cliente.

export type StatName = "Health" | "Stamina" | "Battery" | "WalkSpeed"

export type Rarity = "Common" | "Rare" | "Epic" | "Legendary" | "Mythic"

export type StatConfig = {
	DisplayName: string,
	Base: number,
	PerLevel: number,
	MaxLevel: number,
	BaseCost: number,
	CostGrowth: number,
}

export type ClassDef = {
	DisplayName: string,
	Rarity: Rarity,
	Description: string,
	-- Multiplicadores sobre las estadisticas finales (1.1 = +10%)
	Modifiers: { [string]: number },
	-- Habilidades pasivas que leen otros sistemas (MissionService, EnemyService, ...)
	Perks: { [string]: any },
}

export type SessionLock = {
	JobId: string,
	Time: number,
}

export type QuestSlot = { Id: string, Progress: number, Claimed: boolean }
export type QuestState = { Day: number, Week: number, Daily: { QuestSlot }, Weekly: { QuestSlot } }

export type LifetimeStats = {
	EnemiesKilled: number?, -- (titulos)
	Revives: number?,
	Hides: number?,
	NightsSurvived: number,
	MissionsCompleted: number,
	Deaths: number,
	MoneyEarned: number,
	DiamondsEarned: number,
	RunsPlayed: number,
	BossesDefeated: number,
	Boss_Manager: number,
	Boss_Luni: number,
	Boss_Collector: number,
	Boss_Central: number,
}

-- Datos PERMANENTES del jugador (DataStore).
export type PlayerData = {
	Version: number,
	Diamonds: number,
	PaidDiamonds: number,
	ClassSlots: { string },
	MaxSlots: number,
	EquippedSlot: number,
	LockedSlots: { [string]: boolean }, -- slot ("1".."5") -> bloqueado
	ReviveTokens: number,
	SodaTokens: number,
	ProcessedReceipts: { string },
	BestNight: number,
	Achievements: { [string]: boolean },
	ClaimedAchievements: { [string]: boolean },
	VipDailyDay: number,
	Skins: { [string]: boolean },
	EquippedSkins: { [string]: string },
	PassSkinsGiven: { [string]: boolean }, -- [pase] = ya se regalo su skin
	PermanentUpgrades: { [string]: number },
	UpgradePoints: number,
	ClassMastery: { [string]: number },
	Locker: { [string]: number },
	Bestiary: { [string]: boolean },
	TutorialDone: boolean, -- primera noche guiada terminada o saltada (server/Tutorial)
	OnboardingTracked: boolean, -- jugador nuevo cuyo embudo de entrada se mide (server/Analytics)
	Quests: QuestState, -- encargos diarios y semanales (server/QuestService)
	Notes: { [string]: boolean }, -- notas del antiguo vigilante encontradas (server/NoteService)
	BestNightmare: number, -- noche record en modo pesadilla
	EquippedTitle: string, -- titulo equipado (Config.Titles) o ""
	InvitedBy: number, -- UserId de quien te invito (0 = nadie)
	InviteRewarded: boolean,
	Invites: { Count: number, Rewarded: { [string]: boolean } },
	Lifetime: LifetimeStats,
	SessionLock: SessionLock?,
}

export type ComputedStats = {
	Health: number,
	Stamina: number,
	Battery: number,
	WalkSpeed: number,
}

return nil
