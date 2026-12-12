class_name AuraCampaign
extends Node2D

signal level_changed(level: int, boss_name: String)
signal player_message(message: String)

const MAX_LEVEL: int = 100
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")
const BOSS_SCENE: PackedScene = preload("res://scenes/boss.tscn")

var current_level: int = 1
var remaining_encounters: int = 0
var campaign_complete: bool = false


func _ready() -> void:
	_start_level(current_level)


func _start_level(level: int) -> void:
	current_level = level
	var boss_data: Dictionary = BossRoster.at_level(level)
	if not boss_data.is_empty():
		remaining_encounters = 1
		var boss: AuraBoss = BOSS_SCENE.instantiate() as AuraBoss
		boss.configure(level, boss_data)
		boss.position = Vector2(520.0, 610.0)
		boss.defeated.connect(_on_encounter_defeated)
		add_child(boss)
		player_message.emit(
			"BOSS LEVEL %d — %s: %s" % [level, boss_data["name"], boss_data["title"]]
		)
	else:
		var count: int = mini(5, 2 + floori(float(level - 1) / 25.0))
		var rank: int = clampi(1 + (level - 1) / 10, 1, 10)
		remaining_encounters = count
		for index in range(count):
			var enemy: AuraEnemy = ENEMY_SCENE.instantiate() as AuraEnemy
			enemy.difficulty_rank = rank
			enemy.name = "Raider %d" % (index + 1)
			enemy.position = Vector2(480.0 + index * 190.0, 610.0)
			enemy.defeated.connect(_on_encounter_defeated)
			add_child(enemy)
		player_message.emit("Level %d — defeat the raiders to advance." % level)
	level_changed.emit(level, boss_data.get("name", ""))


func _on_encounter_defeated(xp_reward: int) -> void:
	AuraProgression.add_xp(xp_reward)
	remaining_encounters -= 1
	if remaining_encounters <= 0:
		call_deferred("_advance_level")


func _advance_level() -> void:
	if current_level >= MAX_LEVEL:
		campaign_complete = true
		player_message.emit("Campaign complete! The Last Tide has fallen.")
		return
	_start_level(current_level + 1)
