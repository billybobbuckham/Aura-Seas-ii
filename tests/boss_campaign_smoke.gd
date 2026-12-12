extends Node

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")

var test_failed: bool = false


func _ready() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_check(
		ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/menu.tscn",
		"The main menu should be the project's startup scene."
	)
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
	var completion_messages: Array[String] = []
	var final_campaign := AuraCampaign.new()
	final_campaign.current_level = AuraCampaign.MAX_LEVEL
	final_campaign.player_message.connect(
		func(message: String) -> void: completion_messages.append(message)
	)
	final_campaign._advance_level()
	_check(
		completion_messages.size() == 1 and completion_messages[0].contains("Julian Loki"),
		"Campaign completion should name the true final boss."
	)
	final_campaign.free()

	var player: AuraPlayer = load("res://scenes/player.tscn").instantiate() as AuraPlayer
	add_child(player)
	player.global_position = Vector2(1000.0, 0.0)
	_check(
		(player.get_node("CharacterSprite") as Sprite2D).texture.get_width() >= 256,
		"Player should use the illustrated four-pose sprite sheet."
	)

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

	var animation_enemy: AuraEnemy = ENEMY_SCENE.instantiate() as AuraEnemy
	animation_enemy.position = player.position + Vector2(45.0, 0.0)
	add_child(animation_enemy)
	await get_tree().process_frame
	player.attack_cooldown = 0.0
	player.attack()
	_check(
		(
			player.attack_slash.visible
			and (player.get_node("CharacterSprite") as Sprite2D).region_rect.position.x == 192.0
		),
		"Basic attack should play its slash animation pose."
	)
	await get_tree().create_timer(0.3).timeout
	_check(not player.attack_slash.visible, "Attack slash should finish its animation.")
	animation_enemy.queue_free()
	await get_tree().process_frame

	var campaign: AuraCampaign = load("res://scenes/main.tscn").instantiate() as AuraCampaign
	add_child(campaign)
	await get_tree().process_frame
	_check(
		campaign.tutorial_stage == 1 and campaign.current_level == 1,
		"Game should begin with a separate tutorial before campaign level 1."
	)
	campaign._advance_level()
	_check(campaign.tutorial_stage == 2, "First tutorial exit should open tutorial stage 2.")
	for training_enemy in get_tree().get_nodes_in_group("enemies"):
		(training_enemy as AuraEnemy).take_damage((training_enemy as AuraEnemy).health)
	await get_tree().process_frame
	campaign._advance_level()
	_check(campaign.tutorial_stage == 3, "Second tutorial exit should open tutorial stage 3.")
	for aura_name in ["vision", "shield", "silencing"]:
		AuraProgression.upgrade(aura_name)
		campaign._on_player_aura_activated(aura_name)
	for training_enemy in get_tree().get_nodes_in_group("enemies"):
		(training_enemy as AuraEnemy).take_damage((training_enemy as AuraEnemy).health)
	await get_tree().process_frame
	campaign._advance_level()
	_check(
		campaign.tutorial_stage == 0 and campaign.current_level == 1,
		"Completing three tutorial stages should start campaign level 1."
	)
	var first_stage_enemies: int = get_tree().get_nodes_in_group("enemies").size()
	_check(first_stage_enemies == 2, "Campaign level 1 should start with its own enemies.")

	var first_enemy: AuraEnemy = get_tree().get_nodes_in_group("enemies")[0] as AuraEnemy
	first_enemy.take_damage(first_enemy.health)
	await get_tree().process_frame
	_check(
		not campaign._can_leave_stage(),
		"Campaign exit should remain locked until every enemy is defeated."
	)
	for remaining_enemy in get_tree().get_nodes_in_group("enemies"):
		(remaining_enemy as AuraEnemy).take_damage((remaining_enemy as AuraEnemy).health)
	await get_tree().process_frame
	_check(
		campaign._can_leave_stage(), "Campaign exit should unlock after all enemies are defeated."
	)
	campaign._advance_level()
	_check(campaign.current_level == 2, "Using the open exit should advance one campaign level.")
	campaign.queue_free()
	await get_tree().process_frame

	player.global_position = Vector2(160.0, 610.0)
	player.health = player.max_health
	player.hit_invulnerability_seconds = 0.0
	player.take_damage(10)
	player.take_damage(10)
	_check(
		player.health == 4,
		"Overlapping hits should not remove multiple hearts during hit invulnerability."
	)
	player.health = player.max_health
	player.hit_invulnerability_seconds = 0.0
	for hit in range(4):
		player.hit_invulnerability_seconds = 0.0
		player.take_damage(10)
	_check(player.health == 1, "Player should lose one heart per unblocked hit.")
	player.hit_invulnerability_seconds = 0.0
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
	player.take_damage(10)
	_check(
		player.shield_hits_remaining == 2,
		"Overlapping hits should not drain multiple Shield AURA blocks."
	)

	var enemy: AuraEnemy = ENEMY_SCENE.instantiate() as AuraEnemy
	enemy.position = player.position + Vector2(30.0, 0.0)
	add_child(enemy)
	await get_tree().process_frame
	player.use_vision_aura()
	_check(player.vision_cooldown == 10.0, "Vision AURA should have a ten-second cooldown.")

	AuraProgression.levels["silencing"] = 1
	player.use_silencing_aura()
	_check(player.silencing_cooldown == 10.0, "Silencing AURA should have a ten-second cooldown.")

	var defeated_rewards: Array[int] = []
	var defeated_enemy: AuraEnemy = ENEMY_SCENE.instantiate() as AuraEnemy
	add_child(defeated_enemy)
	await get_tree().process_frame
	defeated_enemy.health = 1
	defeated_enemy.defeated.connect(func(reward: int) -> void: defeated_rewards.append(reward))
	defeated_enemy.take_damage(1)
	defeated_enemy.take_damage(1)
	_check(
		defeated_rewards.size() == 1, "Repeated damage to a defeated enemy must only award XP once."
	)
	var defeated_boss: AuraBoss = boss_scene.instantiate() as AuraBoss
	defeated_boss.configure(10, BossRoster.at_level(10))
	add_child(defeated_boss)
	await get_tree().process_frame
	defeated_boss.health = 1
	defeated_boss.defeated.connect(func(reward: int) -> void: defeated_rewards.append(reward))
	defeated_boss.take_damage(1)
	defeated_boss.take_damage(1)
	_check(
		defeated_rewards.size() == 2, "Repeated damage to a defeated boss must only award XP once."
	)

	if test_failed:
		await _cleanup_test_nodes()
		get_tree().quit(1)
		return
	print("Boss campaign and player AURA smoke tests passed.")
	await _cleanup_test_nodes()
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


func _cleanup_test_nodes() -> void:
	for child in get_children():
		child.queue_free()
	await get_tree().process_frame
