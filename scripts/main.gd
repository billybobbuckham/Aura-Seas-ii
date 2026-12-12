class_name AuraCampaign
extends Node2D

signal level_changed(level: int, boss_name: String)
signal player_message(message: String)

const MAX_LEVEL: int = 150
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")
const BOSS_SCENE: PackedScene = preload("res://scenes/boss.tscn")
var theme_motifs: Dictionary = {
	"sea":
	PackedVector2Array(
		[-130, 20, -90, -8, -50, 20, -10, -8, 30, 20, 70, -8, 110, 20, 130, 30, -130, 30]
	),
	"trench":
	PackedVector2Array(
		[-120, 35, -90, -30, -65, 35, -25, -45, 5, 35, 55, -34, 80, 35, 120, -20, 130, 35]
	),
	"storm": PackedVector2Array([-15, -55, 20, -15, 2, -15, 30, 30, -20, -5, 0, -5]),
	"coral":
	PackedVector2Array(
		[
			-10,
			35,
			-10,
			0,
			-42,
			-28,
			-34,
			-35,
			-5,
			-12,
			-5,
			-45,
			5,
			-45,
			5,
			-10,
			34,
			-36,
			42,
			-28,
			10,
			2,
			10,
			35
		]
	),
	"ember":
	PackedVector2Array(
		[-75, 35, -55, -5, -38, 15, -20, -50, -3, 10, 17, -35, 31, 35, 55, -20, 78, 35]
	),
	"iron":
	PackedVector2Array([-55, -40, 55, -40, 55, -28, -35, -28, -35, 12, 0, 12, 0, 40, -55, 40]),
	"prism": PackedVector2Array([0, -58, 42, 0, 0, 58, -42, 0]),
	"rust":
	PackedVector2Array(
		[-100, 35, -70, -38, -40, 35, -10, -58, 15, 35, 48, -44, 75, 35, 100, -25, 115, 35]
	),
	"clock":
	PackedVector2Array(
		[
			0,
			-55,
			12,
			-33,
			40,
			-40,
			34,
			-12,
			56,
			0,
			34,
			12,
			40,
			40,
			12,
			34,
			0,
			56,
			-12,
			34,
			-40,
			40,
			-34,
			12,
			-56,
			0,
			-34,
			-12,
			-40,
			-40,
			-12,
			-34
		]
	),
	"abyss":
	PackedVector2Array(
		[-120, 30, -90, -20, -58, 22, -24, -45, 4, 25, 38, -26, 72, 25, 105, -36, 130, 30]
	),
	"hooks":
	PackedVector2Array(
		[-65, -45, -35, -45, -35, 15, -15, 15, -15, -5, 5, -5, 5, 35, -50, 35, -50, -25, -65, -25]
	),
	"illusion": PackedVector2Array([0, -50, 30, -10, 0, 0, 30, 25, 0, 50, -30, 25, 0, 0, -30, -10]),
	"dino":
	PackedVector2Array(
		[-60, 35, -50, -20, -35, 10, -20, -48, -10, 12, 0, -35, 12, 14, 30, -40, 35, 35]
	),
	"plasma": PackedVector2Array([-10, -55, 30, -5, 5, -5, 45, 45, -15, 10, 10, 10]),
	"dragon":
	PackedVector2Array(
		[
			-100,
			-10,
			-50,
			-45,
			-18,
			5,
			0,
			-55,
			18,
			5,
			50,
			-45,
			100,
			-10,
			58,
			15,
			18,
			2,
			0,
			30,
			-18,
			2,
			-58,
			15
		]
	),
}

var current_level: int = 1
var remaining_encounters: int = 0
var campaign_complete: bool = false


func _ready() -> void:
	_start_level(current_level)


func _start_level(level: int) -> void:
	current_level = level
	_apply_level_theme(level)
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


func _apply_level_theme(level: int) -> void:
	var theme: Dictionary = BossRoster.theme_for_level(level)
	if theme.is_empty():
		push_error("No zone theme configured for level %d." % level)
		return

	(get_node("Background") as Polygon2D).color = theme["background"]
	(get_node("Floor/Surface") as Polygon2D).color = theme["surface"]
	(get_node("Platform/Surface") as Polygon2D).color = theme["platform"]

	var background: Polygon2D = get_node("Background") as Polygon2D
	var old_decorations: Node = background.get_node_or_null("ThemeDecorations")
	if old_decorations != null:
		background.remove_child(old_decorations)
		old_decorations.queue_free()

	var decorations := Node2D.new()
	decorations.name = "ThemeDecorations"
	background.add_child(decorations)
	for index in range(7):
		var motif := Polygon2D.new()
		motif.polygon = theme_motifs[theme["motif"]]
		motif.color = theme["accent"]
		motif.position = Vector2(-520.0 + index * 350.0, 125.0 + (index % 2) * 100.0)
		motif.rotation = float(index % 3 - 1) * 0.12
		decorations.add_child(motif)


func _on_encounter_defeated(xp_reward: int) -> void:
	AuraProgression.add_xp(xp_reward)
	remaining_encounters -= 1
	if remaining_encounters <= 0:
		call_deferred("_advance_level")


func _advance_level() -> void:
	if current_level >= MAX_LEVEL:
		campaign_complete = true
		player_message.emit("Campaign complete! Julian Loki and the God of All Crown have fallen.")
		return
	_start_level(current_level + 1)
