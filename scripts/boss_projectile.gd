class_name BossProjectile
extends Area2D

var projectile_kind: String = "wave"
var velocity: Vector2 = Vector2.ZERO
var damage: int = 10
var lifetime: float = 4.0


func configure(kind: String, travel_velocity: Vector2, hit_damage: int, size: float = 1.0) -> void:
	projectile_kind = kind
	velocity = travel_velocity
	damage = hit_damage
	scale = Vector2.ONE * size

	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 10.0
	collision.shape = shape
	add_child(collision)

	var visual := Polygon2D.new()
	visual.polygon = _shape_points(kind)
	visual.color = _kind_color(kind)
	add_child(visual)


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	global_position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is AuraPlayer:
		(body as AuraPlayer).take_damage(damage)
		queue_free()


func _shape_points(kind: String) -> PackedVector2Array:
	var shapes: Dictionary = {
		"rust_spike": PackedVector2Array([-7, 11, 0, -18, 7, 11]),
		"light_lance": PackedVector2Array([-5, 14, 0, -20, 5, 14, 0, 9]),
		"clock_shard": PackedVector2Array([-12, 0, 0, -12, 12, 0, 0, 12]),
		"hook":
		PackedVector2Array([-10, -14, 8, -14, 8, -5, 0, -5, 0, 12, -8, 12, -8, -1, -10, -1]),
		"ember": PackedVector2Array([-10, 10, -5, -12, 0, -4, 6, -16, 11, 10]),
		"illusion": PackedVector2Array([-10, -10, 10, -10, 0, -3, 10, 10, -10, 10, 0, 3]),
		"claw": PackedVector2Array([-12, 12, -7, -13, -2, 1, 3, -15, 7, 0, 12, -10, 8, 14]),
		"dragon_flame": PackedVector2Array([-12, 12, -7, -9, -1, -2, 3, -17, 7, -3, 12, 12, 0, 7]),
	}
	return shapes.get(kind, PackedVector2Array([-11, 7, 0, -12, 11, 7]))


func _kind_color(kind: String) -> Color:
	var colors: Dictionary = {
		"rust_spike": Color(0.7, 0.27, 0.12),
		"light_lance": Color(0.55, 0.9, 1.0),
		"clock_shard": Color(0.98, 0.78, 0.32),
		"hook": Color(0.68, 0.72, 0.79),
		"ember": Color(1.0, 0.39, 0.12),
		"coral": Color(0.96, 0.32, 0.63),
		"storm": Color(0.64, 0.74, 1.0),
		"illusion": Color(0.74, 0.45, 0.96, 0.72),
		"claw": Color(0.55, 0.82, 0.31),
		"dragon_flame": Color(1.0, 0.24, 0.08),
	}
	return colors.get(kind, Color(0.25, 0.83, 0.9))
