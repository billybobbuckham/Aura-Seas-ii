extends Node

var test_failed: bool = false


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_check(
		BossRoster.theme_for_level(1)["zone"] == BossRoster.theme_for_level(10)["zone"],
		"Levels 1–10 should share their first boss's region theme."
	)
	_check(
		BossRoster.theme_for_level(10)["zone"] != BossRoster.theme_for_level(11)["zone"],
		"Each ten-level region should use its own boss theme."
	)
	_check(
		BossRoster.theme_for_level(150)["zone"] == "God of All Crown Summit",
		"The final ten levels should use Julian Loki's region theme."
	)

	var player: AuraPlayer = load("res://scenes/player.tscn").instantiate() as AuraPlayer
	add_child(player)
	player.global_position = Vector2(1000.0, 0.0)

	var boss_scene: PackedScene = load("res://scenes/boss.tscn")
	var expected_levels: Array[int] = [
		10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120, 130, 140, 150
	]
	for level in expected_levels:
		var data: Dictionary = BossRoster.at_level(level)
		_check(not data.is_empty(), "Missing scheduled boss at level %d." % level)
		if data.is_empty():
			continue

		var boss: AuraBoss = boss_scene.instantiate() as AuraBoss
		boss.configure(level, data)
		add_child(boss)
		await get_tree().process_frame
		_check(
			boss.level_number == level and boss.health > 0 and boss.mental_points > 0,
			"Boss did not initialize correctly at level %d." % level
		)

		if level == 80:
			boss._use_special()
			_check(
				player.slow_multiplier <= 0.45 and player.slow_seconds >= 2.7,
				"Rust God did not apply its movement slow."
			)
			var spike_count: int = 0
			for child in get_children():
				if child is BossProjectile and child.projectile_kind == "rust_spike":
					spike_count += 1
			_check(spike_count == 5, "Rust God should launch five spike blasts.")
		elif level == 110:
			boss._use_special()
			_check(
				boss.boss_shield_seconds > 0.0 and boss.scale.x > 1.5,
				"Captain DreadKlaus should be large and activate advanced Shield AURA."
			)
			_check(_projectile_count("hook") == 3, "DreadKlaus should fire hook projectiles.")
		elif level == 120:
			boss._use_special()
			_check(boss.aura_mastery == "none", "Mysterioso should have no AURA.")
			_check(_projectile_count("illusion") == 5, "Mysterioso should attack with illusions.")
		elif level == 130:
			boss._use_special()
			_check(
				boss.raptor_seconds == 10.0 and boss.movement_speed_multiplier == 1.8,
				"MF DINO should transform into a raptor for ten seconds."
			)
		elif level == 140:
			boss._use_special()
			_check(
				boss.boss_shield_seconds > 0.0 and player.slow_seconds > 0.0,
				"KunoKuri Plasma should use Shield and Silencing AURA."
			)
			_check(
				_projectile_count("light_lance") == 5,
				"KunoKuri Plasma should use Vision AURA to aim a lance volley."
			)
		elif level == 150:
			boss._use_special()
			_check(
				boss.crown_visual.visible, "Julian Loki should appear with the God of All Crown."
			)
			_check(
				_projectile_count("dragon_flame") == 6, "Julian Loki should attack with dragonfire."
			)

		boss.queue_free()
		await get_tree().process_frame

	_check(
		expected_levels.size() == BossRoster.BOSSES.size(),
		"Bosses are not scheduled at every tenth level."
	)

	player.global_position = Vector2(160.0, 610.0)
	player.health = player.max_health
	for hit in range(4):
		player.take_damage(10)
	_check(player.health == 1, "Player should lose one heart per unblocked hit.")
	player.take_damage(10)
	_check(player.health == 5, "The fifth hit should trigger the five-heart knockout.")

	AuraProgression.levels["shield"] = 2
	player.use_shield_aura()
	_check(
		player.shield_seconds == 5.0 and player.shield_cooldown == 10.0,
		"Shield AURA should last five seconds and have a ten-second cooldown."
	)
	_check(
		player.shield_hands_aura.visible and player.shield_hits_remaining == 3,
		"Shield AURA visual or upgrade-based hit absorption is missing."
	)
	player.take_damage(10)
	_check(
		player.health == 5 and player.shield_hits_remaining == 2,
		"Active Shield AURA should absorb incoming hits."
	)

	var enemy: AuraEnemy = load("res://scenes/enemy.tscn").instantiate() as AuraEnemy
	enemy.position = player.position + Vector2(30.0, 0.0)
	add_child(enemy)
	await get_tree().process_frame
	player.use_vision_aura()
	_check(player.vision_cooldown == 10.0, "Vision AURA should have a ten-second cooldown.")

	AuraProgression.levels["silencing"] = 1
	player.use_silencing_aura()
	_check(player.silencing_cooldown == 10.0, "Silencing AURA should have a ten-second cooldown.")

	if test_failed:
		get_tree().quit(1)
		return
	print("Boss campaign and player AURA smoke tests passed.")
	get_tree().quit()


func _check(condition: bool, message: String) -> void:
	if not condition:
		test_failed = true
		push_error(message)


func _projectile_count(kind: String) -> int:
	var count: int = 0
	for child in get_children():
		if child is BossProjectile and child.projectile_kind == kind:
			count += 1
	return count
