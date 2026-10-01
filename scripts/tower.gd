class_name Tower
extends Node2D

var enemies: Array[Area2D] = []

@onready var detection_area: Area2D = $EnemyDetection
@onready var firerate: Timer = $Firerate


func _ready() -> void:
	print("TOWER READY: ", name)


func _shoot() -> void:
	pass


func _on_enemy_detection_area_entered(area: Area2D) -> void:
	print("ENEMY DETECTED: ", area)

	if area not in enemies:
		enemies.append(area)

		if enemies.size() == 1:
			_shoot()
			firerate.start()


func _on_enemy_detection_area_exited(area: Area2D) -> void:
	if area in enemies:
		enemies.erase(area)

		if enemies.is_empty():
			firerate.stop()


func _on_firerate_timeout() -> void:
	if enemies.is_empty():
		firerate.stop()
		return

	_shoot()
