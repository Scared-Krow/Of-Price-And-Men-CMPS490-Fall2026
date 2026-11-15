extends Tower

@export var projectile_scene: PackedScene


func _ready() -> void:
	can_see_fliers = false
	firerate.timeout.connect(_on_templar_firerate_timeout)


func _shoot() -> void:
	if projectile_scene == null:
		return

	var projectile = projectile_scene.instantiate()

	get_tree().current_scene.get_node("Projectiles").add_child(projectile)

	projectile.setup(
		global_position,
		damage,
		attack_range
		)


func _on_templar_firerate_timeout() -> void:
	enemies = enemies.filter(
		func(enemy): return is_instance_valid(enemy)
	)

	if enemies.is_empty():
		firerate.stop()
		return

	_shoot()
	firerate.start()
