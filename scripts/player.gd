class_name AuraPlayer
extends CharacterBody2D

signal status_message(message: String)

const MOVE_SPEED: float = 220.0
const JUMP_VELOCITY: float = -390.0
const GRAVITY: float = 1050.0
const ATTACK_RANGE: float = 68.0
const VISION_RANGE: float = 420.0
const SILENCING_RANGE: float = 300.0

var health: int = 100
var max_health: int = 100
var attack_damage: int = 20
var attack_cooldown: float = 0.0
var silencing_cooldown: float = 0.0


func _ready() -> void:
	add_to_group("player")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var left_pressed: bool = Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
	var right_pressed: bool = Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
	var direction: float = float(right_pressed) - float(left_pressed)
	velocity.x = move_toward(velocity.x, direction * MOVE_SPEED, 1600.0 * delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	silencing_cooldown = maxf(0.0, silencing_cooldown - delta)
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return

	match event.keycode:
		KEY_SPACE:
			if is_on_floor():
				velocity.y = JUMP_VELOCITY
		KEY_J:
			attack()
		KEY_K:
			use_silencing_aura()
		KEY_E:
			use_vision_aura()
		KEY_U:
			upgrade_aura("vision")
		KEY_I:
			upgrade_aura("shield")
		KEY_O:
			upgrade_aura("silencing")


func attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.35
	var enemy: AuraEnemy = _nearest_enemy(ATTACK_RANGE)
	if enemy == null:
		status_message.emit("Your strike found no target.")
		return

	var damage: int = roundi(attack_damage * AuraProgression.shield_attack_multiplier())
	enemy.take_damage(damage)
	status_message.emit("Strike: %d damage." % damage)


func use_silencing_aura() -> void:
	var level: int = AuraProgression.levels["silencing"]
	if level <= 0:
		status_message.emit("Unlock Silencing AURA with O after earning 1,000 XP.")
		return
	if silencing_cooldown > 0.0:
		status_message.emit("Silencing AURA is recharging.")
		return

	var enemy: AuraEnemy = _nearest_enemy(SILENCING_RANGE)
	if enemy == null:
		status_message.emit("No enemy is within Silencing AURA range.")
		return

	silencing_cooldown = 2.5
	var effect: String = AuraProgression.control_effect(enemy.mental_points)
	var result: String = enemy.apply_silencing(effect, level)
	status_message.emit(result)


func use_vision_aura() -> void:
	var enemy: AuraEnemy = _nearest_enemy(VISION_RANGE)
	if enemy == null:
		status_message.emit("Vision AURA finds no enemy nearby.")
		return

	status_message.emit(enemy.stats_readout(AuraProgression.levels["vision"]))


func upgrade_aura(aura: String) -> void:
	var cost: int = AuraProgression.upgrade_cost(aura)
	if cost < 0:
		push_error("Unknown AURA type: %s" % aura)
		return
	if AuraProgression.upgrade(aura):
		status_message.emit(
			"%s AURA upgraded to level %d." % [aura.capitalize(), AuraProgression.levels[aura]]
		)
	else:
		status_message.emit(
			"%d XP needed for the next %s AURA upgrade." % [cost, aura.capitalize()]
		)


func take_damage(amount: int) -> void:
	var reduced_damage: int = maxi(1, roundi(amount * AuraProgression.shield_damage_multiplier()))
	health = maxi(0, health - reduced_damage)
	if health == 0:
		health = max_health
		global_position = Vector2(160.0, 610.0)
		velocity = Vector2.ZERO
		status_message.emit("You were knocked out and returned to the starting point.")


func _nearest_enemy(max_distance: float) -> AuraEnemy:
	var nearest: AuraEnemy = null
	var nearest_distance: float = max_distance
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy: AuraEnemy = candidate as AuraEnemy
		if enemy == null:
			continue
		var distance: float = global_position.distance_to(enemy.global_position)
		if distance <= nearest_distance:
			nearest = enemy
			nearest_distance = distance
	return nearest
