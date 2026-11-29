extends SingleTarget

var damage_type := Data.DamageType.PHYSICAL

var resistance_penetration: float = 0.25

@export var bullet_trail: PackedScene


func _physics_process(_delta: float) -> void:
	if is_colliding():

		var collider = get_collider()

		if collider.has_method("take_damage"):
			collider.take_damage(damage, damage_type, resistance_penetration)

		var visual = bullet_trail.instantiate()
		get_tree().current_scene.add_child(visual)

		visual.setup(
			global_position,
			get_collision_point()
		)

		queue_free()
