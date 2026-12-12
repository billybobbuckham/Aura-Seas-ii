class_name BossRoster
extends RefCounted

const BOSSES: Dictionary = {
	10:
	{
		"id": "tidehook",
		"name": "Tidehook Corsair",
		"title": "The Hook of the Open Sea",
		"mechanic": "hook_volley",
	},
	20:
	{
		"id": "leviathan",
		"name": "Leviathan of the Trench",
		"title": "Breaker of Ships",
		"mechanic": "undertow_burst",
	},
	30:
	{
		"id": "stormwake",
		"name": "Stormwake Captain",
		"title": "The Squall-Sailing Raider",
		"mechanic": "storm_volley",
	},
	40:
	{
		"id": "reef_crowned",
		"name": "Reef-Crowned Witch",
		"title": "Keeper of the Sunken Garden",
		"mechanic": "reef_bloom",
	},
	50:
	{
		"id": "ash_armada",
		"name": "Ash Armada Commodore",
		"title": "Scourge of the Ember Strait",
		"mechanic": "ember_barrage",
	},
	60:
	{
		"id": "ironclad",
		"name": "Ironclad Harpooner",
		"title": "The Unbroken Pursuer",
		"mechanic": "iron_barrage",
	},
	70:
	{
		"id": "hard_light",
		"name": "Hard Light Master",
		"title": "Architect of the Prism Fleet",
		"mechanic": "light_lances",
	},
	80:
	{
		"id": "rust_god",
		"name": "Rust God",
		"title": "The Corrosion Sovereign",
		"mechanic": "rust_spike_burst",
	},
	90:
	{
		"id": "clock_king",
		"name": "Clock King",
		"title": "Lord of the Lost Hour",
		"mechanic": "time_lock",
	},
	100:
	{
		"id": "last_tide",
		"name": "The Maw of the Last Tide",
		"title": "Final Sovereign of the Deep",
		"mechanic": "last_tide",
	},
	110:
	{
		"id": "dreadklaus",
		"name": "Captain DreadKlaus",
		"title": "The Hook-Handed Bulwark",
		"mechanic": "dread_hook",
		"aura_mastery": "advanced_shield",
	},
	120:
	{
		"id": "mysterioso_von_hope",
		"name": "Mysterioso Von Hope",
		"title": "The Unseen Trickster",
		"mechanic": "illusion",
		"aura_mastery": "none",
	},
	130:
	{
		"id": "mf_dino",
		"name": "MF DINO",
		"title": "The Ten-Second Raptor",
		"mechanic": "raptor_form",
		"aura_mastery": "weak_silencing",
	},
	140:
	{
		"id": "kunokuri_plasma",
		"name": "KunoKuri Plasma",
		"title": "Master of All Three AURAs",
		"mechanic": "aura_mastery",
		"aura_mastery": "all_three",
	},
	150:
	{
		"id": "julian_loki",
		"name": "Julian Loki",
		"title": "Bearer of the God of All Crown",
		"mechanic": "dragon_crown",
		"aura_mastery": "crown_of_all",
	},
}

