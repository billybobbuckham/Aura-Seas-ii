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
}


static func at_level(level: int) -> Dictionary:
	return BOSSES.get(level, {})
