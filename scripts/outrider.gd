extends Tower

@export var projectile_scene: PackedScene


func _shoot() -> void:
	if enemies.is_empty():
		return

	var enemy: Area2D = enemies[0]

	if not is_instance_valid(enemy):
		return

	var angle: float = (
		enemy.global_position - global_position
	).angle()

	if projectile_scene == null:
		print("ERROR: No projectile scene assigned!")
		return

	var projectile = projectile_scene.instantiate()

	get_tree().current_scene.get_node("Projectiles").add_child(projectile)

	projectile.setup(
		global_position,
		angle + 0.1,
		Data.Projectile.Outrider_Bullet
	)
