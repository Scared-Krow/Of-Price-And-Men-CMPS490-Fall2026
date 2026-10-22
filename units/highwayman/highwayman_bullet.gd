extends SingleTarget

var damage = 3
var damage_type := Data.DamageType.PHYSICAL

@export var bullet_trail: PackedScene
@export var status_effect: StatusEffect

func _physics_process(_delta: float) -> void:

	if is_colliding():

		var collider = get_collider()

		if collider.has_method("take_damage"):
			collider.take_damage(damage, damage_type)

			if status_effect != null:
				collider.apply_status_effect(status_effect)

		var visual = bullet_trail.instantiate()
		get_tree().current_scene.add_child(visual)

		visual.setup(
			global_position,
			get_collision_point()
		)

		queue_free()
