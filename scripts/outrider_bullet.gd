extends SingleTarget

var damage = 7

@export var bullet_trail: PackedScene

func _physics_process(_delta: float) -> void:

	if is_colliding():

		var collider = get_collider()

		print("RAYCAST HIT SOMETHING!")
		print("Hit: ", collider)

		if collider.has_method("take_damage"):
			collider.take_damage(damage)

		var visual = bullet_trail.instantiate()
		get_tree().current_scene.add_child(visual)

		visual.setup(
			global_position,
			get_collision_point()
		)

		queue_free()
