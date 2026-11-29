extends SingleTarget

var damage_type := Data.DamageType.PHYSICAL

@export var bullet_trail: PackedScene
@export var status_effects: Array[StatusEffect]

func _physics_process(_delta: float) -> void:

	if is_colliding():

		var collider = get_collider()
		var visual = bullet_trail.instantiate()
		get_tree().current_scene.add_child(visual)

		visual.setup(
			global_position,
			get_collision_point()
		)

		if collider.has_method("take_damage"):
			collider.take_damage(damage, damage_type)

			for status in status_effects:
				collider.apply_status_effect(status)

		queue_free()
