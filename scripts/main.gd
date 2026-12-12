extends Node2D


func _ready() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		(enemy as AuraEnemy).defeated.connect(_on_enemy_defeated)


func _on_enemy_defeated(xp_reward: int) -> void:
	AuraProgression.add_xp(xp_reward)
