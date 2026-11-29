class_name BanishMonsters
extends TowerUpgrade

@export var bonus_damage: float = 1.25


func modify_damage(current_damage: float, enemy: Area2D) -> float:
	if enemy.type == Enemy.Type.UNHOLY:
		return current_damage * bonus_damage

	return current_damage
