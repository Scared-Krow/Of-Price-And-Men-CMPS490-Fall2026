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
	var bonus_range := 0.0
	var bonus_firerate := 0.0
	var bonus_damage := 0.0
	var range_multiplier := 1.0
	var firerate_multiplier := 1.0
	var damage_multiplier := 1.0


	if active_upgrade is StrongGaze:
		firerate_multiplier = active_upgrade.firerate_multiplier
		projectile_effects.append(active_upgrade.status_effect)

	if active_upgrade is SnakeBite:
		projectile_effects.append(active_upgrade.status_effect)

	if active_upgrade is Crumble:
		projectile_effects.append(active_upgrade.status_effect)

	attack_range = (
		(
			tower_data.attack_range +
			tower_data.level_range_increase * progress.tower_level +
			bonus_range
		) * range_multiplier
	)

	fire_rate = (
		(
			tower_data.fire_rate -
			tower_data.level_fire_rate_decrease * progress.tower_level -
			bonus_firerate
		) * firerate_multiplier
	)

	damage = (
		(
			tower_data.damage +
			tower_data.level_damage_increase * progress.tower_level +
			bonus_damage
		) * damage_multiplier
	)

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
