class_name AuraPlayer
extends CharacterBody2D

signal status_message(message: String)
signal aura_activated(aura: String)

const MOVE_SPEED: float = 220.0
const JUMP_VELOCITY: float = -390.0
const GRAVITY: float = 1050.0
const ATTACK_RANGE: float = 68.0
const VISION_RANGE: float = 420.0
const SILENCING_RANGE: float = 300.0
const AURA_COOLDOWN: float = 10.0
const SHIELD_DURATION: float = 5.0

var health: int = 5
var max_health: int = 5
var hit_invulnerability_seconds: float = 0.0
var attack_damage: int = 20
var attack_cooldown: float = 0.0
var vision_cooldown: float = 0.0
var shield_cooldown: float = 0.0
var silencing_cooldown: float = 0.0
var slow_seconds: float = 0.0
var slow_multiplier: float = 1.0
var shield_seconds: float = 0.0
var shield_hits_remaining: int = 0
var shield_hands_aura: Node2D
var character_sprite: Sprite2D
var attack_slash: Polygon2D
var facing: float = 1.0
var animation_clock: float = 0.0
var attack_animation_seconds: float = 0.0


func _ready() -> void:
	add_to_group("player")
	shield_hands_aura = get_node("ShieldHandsAura") as Node2D
	shield_hands_aura.visible = false
	character_sprite = get_node("CharacterSprite") as Sprite2D
	attack_slash = get_node("AttackSlash") as Polygon2D


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var left_pressed: bool = Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
	var right_pressed: bool = Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)
	var direction: float = float(right_pressed) - float(left_pressed)
	if direction != 0.0:
		facing = signf(direction)
		character_sprite.flip_h = facing < 0.0
	animation_clock += delta
	hit_invulnerability_seconds = maxf(0.0, hit_invulnerability_seconds - delta)
	slow_seconds = maxf(0.0, slow_seconds - delta)
	if slow_seconds == 0.0:
		slow_multiplier = 1.0
	shield_seconds = maxf(0.0, shield_seconds - delta)
	if shield_seconds == 0.0:
		shield_hits_remaining = 0
		shield_hands_aura.visible = false
	velocity.x = move_toward(velocity.x, direction * MOVE_SPEED * slow_multiplier, 1600.0 * delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_animation_seconds = maxf(0.0, attack_animation_seconds - delta)
	if attack_animation_seconds == 0.0:
		attack_slash.visible = false
		_update_sprite_frame(direction)
	vision_cooldown = maxf(0.0, vision_cooldown - delta)
	shield_cooldown = maxf(0.0, shield_cooldown - delta)
	silencing_cooldown = maxf(0.0, silencing_cooldown - delta)
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return

	match event.keycode:
		KEY_Z:
			if is_on_floor():
				velocity.y = JUMP_VELOCITY
		KEY_X:
			attack()
		KEY_C:
			use_vision_aura()
		KEY_V:
			use_shield_aura()
		KEY_B:
			use_silencing_aura()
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
	_play_attack_animation()
	var enemy: AuraEnemy = _nearest_enemy(ATTACK_RANGE)
	if enemy == null:
		status_message.emit("Your strike found no target.")
		return

	var damage: int = attack_damage
	if shield_seconds > 0.0:
		damage = roundi(damage * AuraProgression.shield_attack_multiplier())
	enemy.take_damage(damage)
	status_message.emit("Strike: %d damage." % damage)


func _play_attack_animation() -> void:
	attack_animation_seconds = 0.22
	character_sprite.region_rect.position.x = 192.0
	attack_slash.visible = true
	attack_slash.position.x = 25.0 * facing
	attack_slash.scale.x = facing
	attack_slash.rotation = -0.75
	var swing := create_tween()
	swing.tween_property(attack_slash, "rotation", 0.75, 0.16)
	swing.tween_callback(func() -> void: attack_slash.visible = false)


func _update_sprite_frame(direction: float) -> void:
	if attack_animation_seconds > 0.0:
		character_sprite.region_rect.position.x = 192.0
	elif absf(direction) > 0.0:
		var run_frame: int = 1 + int(floori(animation_clock * 10.0) % 2)
		character_sprite.region_rect.position.x = run_frame * 64.0
	else:
		character_sprite.region_rect.position.x = 0.0


func use_shield_aura() -> void:
	var level: int = AuraProgression.levels["shield"]
	if level <= 0:
		status_message.emit("Unlock Shield AURA with an upgrade before activating it.")
		return
	if shield_cooldown > 0.0:
		status_message.emit("Shield AURA recharges in %d seconds." % ceili(shield_cooldown))
		return

	shield_seconds = SHIELD_DURATION
	shield_cooldown = AURA_COOLDOWN
	shield_hits_remaining = AuraProgression.shield_hits_per_activation()
	shield_hands_aura.visible = true
	aura_activated.emit("shield")
	status_message.emit(
		"Shield AURA active for 5 seconds; it can absorb %d hits." % shield_hits_remaining
	)


func use_silencing_aura() -> void:
	var level: int = AuraProgression.levels["silencing"]
	if level <= 0:
		status_message.emit("Unlock Silencing AURA with O after earning 1,000 XP.")
		return
	if silencing_cooldown > 0.0:
		status_message.emit("Silencing AURA recharges in %d seconds." % ceili(silencing_cooldown))
		return

	var enemy: AuraEnemy = _nearest_enemy(SILENCING_RANGE)
	if enemy == null:
		status_message.emit("No enemy is within Silencing AURA range.")
		return

	silencing_cooldown = AURA_COOLDOWN
	var effect: String = AuraProgression.control_effect(enemy.mental_points)
	var result: String = enemy.apply_silencing(effect, level)
	aura_activated.emit("silencing")
	status_message.emit(result)


func use_vision_aura() -> void:
	if vision_cooldown > 0.0:
		status_message.emit("Vision AURA recharges in %d seconds." % ceili(vision_cooldown))
		return
	var enemy: AuraEnemy = _nearest_enemy(VISION_RANGE)
	if enemy == null:
		status_message.emit("Vision AURA finds no enemy nearby.")
		return

	vision_cooldown = AURA_COOLDOWN
	aura_activated.emit("vision")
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
	if amount <= 0 or hit_invulnerability_seconds > 0.0:
		return
	if shield_seconds > 0.0 and shield_hits_remaining > 0:
		shield_hits_remaining -= 1
		hit_invulnerability_seconds = 0.75
		status_message.emit(
			"Shield AURA absorbed the hit. %d shield blocks remain." % shield_hits_remaining
		)
		return

	hit_invulnerability_seconds = 0.75
	health = maxi(0, health - 1)
	if health == 0:
		health = max_health
		hit_invulnerability_seconds = 0.0
		global_position = Vector2(160.0, 610.0)
		velocity = Vector2.ZERO
		status_message.emit("All five hearts lost! You returned to the starting point.")


func apply_movement_slow(duration: float, multiplier: float) -> void:
	if duration >= slow_seconds:
		slow_seconds = duration
		slow_multiplier = clampf(multiplier, 0.2, 1.0)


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
