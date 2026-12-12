class_name AuraEnemy
extends CharacterBody2D

signal defeated(xp_reward: int)

const GRAVITY: float = 1050.0
const MOVE_SPEED: float = 75.0
const ATTACK_RANGE: float = 52.0

@export_range(1, 10, 1) var difficulty_rank: int = 1

var max_health: int
var health: int
var mental_points: int
var attack_damage: int
var movement_speed_multiplier: float = 1.0
var status_name: String = ""
var status_seconds: float = 0.0
var attack_cooldown: float = 0.0
var target: AuraPlayer
var character_sprite: Sprite2D
var animation_clock: float = 0.0


func _ready() -> void:
	add_to_group("enemies")
	max_health = 60 * difficulty_rank
	health = max_health
	mental_points = 100 * difficulty_rank
	attack_damage = 8 * difficulty_rank
	character_sprite = get_node("CharacterSprite") as Sprite2D
	target = get_tree().get_first_node_in_group("player") as AuraPlayer


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	animation_clock += delta

	status_seconds = maxf(0.0, status_seconds - delta)
	if status_seconds == 0.0:
		status_name = ""
	attack_cooldown = maxf(0.0, attack_cooldown - delta)

	if target == null or not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player") as AuraPlayer
	elif status_name in ["freeze", "stun"]:
		velocity.x = 0.0
	else:
		var distance: float = global_position.distance_to(target.global_position)
		if distance > ATTACK_RANGE:
			var direction: float = signf(target.global_position.x - global_position.x)
			var speed_factor: float = 0.5 if status_name == "slow" else 1.0
			velocity.x = direction * MOVE_SPEED * speed_factor * movement_speed_multiplier
		else:
			velocity.x = 0.0
			if attack_cooldown == 0.0:
				attack_cooldown = 1.2
				_play_attack_animation()
				target.take_damage(attack_damage)

	move_and_slide()
	_update_sprite_animation()


func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(0, health - maxi(0, amount))
	if is_instance_valid(character_sprite):
		character_sprite.modulate = Color(1.0, 0.58, 0.5)
		var flash := create_tween()
		flash.tween_property(character_sprite, "modulate", Color.WHITE, 0.18)
	if health == 0:
		defeated.emit(500 * difficulty_rank)
		queue_free()


func _update_sprite_animation() -> void:
	if not is_instance_valid(character_sprite):
		return
	if absf(velocity.x) > 2.0:
		character_sprite.flip_h = velocity.x < 0.0
		character_sprite.region_rect.position.x = (
			64.0 if int(floori(animation_clock * 8.0)) % 2 == 0 else 0.0
		)
	else:
		character_sprite.region_rect.position.x = 0.0


func _play_attack_animation() -> void:
	if not is_instance_valid(character_sprite):
		return
	var attack_tween := create_tween()
	attack_tween.tween_property(character_sprite, "rotation", -0.24, 0.08)
	attack_tween.tween_property(character_sprite, "rotation", 0.16, 0.12)
	attack_tween.tween_property(character_sprite, "rotation", 0.0, 0.1)


func apply_silencing(effect: String, silencing_level: int) -> String:
	match effect:
		"slow":
			status_name = "slow"
			status_seconds = 3.0
			return "%s slowed for 3 seconds." % name
		"freeze":
			status_name = "freeze"
			status_seconds = 1.25
			return "%s frozen for a moment." % name
		"stun":
			status_name = "stun"
			status_seconds = 2.0
			var burst_damage: int = 20 + silencing_level * 10
			take_damage(burst_damage)
			return "%s stunned; Silencing AURA dealt %d damage." % [name, burst_damage]
		_:
			return "%s resisted Silencing AURA (Mental Points: %d)." % [name, mental_points]


func stats_readout(vision_level: int) -> String:
	var lines: PackedStringArray = [name]
	if vision_level >= 1:
		lines.append("Health: %d / %d" % [health, max_health])
	if vision_level >= 2:
		lines.append("Attack: %d" % attack_damage)
	if vision_level >= 3:
		lines.append("Mental Points: %d" % mental_points)
	if vision_level >= 4:
		lines.append("Difficulty rank: %d" % difficulty_rank)
	return "\n".join(lines)
