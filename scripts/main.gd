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
var tutorial_stage: int = 0
var tutorial_auras_used: Dictionary = {
	"vision": false,
	"shield": false,
	"silencing": false,
}
var exit_gate: Node2D
var exit_label: Label
var locked_message_cooldown: float = 0.0


func _ready() -> void:
	_build_exit_gate()
	var player := get_node("Player") as AuraPlayer
	player.aura_activated.connect(_on_player_aura_activated)
	AuraProgression.progress_changed.connect(_refresh_exit_gate)
	AuraProgression.aura_upgraded.connect(_on_aura_upgraded)
	_start_tutorial(1)


func _start_level(level: int) -> void:
	_clear_encounters()
	tutorial_stage = 0
	current_level = level
	get_node("Player").global_position = Vector2(160.0, 610.0)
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
	_refresh_exit_gate()


func _start_tutorial(stage: int) -> void:
	_clear_encounters()
	tutorial_stage = stage
	get_node("Player").global_position = Vector2(160.0, 610.0)
	_apply_tutorial_theme(stage)
	if stage == 1:
		player_message.emit(
			"TRAINING 1/3 — Move with A/D, jump with Z, and reach the glowing exit."
		)
	elif stage == 2:
		var dummy: AuraEnemy = ENEMY_SCENE.instantiate() as AuraEnemy
		dummy.name = "Practice Raider"
		dummy.difficulty_rank = 1
		dummy.position = Vector2(510.0, 610.0)
		dummy.defeated.connect(_on_encounter_defeated)
		add_child(dummy)
		remaining_encounters = 1
		player_message.emit(
			"TRAINING 2/3 — Use X to defeat the practice raider, then reach the exit."
		)
	else:
		for aura in tutorial_auras_used:
			tutorial_auras_used[aura] = false
		var target: AuraEnemy = ENEMY_SCENE.instantiate() as AuraEnemy
		target.name = "AURA Training Target"
		target.difficulty_rank = 1
		target.position = Vector2(510.0, 610.0)
		target.defeated.connect(_on_encounter_defeated)
		add_child(target)
		remaining_encounters = 1
		AuraProgression.add_xp(3000)
		(
			player_message
			. emit(
				"TRAINING 3/3 — Upgrade each AURA (U/I/O), use them (C/V/B), defeat the target, then exit."
			)
		)
	_refresh_exit_gate()


func _clear_encounters() -> void:
	remaining_encounters = 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy):
			enemy.queue_free()


func _apply_tutorial_theme(stage: int) -> void:
	var colors: Array[Color] = [
		Color(0.035, 0.12, 0.17),
		Color(0.12, 0.075, 0.12),
		Color(0.025, 0.14, 0.16),
	]
	(get_node("Background") as Polygon2D).color = colors[stage - 1]
	(get_node("Floor/Surface") as Polygon2D).color = colors[stage - 1].lightened(0.24)
	(get_node("Platform/Surface") as Polygon2D).color = colors[stage - 1].lightened(0.4)


func _build_exit_gate() -> void:
	exit_gate = Node2D.new()
	exit_gate.name = "LevelExit"
	exit_gate.position = Vector2(1710.0, 610.0)
	add_child(exit_gate)

	var glow := Polygon2D.new()
	glow.name = "ExitGlow"
	glow.color = Color(0.25, 0.9, 0.82, 0.3)
	glow.polygon = PackedVector2Array(
		[
			Vector2(-42, 46),
			Vector2(-42, -44),
			Vector2(-28, -62),
			Vector2(28, -62),
			Vector2(42, -44),
			Vector2(42, 46),
		]
	)
	exit_gate.add_child(glow)

	var frame := Polygon2D.new()
	frame.name = "ExitFrame"
	frame.color = Color(0.42, 0.8, 0.78)
	frame.polygon = PackedVector2Array(
		[
			Vector2(-34, 48),
			Vector2(-34, -42),
			Vector2(-23, -54),
			Vector2(23, -54),
			Vector2(34, -42),
			Vector2(34, 48),
			Vector2(23, 48),
			Vector2(23, -36),
			Vector2(17, -43),
			Vector2(-17, -43),
			Vector2(-23, -36),
			Vector2(-23, 48),
		]
	)
	exit_gate.add_child(frame)

	var portal := Polygon2D.new()
	portal.name = "Portal"
	portal.color = Color(0.25, 0.78, 0.76, 0.55)
	portal.polygon = PackedVector2Array(
		[
			Vector2(-20, 45),
			Vector2(-20, -35),
			Vector2(-14, -40),
			Vector2(14, -40),
			Vector2(20, -35),
			Vector2(20, 45),
		]
	)
	exit_gate.add_child(portal)

	exit_label = Label.new()
	exit_label.name = "ExitLabel"
	exit_label.text = "EXIT"
	exit_label.position = Vector2(-32, -82)
	exit_label.add_theme_font_size_override("font_size", 18)
	exit_label.add_theme_color_override("font_color", Color(0.65, 1.0, 0.9))
	exit_gate.add_child(exit_label)


func _refresh_exit_gate() -> void:
	if not is_instance_valid(exit_gate):
		return
	var ready_to_exit: bool = _can_leave_stage()
	exit_label.text = "EXIT" if ready_to_exit else "CLEAR AREA"
	var portal := exit_gate.get_node("Portal") as Polygon2D
	portal.color = (Color(0.25, 0.9, 0.82, 0.7) if ready_to_exit else Color(0.45, 0.35, 0.3, 0.65))


func _can_leave_stage() -> bool:
	if not get_tree().get_nodes_in_group("enemies").is_empty():
		return false
	if tutorial_stage == 3:
		for aura in ["vision", "shield", "silencing"]:
			if AuraProgression.levels[aura] < 1 or not tutorial_auras_used[aura]:
				return false
	return true


func _on_player_aura_activated(aura: String) -> void:
	if tutorial_stage == 3 and tutorial_auras_used.has(aura):
		tutorial_auras_used[aura] = true
		_refresh_exit_gate()


func _on_aura_upgraded(_aura: String, _level: int) -> void:
	_refresh_exit_gate()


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
	remaining_encounters = maxi(0, remaining_encounters - 1)
	_refresh_exit_gate()


func _advance_level() -> void:
	if campaign_complete:
		return
	if tutorial_stage > 0:
		if not _can_leave_stage():
			player_message.emit("Defeat the enemies and complete the training before exiting.")
			return
		if tutorial_stage < 3:
			_start_tutorial(tutorial_stage + 1)
			return
		tutorial_stage = 0
		player_message.emit("AURA training complete. Your 150-level voyage begins!")
		_start_level(1)
		return
	if current_level >= MAX_LEVEL:
		campaign_complete = true
		player_message.emit("Campaign complete! Julian Loki and the God of All Crown have fallen.")
		return
	_start_level(current_level + 1)


func _process(_delta: float) -> void:
	if campaign_complete:
		return
	locked_message_cooldown = maxf(0.0, locked_message_cooldown - _delta)
	_refresh_exit_gate()
	var player := get_node("Player") as AuraPlayer
	if player.global_position.x >= exit_gate.global_position.x - 26.0:
		if _can_leave_stage():
			_advance_level()
		elif locked_message_cooldown == 0.0:
			locked_message_cooldown = 2.0
			player_message.emit("The exit is sealed. " + _exit_requirement())


func _exit_requirement() -> String:
	if not get_tree().get_nodes_in_group("enemies").is_empty():
		return "Defeat every enemy first."
	if tutorial_stage == 3:
		return "Upgrade and activate Vision, Shield, and Silencing AURA."
	return "Reach the glowing exit."
