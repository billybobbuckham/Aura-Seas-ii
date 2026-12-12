extends Node2D

const MAX_LEVEL: int = 150
const FLOOR_Y: float = 600.0
const PLAYER_SPEED: float = 220.0
const JUMP_SPEED: float = -390.0
const GRAVITY: float = 1050.0
const BOSS_LEVELS: Array[int] = [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120, 130, 140, 150]
const BOSS_NAMES: Array[String] = [
	"Tidehook Corsair",
	"Leviathan of the Trench",
	"Stormwake Captain",
	"Reef-Crowned Witch",
	"Ash Armada Commodore",
	"Ironclad Harpooner",
	"Hard Light Master",
	"Rust God",
	"Clock King",
	"The Maw of the Last Tide",
	"Captain DreadKlaus",
	"Mysterioso Von Hope",
	"MF DINO",
	"KunoKuri Plasma",
	"Julian Loki",
]
const BOSS_TITLES: Array[String] = [
	"The Hook of the Open Sea",
	"Breaker of Ships",
	"The Squall-Sailing Raider",
	"Keeper of the Sunken Garden",
	"Scourge of the Ember Strait",
	"The Unbroken Pursuer",
	"Architect of the Prism Fleet",
	"The Corrosion Sovereign",
	"Lord of the Lost Hour",
	"Sovereign of the Deep",
	"The Hook-Handed Bulwark",
	"The Unseen Trickster",
	"The Ten-Second Raptor",
	"Master of All Three AURAs",
	"Bearer of the God of All Crown",
]
const BOSS_MECHANICS: Array[String] = [
	"hook_volley",
	"undertow_burst",
	"storm_volley",
	"reef_bloom",
	"ember_barrage",
	"iron_barrage",
	"light_lances",
	"rust_spike_burst",
	"time_lock",
	"last_tide",
	"dread_hook",
	"illusion",
	"raptor_form",
	"aura_mastery",
	"dragon_crown",
]
const ZONE_NAMES: Array[String] = [
	"Wreckwater Coast",
	"Leviathan Trench",
	"Stormwake Sky Isles",
	"Sunken Coral Gardens",
	"Ember Strait",
	"Iron Shoals",
	"Prism Fleet Bastion",
	"Corroded Sovereign Ruins",
	"Clockwork Atoll",
	"The Last Tide Abyss",
	"DreadKlaus' Hooked Dreadnought",
	"Hall of False Horizons",
	"Raptor Wilds",
	"Plasma Sanctum",
	"God of All Crown Summit",
]
const ZONE_COLORS: Array[Color] = [
	Color(0.04, 0.13, 0.21),
	Color(0.015, 0.025, 0.12),
	Color(0.09, 0.11, 0.23),
	Color(0.025, 0.19, 0.18),
	Color(0.16, 0.055, 0.045),
	Color(0.09, 0.12, 0.15),
	Color(0.035, 0.095, 0.17),
	Color(0.14, 0.065, 0.04),
	Color(0.06, 0.07, 0.18),
	Color(0.025, 0.025, 0.11),
	Color(0.11, 0.1, 0.12),
	Color(0.1, 0.035, 0.18),
	Color(0.055, 0.15, 0.08),
	Color(0.025, 0.1, 0.17),
	Color(0.13, 0.025, 0.045),
]

var player_node: Node2D
var player_body: Polygon2D
var shield_visual: Polygon2D
var hud: Label
var message_label: Label
var enemies: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
var illusions: Array[Dictionary] = []
var level: int = 1
var xp: int = 0
var aura_levels: Dictionary = {"vision": 0, "shield": 0, "silencing": 0}
var hearts: int = 5
var player_velocity: Vector2 = Vector2.ZERO
var move_slow_seconds: float = 0.0
var move_slow_multiplier: float = 1.0
var hit_invulnerability: float = 0.0
var attack_cooldown: float = 0.0
var vision_cooldown: float = 0.0
var shield_cooldown: float = 0.0
var silencing_cooldown: float = 0.0
var shield_seconds: float = 0.0
var shield_hits: int = 0
var message_seconds: float = 0.0
var pending_level_advance: bool = false
var campaign_complete: bool = false


