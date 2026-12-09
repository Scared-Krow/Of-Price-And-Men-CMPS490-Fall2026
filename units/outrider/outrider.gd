extends Tower

@export var projectile_scene: PackedScene

var active_upgrade: TowerUpgrade

func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()
	
	can_see_stealthed = active_upgrade is IronSights
	
func _ready() -> void:
	can_see_fliers = true
	

func update_stats() -> void:
	if active_upgrade is IronSights:
		bonus_range = active_upgrade.range_bonus
	update_tower_stats()
	detection_collision.shape.radius = attack_range
	firerate.wait_time = fire_rate
	update_range_indicator()



func _shoot() -> void:
	var targets := get_priority_targets(1,target)
	if targets.is_empty() or projectile_scene == null:
		return

	var angle := (
		targets[0].global_position - global_position
	).angle()

	var shot_damage: float = damage

	if active_upgrade is SkeetShot:
		shot_damage = active_upgrade.modify_damage(
			shot_damage,
			targets[0]
	)
	
	if active_upgrade is Crackshot:
		shot_damage = active_upgrade.modify_damage(
			shot_damage
	)
		
	var projectile = projectile_scene.instantiate()
	projectile.status_effects.append_array(projectile_effects)
	get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)
	projectile.setup(global_position, angle, shot_damage)
		
