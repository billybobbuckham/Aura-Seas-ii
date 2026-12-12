extends Node

signal progress_changed
signal aura_upgraded(aura: String, level: int)

var xp: int = 0
var levels: Dictionary = {
	"vision": 0,
	"shield": 0,
	"silencing": 0,
}


func add_xp(amount: int) -> void:
	if amount < 0:
		push_error("XP amount cannot be negative.")
		return
	xp += amount
	progress_changed.emit()


func upgrade_cost(aura: String) -> int:
	if not levels.has(aura):
		return -1
	return 1000 * (levels[aura] + 1)


func upgrade(aura: String) -> bool:
	var cost: int = upgrade_cost(aura)
	if cost < 0 or xp < cost:
		return false

	xp -= cost
	levels[aura] += 1
	aura_upgraded.emit(aura, levels[aura])
	progress_changed.emit()
	return true


func shield_attack_multiplier() -> float:
	return 1.0 + levels["shield"] * 0.05


func shield_damage_multiplier() -> float:
	return maxf(0.4, 1.0 - levels["shield"] * 0.05)


func silencing_mental_points() -> int:
	return levels["silencing"] * 100


func control_effect(enemy_mental_points: int) -> String:
	if enemy_mental_points <= 0:
		return "stun"

	var ratio: float = float(silencing_mental_points()) / enemy_mental_points
	if ratio < 0.5:
		return "none"
	if ratio < 1.0:
		return "slow"
	if ratio < 1.5:
		return "freeze"
	return "stun"
