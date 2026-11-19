extends Tower

@export var projectile_scene: PackedScene


func _ready() -> void:
	can_see_fliers = false

func _shoot() -> void:
	if projectile_scene == null:
		return

	var projectile = projectile_scene.instantiate()

	#needs unique fix i guess, otherwise errors out
	get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)

	projectile.setup(
		global_position,
		damage,
		attack_range
		)
