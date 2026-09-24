extends SingleTarget

var damage = 7

func _physics_process(_delta: float) -> void:

	if is_colliding():
		print("RAYCAST HIT SOMETHING!")

		var collider = get_collider()
		print("Hit: ", collider)

		if collider.has_method("take_damage"):
			print("Object can take damage!")
			collider.take_damage(damage)
			queue_free()
