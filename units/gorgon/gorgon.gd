extends Tower

@export var projectile_scene: PackedScene

var active_upgrade: TowerUpgrade


func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()


func _ready() -> void:
	can_see_fliers = false


func update_stats() -> void:
	if active_upgrade is StrongGaze:
		firerate_multiplier = active_upgrade.firerate_multiplier
		projectile_effects.append(active_upgrade.status_effect)

	if active_upgrade is SnakeBite:
		projectile_effects.append(active_upgrade.status_effect)

	if active_upgrade is Crumble:
		projectile_effects.append(active_upgrade.status_effect)
	update_tower_stats()
	detection_collision.shape.radius = attack_range
	firerate.wait_time = fire_rate
	update_range_indicator()


func _shoot() -> void:
	if projectile_scene == null:
		return

	var projectile = projectile_scene.instantiate()
	
	#strong gaze replaces the default petrify
	if active_upgrade is StrongGaze:
		projectile.status_effects.clear()
		projectile.status_effects.append(active_upgrade.status_effect)
	else:
		projectile.status_effects.append_array(projectile_effects)

	get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)

	projectile.setup(
		global_position,
		damage,
		attack_range
	)
