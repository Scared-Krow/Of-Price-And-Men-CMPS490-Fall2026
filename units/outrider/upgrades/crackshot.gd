class_name Crackshot
extends TowerUpgrade

@export_range(0.0, 1.0) var critical_chance: float = 0.20
@export var damage_multiplier: float = 2.0


func modify_damage(current_damage: float) -> float:
	if randf() < critical_chance:
		return current_damage * damage_multiplier

	return current_damage
