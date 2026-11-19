extends Tower

@export var projectile_scene: PackedScene


func _ready() -> void:
	can_see_fliers = false


func _shoot() -> void:
	var targets: Array[Area2D] = get_priority_targets(1)

	if targets.is_empty():
		return

	if projectile_scene == null:
		print("ERROR: No projectile scene assigned!")
		return

	for enemy: Area2D in targets:
		if not is_instance_valid(enemy):
			continue

		var angle: float = (
			enemy.global_position - global_position
		).angle()

		var cone = projectile_scene.instantiate()

		get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(cone)

		cone.setup(
			global_position,
			angle + 0.1,
			damage
		)
