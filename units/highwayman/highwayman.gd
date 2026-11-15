extends Tower

@export var projectile_scene: PackedScene

func _ready() -> void:
	can_see_fliers = true
	print("TOWER: ", name)
	print("FIRERATE CONNECTIONS: ", firerate.timeout.get_connections())

func _shoot() -> void:
	if enemies.is_empty():
		return

	var targets: Array[Area2D] = get_priority_targets(1)

	if targets.is_empty():
		return

	if projectile_scene == null:
		print("ERROR: No projectile scene assigned!")
		return

	for enemy: Area2D in targets:
		var angle: float = (
			enemy.global_position - global_position
		).angle()

		var projectile = projectile_scene.instantiate()

		get_tree().current_scene.get_node("Projectiles").add_child(projectile)

		projectile.setup(
			global_position,
			angle + 0.1,
			damage
		)