const ZONE_THEMES: Dictionary = {
	"tidehook":
	{
		"zone": "Wreckwater Coast",
		"background": Color(0.04, 0.13, 0.21),
		"surface": Color(0.13, 0.31, 0.32),
		"platform": Color(0.21, 0.43, 0.45),
		"accent": Color(0.2, 0.72, 0.76, 0.3),
		"motif": "sea",
	},
	"leviathan":
	{
		"zone": "Leviathan Trench",
		"background": Color(0.015, 0.025, 0.12),
		"surface": Color(0.07, 0.12, 0.26),
		"platform": Color(0.13, 0.22, 0.39),
		"accent": Color(0.3, 0.44, 0.76, 0.3),
		"motif": "trench",
	},
	"stormwake":
	{
		"zone": "Stormwake Sky Isles",
		"background": Color(0.09, 0.11, 0.23),
		"surface": Color(0.24, 0.29, 0.4),
		"platform": Color(0.38, 0.43, 0.56),
		"accent": Color(0.62, 0.71, 0.94, 0.3),
		"motif": "storm",
	},
	"reef_crowned":
	{
		"zone": "Sunken Coral Gardens",
		"background": Color(0.025, 0.19, 0.18),
		"surface": Color(0.12, 0.4, 0.32),
		"platform": Color(0.22, 0.54, 0.4),
		"accent": Color(0.96, 0.38, 0.63, 0.3),
		"motif": "coral",
	},
	"ash_armada":
	{
		"zone": "Ember Strait",
		"background": Color(0.16, 0.055, 0.045),
		"surface": Color(0.36, 0.15, 0.1),
		"platform": Color(0.52, 0.22, 0.12),
		"accent": Color(1.0, 0.43, 0.12, 0.3),
		"motif": "ember",
	},
	"ironclad":
	{
		"zone": "Iron Shoals",
		"background": Color(0.09, 0.12, 0.15),
		"surface": Color(0.28, 0.32, 0.34),
		"platform": Color(0.43, 0.47, 0.47),
		"accent": Color(0.64, 0.72, 0.75, 0.3),
		"motif": "iron",
	},
	"hard_light":
	{
		"zone": "Prism Fleet Bastion",
		"background": Color(0.035, 0.095, 0.17),
		"surface": Color(0.12, 0.3, 0.39),
		"platform": Color(0.23, 0.45, 0.56),
		"accent": Color(0.42, 0.88, 1.0, 0.35),
		"motif": "prism",
	},
	"rust_god":
	{
		"zone": "Corroded Sovereign Ruins",
		"background": Color(0.14, 0.065, 0.04),
		"surface": Color(0.35, 0.19, 0.12),
		"platform": Color(0.5, 0.28, 0.17),
		"accent": Color(0.9, 0.39, 0.17, 0.32),
		"motif": "rust",
	},
	"clock_king":
	{
		"zone": "Clockwork Atoll",
		"background": Color(0.06, 0.07, 0.18),
		"surface": Color(0.22, 0.23, 0.32),
		"platform": Color(0.36, 0.34, 0.4),
		"accent": Color(1.0, 0.78, 0.32, 0.32),
		"motif": "clock",
	},
	"last_tide":
	{
		"zone": "The Last Tide Abyss",
		"background": Color(0.025, 0.025, 0.11),
		"surface": Color(0.1, 0.12, 0.25),
		"platform": Color(0.19, 0.2, 0.36),
		"accent": Color(0.42, 0.48, 0.8, 0.32),
		"motif": "abyss",
	},
	"dreadklaus":
	{
		"zone": "DreadKlaus' Hooked Dreadnought",
		"background": Color(0.11, 0.1, 0.12),
		"surface": Color(0.3, 0.29, 0.28),
		"platform": Color(0.44, 0.4, 0.35),
		"accent": Color(0.73, 0.75, 0.8, 0.32),
		"motif": "hooks",
	},
	"mysterioso_von_hope":
	{
		"zone": "Hall of False Horizons",
		"background": Color(0.1, 0.035, 0.18),
		"surface": Color(0.28, 0.12, 0.34),
		"platform": Color(0.42, 0.2, 0.5),
		"accent": Color(0.83, 0.58, 1.0, 0.32),
		"motif": "illusion",
	},
	"mf_dino":
	{
		"zone": "Raptor Wilds",
		"background": Color(0.055, 0.15, 0.08),
		"surface": Color(0.18, 0.35, 0.16),
		"platform": Color(0.3, 0.48, 0.21),
		"accent": Color(0.62, 0.85, 0.33, 0.34),
		"motif": "dino",
	},
	"kunokuri_plasma":
	{
		"zone": "Plasma Sanctum",
		"background": Color(0.025, 0.1, 0.17),
		"surface": Color(0.12, 0.3, 0.37),
		"platform": Color(0.22, 0.44, 0.52),
		"accent": Color(0.3, 0.97, 0.95, 0.35),
		"motif": "plasma",
	},
	"julian_loki":
	{
		"zone": "God of All Crown Summit",
		"background": Color(0.13, 0.025, 0.045),
		"surface": Color(0.34, 0.1, 0.09),
		"platform": Color(0.52, 0.2, 0.12),
		"accent": Color(1.0, 0.75, 0.2, 0.38),
		"motif": "dragon",
	},
}


static func at_level(level: int) -> Dictionary:
	return BOSSES.get(level, {})


static func theme_for_level(level: int) -> Dictionary:
	var boss_level: int = mini(150, maxi(10, ceili(float(level) / 10.0) * 10))
	var boss: Dictionary = at_level(boss_level)
	return ZONE_THEMES.get(boss.get("id", ""), {})
