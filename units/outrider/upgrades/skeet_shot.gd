class_name SkeetShot
extends TowerUpgrade

@export var bonus_damage: float = 1.5


func modify_damage(current_damage: float, enemy: Area2D) -> float:
	if enemy.get("flying") == true:
		return current_damage * bonus_damage

	return current_damage
