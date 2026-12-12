class_name AuraBoss
extends AuraEnemy

var boss_id: String = ""
var boss_title: String = ""
var mechanic: String = ""
var level_number: int = 10
var special_cooldown: float = 3.0


func configure(level: int, data: Dictionary) -> void:
	level_number = level
	boss_id = data["id"]
	boss_title = data["title"]
	mechanic = data["mechanic"]
	name = data["name"]
	difficulty_rank = clampi(level / 10, 1, 10)


func _ready() -> void:
	super._ready()
	max_health = 350 + level_number * 45
	health = max_health
	mental_points = 250 + level_number * 20
	attack_damage = 14 + level_number
	special_cooldown = 2.5

	var body := get_node_or_null("Body") as Polygon2D
	if body != null:
		body.color = _boss_color()


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	special_cooldown = maxf(0.0, special_cooldown - delta)
	if special_cooldown > 0.0 or target == null or not is_instance_valid(target):
		return
	if global_position.distance_to(target.global_position) > 720.0:
		return

	_use_special()
	special_cooldown = maxf(2.2, 5.5 - level_number * 0.02)


func take_damage(amount: int) -> void:
	health = maxi(0, health - maxi(0, amount))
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
		lines.append("Weakness: Silencing AURA")
	return "\n".join(lines)


func _use_special() -> void:
	var direction: Vector2 = (target.global_position - global_position).normalized()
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
		_:
			_fire_volley("hook", 3, 16 + level_number / 6, 0.22, 300.0)
			target.status_message.emit("%s swings a spread of tidehooks." % name)

	if direction == Vector2.ZERO:
		velocity.x = 0.0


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


func _boss_color() -> Color:
	match boss_id:
		"hard_light":
			return Color(0.5, 0.9, 1.0)
		"rust_god":
			return Color(0.62, 0.27, 0.15)
		"clock_king":
			return Color(0.9, 0.72, 0.27)
		"last_tide":
			return Color(0.27, 0.27, 0.65)
		_:
			return Color(0.72, 0.34, 0.49)