func _ready() -> void:
	_build_world()
	_start_level(1)
	_refresh_hud()


func _build_world() -> void:
	var background := Polygon2D.new()
	background.name = "Background"
	background.polygon = PackedVector2Array(
		[
			Vector2(-10000, -2000),
			Vector2(10000, -2000),
			Vector2(10000, FLOOR_Y),
			Vector2(-10000, FLOOR_Y),
		]
	)
	background.color = ZONE_COLORS[0]
	add_child(background)

	var floor := Polygon2D.new()
	floor.name = "Floor"
	floor.position.y = FLOOR_Y
	floor.polygon = PackedVector2Array(
		[Vector2(-10000, 0), Vector2(10000, 0), Vector2(10000, 300), Vector2(-10000, 300)]
	)
	floor.color = Color(0.13, 0.31, 0.32)
	add_child(floor)

	var platform := Polygon2D.new()
	platform.name = "Platform"
	platform.position = Vector2(300, FLOOR_Y - 100)
	platform.polygon = PackedVector2Array(
		[Vector2(-110, 0), Vector2(110, 0), Vector2(110, 18), Vector2(-110, 18)]
	)
	platform.color = Color(0.21, 0.43, 0.45)
	add_child(platform)

	player_node = Node2D.new()
	player_node.name = "Player"
	player_node.position = Vector2(160, FLOOR_Y - 26)
	add_child(player_node)

	player_body = _polygon(
		player_node,
		PackedVector2Array(
			[
				Vector2(-12, -22),
				Vector2(12, -22),
				Vector2(14, -10),
				Vector2(12, 22),
				Vector2(-12, 22),
				Vector2(-14, -10),
			]
		),
		Color(0.26, 0.78, 0.92)
	)
	shield_visual = _polygon(
		player_node,
		PackedVector2Array(
			[
				Vector2(-25, -2),
				Vector2(-21, -13),
				Vector2(-15, -13),
				Vector2(-11, -2),
				Vector2(-15, 9),
				Vector2(-21, 9),
			]
		),
		Color(0.45, 0.95, 1.0, 0.9)
	)
	shield_visual.visible = false
	var other_hand := _polygon(
		player_node,
		PackedVector2Array(
			[
				Vector2(11, -2),
				Vector2(15, -13),
				Vector2(21, -13),
				Vector2(25, -2),
				Vector2(21, 9),
				Vector2(15, 9),
			]
		),
		Color(0.45, 0.95, 1.0, 0.9)
	)
	other_hand.name = "OtherHandAura"
	other_hand.visible = false

	var camera := Camera2D.new()
	camera.position = Vector2(0, -45)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	player_node.add_child(camera)
	camera.make_current()

	var ui := CanvasLayer.new()
	add_child(ui)
	hud = Label.new()
	hud.position = Vector2(16, 12)
	hud.add_theme_font_size_override("font_size", 17)
	ui.add_child(hud)
	message_label = Label.new()
	message_label.position = Vector2(16, 145)
	message_label.add_theme_font_size_override("font_size", 19)
	message_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	ui.add_child(message_label)


