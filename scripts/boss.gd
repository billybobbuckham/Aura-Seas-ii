class_name AuraBoss
extends AuraEnemy

const HUMANOID_POLYGON: PackedVector2Array = [
	Vector2(-23, -38),
	Vector2(0, -48),
	Vector2(23, -38),
	Vector2(29, -13),
	Vector2(25, 38),
	Vector2(-25, 38),
	Vector2(-29, -13),
]

const RAPTOR_POLYGON: PackedVector2Array = [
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

var boss_id: String = ""
var boss_title: String = ""
var mechanic: String = ""
var level_number: int = 10
var special_cooldown: float = 3.0
var aura_mastery: String = "standard"
var boss_shield_seconds: float = 0.0
var boss_shield_cooldown: float = 0.0
var boss_shield_damage_multiplier: float = 1.0
var raptor_seconds: float = 0.0
var raptor_attack_cooldown: float = 0.0
var final_attack_phase: bool = false
var body_visual: Polygon2D
var crown_visual: Polygon2D


func configure(level: int, data: Dictionary) -> void:
	level_number = level
	boss_id = data["id"]
	boss_title = data["title"]
	mechanic = data["mechanic"]
	aura_mastery = data.get("aura_mastery", "standard")
	name = data["name"]
	difficulty_rank = clampi(level / 10, 1, 10)
	if boss_id == "dreadklaus":
		scale = Vector2(1.55, 1.35)
	elif boss_id == "julian_loki":
		scale = Vector2(1.3, 1.2)


func _ready() -> void:
	super._ready()
	max_health = 350 + level_number * 45
	health = max_health
	mental_points = 250 + level_number * 20
	attack_damage = 14 + level_number
	special_cooldown = 2.5
	boss_shield_damage_multiplier = 0.35 if boss_id == "dreadklaus" else 0.5
	body_visual = get_node_or_null("Body") as Polygon2D
	character_sprite = get_node_or_null("CharacterSprite") as Sprite2D
	crown_visual = get_node_or_null("Crown") as Polygon2D
	if crown_visual != null:
		crown_visual.visible = boss_id == "julian_loki"

	_update_boss_visual()


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	special_cooldown = maxf(0.0, special_cooldown - delta)
	boss_shield_seconds = maxf(0.0, boss_shield_seconds - delta)
	boss_shield_cooldown = maxf(0.0, boss_shield_cooldown - delta)
	raptor_seconds = maxf(0.0, raptor_seconds - delta)
	raptor_attack_cooldown = maxf(0.0, raptor_attack_cooldown - delta)
	if mechanic == "raptor_form":
		_update_raptor_state()
	_update_boss_visual()
	if special_cooldown > 0.0 or target == null or not is_instance_valid(target):
		return
	if global_position.distance_to(target.global_position) > 720.0:
		return

	_use_special()
	if mechanic == "raptor_form" and raptor_seconds > 0.0:
		special_cooldown = 14.0
	else:
		special_cooldown = maxf(2.2, 5.5 - level_number * 0.02)


func take_damage(amount: int) -> void:
	if health <= 0:
		return
	var final_damage: int = maxi(0, amount)
	if boss_shield_seconds > 0.0:
		final_damage = maxi(1, roundi(final_damage * boss_shield_damage_multiplier))
	health = maxi(0, health - final_damage)
	if health == 0:
		defeated.emit(1500 + level_number * 100)
		queue_free()


func stats_readout(vision_level: int) -> String:
	var lines: PackedStringArray = [name, boss_title, "Boss — Level %d" % level_number]
	if vision_level >= 1:
		lines.append("Health: %d / %d" % [health, max_health])
	if vision_level >= 2:
		lines.append("Attack: %d" % attack_damage)
	if vision_level >= 3:
		lines.append("Mental Points: %d" % mental_points)
	if vision_level >= 4:
		lines.append("AURA mastery: %s" % aura_mastery.replace("_", " ").capitalize())
	return "\n".join(lines)


func _use_special() -> void:
	match mechanic:
		"rust_spike_burst":
			target.apply_movement_slow(2.7, 0.45)
			_fire_volley("rust_spike", 5, 17 + level_number / 5, 0.18, 285.0)
			target.status_message.emit(
				"Rust God slows you, then unleashes a spike-like rust blast!"
			)
		"time_lock":
			target.apply_movement_slow(3.2, 0.35)
			_fire_volley("clock_shard", 3, 22 + level_number / 5, 0.2, 320.0)
			target.status_message.emit("Clock King steals your tempo and fires clock shards!")
		"light_lances":
			_fire_volley("light_lance", 4, 20 + level_number / 5, 0.16, 380.0)
			target.status_message.emit("Hard Light Master forms a volley of piercing light!")
		"storm_volley":
			_fire_volley("storm", 5, 15 + level_number / 6, 0.24, 305.0)
			target.status_message.emit("%s calls down a storm volley." % name)
		"reef_bloom":
			_fire_radial_burst("coral", 7, 13 + level_number / 6, 260.0)
			target.status_message.emit("%s erupts in a bloom of coral shards." % name)
		"ember_barrage":
			_fire_volley("ember", 4, 18 + level_number / 6, 0.2, 300.0)
			target.status_message.emit("%s fires an ember barrage." % name)
		"iron_barrage":
			_fire_volley("iron", 3, 23 + level_number / 5, 0.14, 245.0)
			target.status_message.emit("%s launches heavy harpoon-blasts." % name)
		"undertow_burst":
			target.apply_movement_slow(1.8, 0.55)
			_fire_volley("wave", 3, 19 + level_number / 5, 0.2, 265.0)
			target.status_message.emit("%s drags the arena into a crushing undertow." % name)
		"last_tide":
			target.apply_movement_slow(2.0, 0.5)
			_fire_radial_burst("wave", 9, 25 + level_number / 4, 300.0)
			target.status_message.emit("The Maw of the Last Tide unleashes its final surge!")
		"dread_hook":
			_activate_boss_shield(3.2, 8.0, "Captain DreadKlaus raises his advanced Shield AURA!")
			_fire_volley("hook", 3, 30 + level_number / 4, 0.13, 340.0)
			target.status_message.emit("Captain DreadKlaus swings his great hook!")
		"illusion":
			_spawn_illusions()
			_fire_volley("illusion", 5, 25 + level_number / 5, 0.23, 330.0)
			target.status_message.emit("Mysterioso Von Hope splits into a storm of illusions!")
		"raptor_form":
			_begin_raptor_form()
		"aura_mastery":
			_activate_boss_shield(3.5, 7.0, "KunoKuri Plasma surrounds themself with Shield AURA!")
			target.apply_movement_slow(2.0, 0.45)
			_fire_volley("light_lance", 5, 26 + level_number / 5, 0.08, 390.0)
			target.status_message.emit(
				"KunoKuri Plasma combines Vision, Shield, and Silencing AURA!"
			)
		"dragon_crown":
			_use_dragon_crown_attack()
		_:
			_fire_volley("hook", 3, 16 + level_number / 6, 0.22, 300.0)
			target.status_message.emit("%s swings a spread of tidehooks." % name)


func _fire_volley(
	kind: String, count: int, hit_damage: int, angle_step: float, speed: float
) -> void:
	var aim: Vector2 = (target.global_position - global_position).normalized()
	for index in range(count):
		var offset: float = (float(index) - float(count - 1) / 2.0) * angle_step
		_spawn_projectile(kind, aim.rotated(offset) * speed, hit_damage)


func _fire_radial_burst(kind: String, count: int, hit_damage: int, speed: float) -> void:
	for index in range(count):
		var angle: float = TAU * float(index) / count
		_spawn_projectile(kind, Vector2.RIGHT.rotated(angle) * speed, hit_damage)


func _spawn_projectile(kind: String, travel_velocity: Vector2, hit_damage: int) -> void:
	var projectile := BossProjectile.new()
	projectile.global_position = global_position + Vector2(0.0, -24.0)
	projectile.configure(kind, travel_velocity, hit_damage, 1.0)
	get_tree().current_scene.add_child(projectile)


func _activate_boss_shield(duration: float, cooldown: float, message: String) -> void:
	if boss_shield_cooldown > 0.0:
		return
	boss_shield_seconds = duration
	boss_shield_cooldown = cooldown
	target.status_message.emit(message)


func _spawn_illusions() -> void:
	if body_visual == null:
		return
	for offset in [-130.0, 130.0]:
		var illusion := Polygon2D.new()
		illusion.polygon = body_visual.polygon
		illusion.color = Color(0.7, 0.48, 0.94, 0.6)
		illusion.scale = body_visual.scale
		get_tree().current_scene.add_child(illusion)
		illusion.global_position = global_position + Vector2(offset, 0.0)
		var fade := illusion.create_tween()
		fade.tween_property(illusion, "modulate", Color(1, 1, 1, 0), 1.25)
		fade.tween_callback(illusion.queue_free)


func _begin_raptor_form() -> void:
	raptor_seconds = 10.0
	movement_speed_multiplier = 1.8
	if character_sprite != null:
		character_sprite.visible = false
	if body_visual != null:
		body_visual.visible = true
		body_visual.polygon = RAPTOR_POLYGON
		body_visual.color = _boss_color()
	target.status_message.emit("MF DINO transforms into a raptor for 10 seconds!")


func _update_raptor_state() -> void:
	if raptor_seconds > 0.0:
		movement_speed_multiplier = 1.8
		if target != null and global_position.distance_to(target.global_position) <= 120.0:
			if raptor_attack_cooldown <= 0.0:
				raptor_attack_cooldown = 1.8
				target.take_damage(attack_damage)
				target.status_message.emit("MF DINO's raptor claws strike!")
	elif movement_speed_multiplier != 1.0:
		movement_speed_multiplier = 1.0
		if body_visual != null:
			body_visual.polygon = HUMANOID_POLYGON
			body_visual.visible = false
		if character_sprite != null:
			character_sprite.visible = true


func _use_dragon_crown_attack() -> void:
	if final_attack_phase:
		_fire_radial_burst("dragon_flame", 8, 30 + level_number / 5, 270.0)
		target.status_message.emit("Julian Loki's crown releases a ring of dragonfire!")
	else:
		target.apply_movement_slow(1.5, 0.55)
		_fire_volley("dragon_flame", 6, 32 + level_number / 5, 0.17, 360.0)
		target.status_message.emit("Julian Loki breathes dragonfire from the God of All Crown!")
	final_attack_phase = not final_attack_phase


func _update_boss_visual() -> void:
	if character_sprite != null:
		character_sprite.modulate = (
			Color(0.55, 0.82, 1.0) if boss_shield_seconds > 0.0 else _boss_color()
		)


func _boss_color() -> Color:
	var colors: Dictionary = {
		"hard_light": Color(0.5, 0.9, 1.0),
		"rust_god": Color(0.62, 0.27, 0.15),
		"clock_king": Color(0.9, 0.72, 0.27),
		"last_tide": Color(0.27, 0.27, 0.65),
		"dreadklaus": Color(0.38, 0.39, 0.43),
		"mysterioso_von_hope": Color(0.49, 0.29, 0.7),
		"mf_dino": Color(0.45, 0.7, 0.26),
		"kunokuri_plasma": Color(0.3, 0.76, 0.88),
		"julian_loki": Color(0.77, 0.24, 0.17),
	}
	return colors.get(boss_id, Color(0.72, 0.34, 0.49))
