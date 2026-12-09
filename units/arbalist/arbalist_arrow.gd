extends SingleTarget

var damage_type := Data.DamageType.PHYSICAL

@export var bullet_trail: PackedScene
var resistance_penetration: float = 0.0

func _physics_process(_delta: float) -> void:
	if not is_inside_tree():
		return

	if not is_colliding():
		return

	var end_point := to_global(target_position)

	var visual = bullet_trail.instantiate()
	get_tree().current_scene.add_child(visual)
	visual.setup(global_position, end_point)
	
	#was crashing on wins by doing calcuations on enemies that werent there
	while is_inside_tree() and is_colliding():
		var collider = get_collider()
		end_point = get_collision_point()

		if is_instance_valid(collider):
			if collider.has_method("take_damage"):
				collider.take_damage(
					damage,
					damage_type,
					resistance_penetration
				)
				
			if is_inside_tree():
				add_exception(collider)
				force_raycast_update()
		else:
			break

	if is_inside_tree():
		queue_free()
