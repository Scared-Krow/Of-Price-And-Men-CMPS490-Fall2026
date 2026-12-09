extends Tower

@export var projectile_scene: PackedScene

var active_upgrade: TowerUpgrade

func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()
	
	if active_upgrade is FanTheHammer:
		setup_upgrade_timer(active_upgrade.effect_interval)

func _ready() -> void:
	can_see_fliers = true

func update_stats() -> void:
	if active_upgrade is DeepWounds:
		projectile_effects.append(active_upgrade.status_effect)
	update_tower_stats()
	detection_collision.shape.radius = attack_range
	firerate.wait_time = fire_rate
	update_range_indicator()

func _shoot() -> void:
	var targets := get_priority_targets(1, target)
	if targets.is_empty() or projectile_scene == null:
		return

	var angle := (
		targets[0].global_position - global_position
	).angle()
		
	var projectile = projectile_scene.instantiate()
	projectile.status_effects.append_array(projectile_effects)
	get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)
	projectile.setup(global_position, angle, damage)
		
func _upgrade_effect() -> void:
	if not active_upgrade is FanTheHammer:
		return
		
	await get_tree().create_timer(0.15).timeout
	_shoot()
	await get_tree().create_timer(0.15).timeout
	_shoot()