func _physics_process(delta: float) -> void:
	if campaign_complete:
		return

	var direction: float = (
		float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))
		- float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	)
	move_slow_seconds = maxf(0.0, move_slow_seconds - delta)
	if move_slow_seconds == 0.0:
		move_slow_multiplier = 1.0
	hit_invulnerability = maxf(0.0, hit_invulnerability - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	vision_cooldown = maxf(0.0, vision_cooldown - delta)
	shield_cooldown = maxf(0.0, shield_cooldown - delta)
	silencing_cooldown = maxf(0.0, silencing_cooldown - delta)
	shield_seconds = maxf(0.0, shield_seconds - delta)
	if shield_seconds == 0.0:
		shield_hits = 0
		shield_visual.visible = false
		(get_node("Player/OtherHandAura") as Polygon2D).visible = false

	player_velocity.x = move_toward(
		player_velocity.x, direction * PLAYER_SPEED * move_slow_multiplier, 1600.0 * delta
	)
	if player_node.position.y < FLOOR_Y - 26:
		player_velocity.y += GRAVITY * delta
	else:
		player_node.position.y = FLOOR_Y - 26
		player_velocity.y = 0.0
	player_node.position += player_velocity * delta
	player_node.position.x = clampf(player_node.position.x, -9000.0, 9000.0)

	_update_enemies(delta)
	_update_projectiles(delta)
	_update_illusions(delta)
	message_seconds = maxf(0.0, message_seconds - delta)
	if message_seconds == 0.0:
		message_label.text = ""
	_refresh_hud()


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_Z:
			if player_node.position.y >= FLOOR_Y - 27:
				player_velocity.y = JUMP_SPEED
		KEY_X:
			_attack()
		KEY_C:
			_use_vision()
		KEY_V:
			_use_shield()
		KEY_B:
			_use_silencing()
		KEY_U:
			_upgrade("vision")
		KEY_I:
			_upgrade("shield")
		KEY_O:
			_upgrade("silencing")


func _start_level(new_level: int) -> void:
	level = new_level
	_apply_theme()
	for enemy in enemies:
		if is_instance_valid(enemy["node"]):
			enemy["node"].queue_free()
	enemies.clear()
	for projectile in projectiles:
		if is_instance_valid(projectile["node"]):
			projectile["node"].queue_free()
	projectiles.clear()

	if level in BOSS_LEVELS:
		var boss_index: int = BOSS_LEVELS.find(level)
		var boss: Dictionary = _make_enemy(
			BOSS_NAMES[boss_index],
			player_node.position + Vector2(310, 0),
			level / 10,
			true,
			boss_index
		)
		enemies.append(boss)
		_show_message(
			"BOSS LEVEL %d — %s: %s" % [level, BOSS_NAMES[boss_index], BOSS_TITLES[boss_index]]
		)
	else:
		var count: int = mini(5, 2 + floori(float(level - 1) / 25.0))
		var rank: int = clampi(1 + floori(float(level - 1) / 10.0), 1, 15)
		for index in range(count):
			var raider: Dictionary = _make_enemy(
				"Raider %d" % (index + 1),
				player_node.position + Vector2(250 + index * 110, 0),
				rank,
				false
			)
			enemies.append(raider)
		_show_message("Level %d — defeat the raiders to advance." % level)
	pending_level_advance = false


func _make_enemy(
	enemy_name: String, position: Vector2, rank: int, is_boss: bool, boss_index: int = -1
) -> Dictionary:
	var node := Node2D.new()
	node.name = enemy_name
	node.position = position
	add_child(node)
	var points := PackedVector2Array(
		[
			Vector2(-17, -24),
			Vector2(17, -24),
			Vector2(17, 24),
			Vector2(-17, 24),
		]
	)
	var color := Color(0.85, 0.37, 0.3)
	var mental: int = 100 * rank
	var maximum_health: int = 60 * rank
	var damage: int = 8 * rank
	var special: String = ""
	if is_boss:
		maximum_health = 350 + level * 45
		mental = 250 + level * 20
		damage = 14 + level
		special = BOSS_MECHANICS[boss_index]
		color = _boss_color(boss_index)
		if boss_index == 10:
			node.scale = Vector2(1.55, 1.35)
		elif boss_index == 14:
			node.scale = Vector2(1.3, 1.2)
	var body := _polygon(node, points, color)
	if boss_index == 12:
		body.polygon = PackedVector2Array(
			[
				Vector2(-35, -22),
				Vector2(-18, -38),
				Vector2(11, -30),
				Vector2(39, -14),
				Vector2(27, -2),
				Vector2(42, 8),
				Vector2(15, 11),
				Vector2(6, 34),
				Vector2(-9, 15),
				Vector2(-33, 22),
			]
		)
	var tag := Label.new()
	tag.text = enemy_name
	tag.position = Vector2(-60, -68)
	tag.add_theme_font_size_override("font_size", 15)
	node.add_child(tag)
	return {
		"name": enemy_name,
		"node": node,
		"body": body,
		"health": maximum_health,
		"max_health": maximum_health,
		"mental": mental,
		"damage": damage,
		"rank": rank,
		"is_boss": is_boss,
		"boss_index": boss_index,
		"special": special,
		"status": "",
		"status_time": 0.0,
		"attack_time": 1.0,
		"special_time": 2.5,
		"shield_time": 0.0,
		"shield_recharge": 0.0,
		"raptor_time": 0.0,
		"raptor_attack": 0.0,
		"final_phase": false,
	}


func _update_enemies(delta: float) -> void:
	for index in range(enemies.size() - 1, -1, -1):
		var enemy: Dictionary = enemies[index]
		var node: Node2D = enemy["node"]
		if not is_instance_valid(node):
			enemies.remove_at(index)
			continue
		enemy["status_time"] = maxf(0.0, enemy["status_time"] - delta)
		if enemy["status_time"] == 0.0:
			enemy["status"] = ""
		enemy["attack_time"] = maxf(0.0, enemy["attack_time"] - delta)
		enemy["special_time"] = maxf(0.0, enemy["special_time"] - delta)
		enemy["shield_time"] = maxf(0.0, enemy["shield_time"] - delta)
		enemy["shield_recharge"] = maxf(0.0, enemy["shield_recharge"] - delta)
		enemy["raptor_time"] = maxf(0.0, enemy["raptor_time"] - delta)
		enemy["raptor_attack"] = maxf(0.0, enemy["raptor_attack"] - delta)

		var difference: float = player_node.position.x - node.position.x
		var distance: float = absf(difference)
		var frozen: bool = enemy["status"] in ["freeze", "stun"]
		if not frozen and distance > 46.0:
			var speed: float = 75.0 * (0.5 if enemy["status"] == "slow" else 1.0)
			if enemy["raptor_time"] > 0.0:
				speed *= 1.8
			node.position.x += signf(difference) * speed * delta
		elif distance <= 46.0 and enemy["attack_time"] == 0.0:
			enemy["attack_time"] = 1.2 if not enemy["is_boss"] else 1.45
			_take_hit(enemy["damage"])

		if enemy["special"] == "raptor_form":
			_update_raptor(enemy)
		if enemy["is_boss"] and enemy["special_time"] == 0.0 and distance <= 720.0 and not frozen:
			_boss_attack(enemy)

	if enemies.is_empty() and not pending_level_advance and not campaign_complete:
		pending_level_advance = true
		call_deferred("_advance_level")


func _update_raptor(enemy: Dictionary) -> void:
	var body: Polygon2D = enemy["body"]
	if enemy["raptor_time"] > 0.0:
		if (
			enemy["raptor_attack"] == 0.0
			and player_node.position.distance_to(enemy["node"].position) <= 120.0
		):
			enemy["raptor_attack"] = 1.8
			_take_hit(enemy["damage"])
			_show_message("MF DINO's raptor claws strike!")
	elif body.polygon.size() != 4:
		body.polygon = PackedVector2Array(
			[Vector2(-17, -24), Vector2(17, -24), Vector2(17, 24), Vector2(-17, 24)]
		)


func _advance_level() -> void:
	if level >= MAX_LEVEL:
		campaign_complete = true
		_show_message("Campaign complete! Julian Loki and the God of All Crown have fallen.")
		return
	_start_level(level + 1)


func _apply_theme() -> void:
	var zone_index: int = clampi(ceili(float(level) / 10.0) - 1, 0, 14)
	(get_node("Background") as Polygon2D).color = ZONE_COLORS[zone_index]
	(get_node("Floor") as Polygon2D).color = ZONE_COLORS[zone_index].lightened(0.25)
	(get_node("Platform") as Polygon2D).color = ZONE_COLORS[zone_index].lightened(0.4)


func _boss_attack(enemy: Dictionary) -> void:
	var index: int = enemy["boss_index"]
	var node: Node2D = enemy["node"]
	var target: Vector2 = player_node.position - node.position
	var aim: Vector2 = target.normalized()
	enemy["special_time"] = maxf(2.4, 5.0 - float(level) * 0.012)
	match enemy["special"]:
		"rust_spike_burst":
			_slow_player(2.7, 0.45)
			_fire_volley(node.position, aim, "rust_spike", 5, 28.0, 285.0)
			_show_message("Rust God slows you, then unleashes spike-like rust blasts!")
		"time_lock":
			_slow_player(3.2, 0.35)
			_fire_volley(node.position, aim, "clock_shard", 3, 22.0, 320.0)
			_show_message("Clock King steals your tempo and fires clock shards!")
		"light_lances":
			_fire_volley(node.position, aim, "light_lance", 4, 18.0, 380.0)
			_show_message("Hard Light Master forms a volley of piercing light!")
		"undertow_burst":
			_slow_player(1.8, 0.55)
			_fire_volley(node.position, aim, "wave", 3, 18.0, 265.0)
		"storm_volley":
			_fire_volley(node.position, aim, "storm", 5, 20.0, 305.0)
		"reef_bloom":
			_fire_radial(node.position, "coral", 7, 260.0)
		"ember_barrage":
			_fire_volley(node.position, aim, "ember", 4, 18.0, 300.0)
		"iron_barrage":
			_fire_volley(node.position, aim, "iron", 3, 21.0, 245.0)
		"last_tide":
			_slow_player(2.0, 0.5)
			_fire_radial(node.position, "wave", 9, 300.0)
			_show_message("The Maw of the Last Tide unleashes its final surge!")
		"dread_hook":
			_activate_boss_shield(enemy, 3.2, 8.0)
			_fire_volley(node.position, aim, "hook", 3, 20.0, 340.0)
			_show_message("Captain DreadKlaus swings his great hook!")
		"illusion":
			_spawn_illusions(node.position, enemy["body"].color)
			_fire_volley(node.position, aim, "illusion", 5, 18.0, 330.0)
			_show_message("Mysterioso Von Hope splits into a storm of illusions!")
		"raptor_form":
			enemy["raptor_time"] = 10.0
			enemy["special_time"] = 14.0
			enemy["body"].polygon = PackedVector2Array(
				[
					Vector2(-35, -22),
					Vector2(-18, -38),
					Vector2(11, -30),
					Vector2(39, -14),
					Vector2(27, -2),
					Vector2(42, 8),
					Vector2(15, 11),
					Vector2(6, 34),
					Vector2(-9, 15),
					Vector2(-33, 22),
				]
			)
			_show_message("MF DINO transforms into a raptor for 10 seconds!")
		"aura_mastery":
			_activate_boss_shield(enemy, 3.5, 7.0)
			_slow_player(2.0, 0.45)
			_fire_volley(node.position, aim, "light_lance", 5, 15.0, 390.0)
			_show_message("KunoKuri Plasma combines Vision, Shield, and Silencing AURA!")
		"dragon_crown":
			if enemy["final_phase"]:
				_fire_radial(node.position, "dragon_flame", 8, 270.0)
				_show_message("Julian Loki's crown releases a ring of dragonfire!")
			else:
				_slow_player(1.5, 0.55)
				_fire_volley(node.position, aim, "dragon_flame", 6, 23.0, 360.0)
				_show_message("Julian Loki breathes dragonfire from the God of All Crown!")
			enemy["final_phase"] = not enemy["final_phase"]
		_:
			_fire_volley(node.position, aim, "hook", 3, 16.0, 300.0)
			_show_message("%s launches an attack!" % enemy["name"])


func _activate_boss_shield(enemy: Dictionary, duration: float, cooldown: float) -> void:
	if enemy["shield_recharge"] > 0.0:
		return
	enemy["shield_time"] = duration
	enemy["shield_recharge"] = cooldown
	enemy["body"].color = Color(0.55, 0.82, 1.0)


func _fire_volley(
	origin: Vector2, aim: Vector2, kind: String, count: int, angle_step: float, speed: float
) -> void:
	for index in range(count):
		var offset: float = (float(index) - float(count - 1) / 2.0) * deg_to_rad(angle_step)
		_spawn_projectile(origin, aim.rotated(offset) * speed, kind)


func _fire_radial(origin: Vector2, kind: String, count: int, speed: float) -> void:
	for index in range(count):
		var angle: float = TAU * float(index) / count
		_spawn_projectile(origin, Vector2.RIGHT.rotated(angle) * speed, kind)


func _spawn_projectile(origin: Vector2, velocity: Vector2, kind: String) -> void:
	var points := PackedVector2Array(
		[Vector2(-10, -10), Vector2(10, -10), Vector2(10, 10), Vector2(-10, 10)]
	)
	if kind == "rust_spike" or kind == "light_lance" or kind == "claw":
		points = PackedVector2Array([Vector2(-8, 10), Vector2(0, -16), Vector2(8, 10)])
	var color := Color(0.25, 0.83, 0.9)
	match kind:
		"rust_spike":
			color = Color(0.7, 0.27, 0.12)
		"light_lance":
			color = Color(0.55, 0.9, 1.0)
		"clock_shard":
			color = Color(0.98, 0.78, 0.32)
		"hook":
			color = Color(0.68, 0.72, 0.79)
		"ember", "dragon_flame":
			color = Color(1.0, 0.32, 0.1)
		"illusion":
			color = Color(0.74, 0.45, 0.96)
		"claw":
			color = Color(0.55, 0.82, 0.31)
		"coral":
			color = Color(0.96, 0.32, 0.63)
		"storm":
			color = Color(0.64, 0.74, 1.0)
	var shot := _polygon(self, points, color)
	shot.position = origin + Vector2(0, -24)
	projectiles.append({"node": shot, "velocity": velocity, "life": 4.0, "kind": kind})


func _update_projectiles(delta: float) -> void:
	for index in range(projectiles.size() - 1, -1, -1):
		var shot: Dictionary = projectiles[index]
		var node: Polygon2D = shot["node"]
		shot["life"] -= delta
		node.position += shot["velocity"] * delta
		if node.position.distance_to(player_node.position) < 27.0:
			_take_hit(1)
			shot["life"] = 0.0
		if shot["life"] <= 0.0:
			node.queue_free()
			projectiles.remove_at(index)


func _spawn_illusions(origin: Vector2, color: Color) -> void:
	for offset in [-130.0, 130.0]:
		var decoy := _polygon(
			self,
			PackedVector2Array(
				[
					Vector2(-17, -24),
					Vector2(17, -24),
					Vector2(17, 24),
					Vector2(-17, 24),
				]
			),
			Color(color.r, color.g, color.b, 0.6)
		)
		decoy.position = origin + Vector2(offset, 0)
		illusions.append({"node": decoy, "life": 1.25})


func _update_illusions(delta: float) -> void:
	for index in range(illusions.size() - 1, -1, -1):
		var illusion: Dictionary = illusions[index]
		illusion["life"] -= delta
		var node: Polygon2D = illusion["node"]
		node.modulate.a = clampf(illusion["life"] / 1.25, 0.0, 1.0)
		if illusion["life"] <= 0.0:
			node.queue_free()
			illusions.remove_at(index)


func _attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.35
	var index: int = _nearest_enemy(72.0)
	if index < 0:
		_show_message("Your strike found no target.")
		return
	var damage: int = 20
	if shield_seconds > 0.0:
		damage = roundi(damage * (1.0 + aura_levels["shield"] * 0.05))
	_damage_enemy(index, damage)


func _use_vision() -> void:
	if vision_cooldown > 0.0:
		_show_message("Vision AURA recharges in %d seconds." % ceili(vision_cooldown))
		return
	var index: int = _nearest_enemy(420.0)
	if index < 0:
		_show_message("Vision AURA finds no enemy nearby.")
		return
	var enemy: Dictionary = enemies[index]
	vision_cooldown = 10.0
	var details: String = enemy["name"]
	if aura_levels["vision"] >= 1:
		details += "\nHealth: %d / %d" % [enemy["health"], enemy["max_health"]]
	if aura_levels["vision"] >= 2:
		details += "\nAttack: %d" % enemy["damage"]
	if aura_levels["vision"] >= 3:
		details += "\nMental Points: %d" % enemy["mental"]
	if aura_levels["vision"] >= 4 and enemy["is_boss"]:
		details += "\nAURA mastery: revealed"
	_show_message(details)


func _use_shield() -> void:
	if aura_levels["shield"] <= 0:
		_show_message("Unlock Shield AURA with I after earning 1,000 XP.")
		return
	if shield_cooldown > 0.0:
		_show_message("Shield AURA recharges in %d seconds." % ceili(shield_cooldown))
		return
	shield_seconds = 5.0
	shield_cooldown = 10.0
	shield_hits = 1 + aura_levels["shield"]
	shield_visual.visible = true
	(get_node("Player/OtherHandAura") as Polygon2D).visible = true
	_show_message("Shield AURA active for 5 seconds; blocks %d hits." % shield_hits)


func _use_silencing() -> void:
	if aura_levels["silencing"] <= 0:
		_show_message("Unlock Silencing AURA with O after earning 1,000 XP.")
		return
	if silencing_cooldown > 0.0:
		_show_message("Silencing AURA recharges in %d seconds." % ceili(silencing_cooldown))
		return
	var index: int = _nearest_enemy(300.0)
	if index < 0:
		_show_message("No enemy is within Silencing AURA range.")
		return
	var enemy: Dictionary = enemies[index]
	silencing_cooldown = 10.0
	var mental_power: int = aura_levels["silencing"] * 100
	var ratio: float = float(mental_power) / maxf(1.0, float(enemy["mental"]))
	var effect: String = "none"
	if ratio >= 1.5:
		effect = "stun"
	elif ratio >= 1.0:
		effect = "freeze"
	elif ratio >= 0.5:
		effect = "slow"
	match effect:
		"slow":
			enemy["status"] = "slow"
			enemy["status_time"] = 3.0
			_show_message("%s slowed for 3 seconds." % enemy["name"])
		"freeze":
			enemy["status"] = "freeze"
			enemy["status_time"] = 1.25
			_show_message("%s frozen momentarily." % enemy["name"])
		"stun":
			enemy["status"] = "stun"
			enemy["status_time"] = 2.0
			_damage_enemy(index, 20 + aura_levels["silencing"] * 10)
			_show_message("%s stunned by Silencing AURA!" % enemy["name"])
		_:
			_show_message(
				"%s resisted Silencing AURA (%d Mental Points)." % [enemy["name"], enemy["mental"]]
			)


func _upgrade(aura: String) -> void:
	var cost: int = 1000 * (aura_levels[aura] + 1)
	if xp < cost:
		_show_message("%d XP needed for the next %s AURA upgrade." % [cost, aura.capitalize()])
		return
	xp -= cost
	aura_levels[aura] += 1
	_show_message("%s AURA upgraded to level %d." % [aura.capitalize(), aura_levels[aura]])


func _take_hit(amount: int) -> void:
	if amount <= 0 or hit_invulnerability > 0.0:
		return
	hit_invulnerability = 0.75
	if shield_seconds > 0.0 and shield_hits > 0:
		shield_hits -= 1
		_show_message("Shield AURA absorbed the hit. %d blocks remain." % shield_hits)
		return
	hearts -= 1
	if hearts <= 0:
		hearts = 5
		player_node.position = Vector2(160, FLOOR_Y - 26)
		player_velocity = Vector2.ZERO
		hit_invulnerability = 0.0
		_show_message("All five hearts lost! Returned to the starting point.")


func _damage_enemy(index: int, amount: int) -> void:
	if index < 0 or index >= enemies.size():
		return
	var enemy: Dictionary = enemies[index]
	var damage: int = amount
	if enemy["shield_time"] > 0.0:
		damage = maxi(1, roundi(float(damage) * 0.35))
	enemy["health"] = maxi(0, enemy["health"] - damage)
	if enemy["health"] > 0:
		return
	if enemy["is_boss"]:
		xp += 1500 + level * 100
	else:
		xp += 500 * enemy["rank"]
	enemy["node"].queue_free()
	enemies.remove_at(index)


func _nearest_enemy(max_distance: float) -> int:
	var nearest_index: int = -1
	var nearest_distance: float = max_distance
	for index in range(enemies.size()):
		var distance: float = player_node.position.distance_to(enemies[index]["node"].position)
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest_index = index
	return nearest_index


func _slow_player(duration: float, multiplier: float) -> void:
	if duration >= move_slow_seconds:
		move_slow_seconds = duration
		move_slow_multiplier = clampf(multiplier, 0.2, 1.0)


func _boss_color(index: int) -> Color:
	var colors: Array[Color] = [
		Color(0.2, 0.72, 0.76),
		Color(0.3, 0.44, 0.76),
		Color(0.62, 0.71, 0.94),
		Color(0.96, 0.38, 0.63),
		Color(1.0, 0.43, 0.12),
		Color(0.64, 0.72, 0.75),
		Color(0.42, 0.88, 1.0),
		Color(0.9, 0.39, 0.17),
		Color(1.0, 0.78, 0.32),
		Color(0.42, 0.48, 0.8),
		Color(0.73, 0.75, 0.8),
		Color(0.83, 0.58, 1.0),
		Color(0.62, 0.85, 0.33),
		Color(0.3, 0.97, 0.95),
		Color(1.0, 0.35, 0.15),
	]
	return colors[index]


func _polygon(parent: Node, points: PackedVector2Array, color: Color) -> Polygon2D:
	var shape := Polygon2D.new()
	shape.polygon = points
	shape.color = color
	parent.add_child(shape)
	return shape


func _refresh_hud() -> void:
	if hud == null:
		return
	var zone_index: int = clampi(ceili(float(level) / 10.0) - 1, 0, 14)
	var level_text: String = "LEVEL %d / %d — %s" % [level, MAX_LEVEL, ZONE_NAMES[zone_index]]
	if level in BOSS_LEVELS:
		var boss_index: int = BOSS_LEVELS.find(level)
		level_text += " — BOSS: %s" % BOSS_NAMES[boss_index]
	if campaign_complete:
		level_text = "CAMPAIGN COMPLETE"
	hud.text = (
		"%s\nHearts: %s    XP: %d\n" % [level_text, "♥".repeat(hearts) + "♡".repeat(5 - hearts), xp]
		+ (
			"AURAs: Vision %d (U) | Shield %d (I) | Silencing %d (O)\n"
			% [aura_levels["vision"], aura_levels["shield"], aura_levels["silencing"]]
		)
		+ (
			"Vision C (%ds) | Shield V (%ds, active %.1fs) | Silencing B (%ds)\n"
			% [
				ceili(vision_cooldown),
				ceili(shield_cooldown),
				shield_seconds,
				ceili(silencing_cooldown)
			]
		)
		+ "Move A/D or arrows | Jump Z | Attack X"
	)


func _show_message(text: String) -> void:
	if message_label == null:
		return
	message_label.text = text
	message_seconds = 3.0
