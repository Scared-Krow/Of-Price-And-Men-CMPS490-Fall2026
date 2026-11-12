class_name Tower
extends Node2D

var enemies: Array[Area2D] = []
var can_fire: bool = true

@onready var detection_area: Area2D = $EnemyDetection
@onready var firerate: Timer = $Firerate

@export var can_see_fliers: bool = false


func get_enemy_progress(enemy: Area2D) -> float:
	var current: Node = enemy

	while current != null:
		if current is PathFollow2D:
			return current.progress_ratio

		current = current.get_parent()

	return -1.0


func get_priority_targets(amount: int) -> Array[Area2D]:
	var targets: Array[Area2D] = []

	# Remove invalid enemies and sort remaining enemies
	for i in range(enemies.size() - 1, -1, -1):
		var enemy = enemies[i]

		if not is_instance_valid(enemy):
			enemies.remove_at(i)

		elif enemy.get("flying") == true and not can_see_fliers:
			continue

	# Sort by path progress, furthest first
	var sorted_enemies = enemies.duplicate()

	sorted_enemies.sort_custom(
		func(a: Area2D, b: Area2D) -> bool:
			return get_enemy_progress(a) > get_enemy_progress(b)
	)

	for enemy in sorted_enemies:
		if targets.size() >= amount:
			break

		if get_enemy_progress(enemy) >= 0.0:
			targets.append(enemy)

	return targets


func _shoot() -> void:
	pass


func try_shoot() -> void:
	if not can_fire:
		return

	if get_priority_targets(1).is_empty():
		return

	can_fire = false
	_shoot()
	firerate.start()


func _on_enemy_detection_area_entered(area: Area2D) -> void:
	if area not in enemies:
		enemies.append(area)

	try_shoot()


func _on_enemy_detection_area_exited(area: Area2D) -> void:
	if area in enemies:
		enemies.erase(area)


func _on_firerate_timeout() -> void:
	can_fire = true

	if not enemies.is_empty():
		try_shoot()
