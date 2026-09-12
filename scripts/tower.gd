class_name Tower extends Node2D

var enemies: Array
signal shoot(pos: Vector2, direction: float, projectile_enum: Data.Projectile)


func _on_enemy_detection_area_entered(area: Area2D) -> void:
	if area not in enemies:
		enemies.append(area)
		$Firerate.start()

func _on_enemy_detection_area_exited(area: Area2D) -> void:
	if area in enemies:
		enemies.erase(area)
		$Firerate.stop()
