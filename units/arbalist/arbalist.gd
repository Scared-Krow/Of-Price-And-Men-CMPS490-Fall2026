extends Tower

@export var projectile_scene: PackedScene

var active_upgrade: TowerUpgrade

func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()

	
func _ready() -> void:
	can_see_fliers = true
	

func update_stats() -> void:
	if active_upgrade is Trishot:
		firerate_multiplier = active_upgrade.firerate_multiplier
	
	update_tower_stats()
	detection_collision.shape.radius = attack_range
	firerate.wait_time = fire_rate
	update_range_indicator()



var is_firing_burst := false

func _shoot() -> void:
	var targets := get_priority_targets(1, target)
	if targets.is_empty() or projectile_scene == null:
		return

	var angle := (
		targets[0].global_position - global_position
	).angle()
	
	if active_upgrade is Trishot:
		var spread := 0.15

		for i in range(3):
			var projectile = projectile_scene.instantiate()
			get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)
			
			if active_upgrade is SeigeWeaponry:
				projectile.resistance_penetration = active_upgrade.resistance_penetration

			var shot_angle := angle + (i - 1) * spread

			projectile.setup(
				global_position,
				shot_angle,
				damage
			)
	else:
		var projectile = projectile_scene.instantiate()
		get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)
		
		if active_upgrade is SeigeWeaponry:
				projectile.resistance_penetration = active_upgrade.resistance_penetration
				
		projectile.setup(global_position, angle, damage)
