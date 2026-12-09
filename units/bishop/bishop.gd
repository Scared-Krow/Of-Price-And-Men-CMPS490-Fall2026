extends Tower

@export var projectile_scene: PackedScene

var active_upgrade: TowerUpgrade

func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()
	
	if active_upgrade is GodsWrath:
		setup_upgrade_timer(active_upgrade.effect_interval)

func _ready() -> void:
	can_see_fliers = true

func update_stats() -> void:
	if active_upgrade is ScriptureSavant:
		bonus_firerate = active_upgrade.firerate_bonus
		damage_multiplier = active_upgrade.damage_multiplier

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

	var shot_damage: float = damage

	if active_upgrade is BanishMonsters:
		shot_damage = active_upgrade.modify_damage(
			shot_damage,
			targets[0]
	)
		
	var projectile = projectile_scene.instantiate()
	projectile.status_effects.append_array(projectile_effects)
	get_tree().current_scene.get_node("Projectiles").add_child(projectile)
	projectile.setup(global_position, angle, shot_damage)
		

func _upgrade_effect() -> void:
	if not active_upgrade is GodsWrath:
		print("ERROR: Wrong upgrade")
		return

	if active_upgrade.projectile_scene == null:
		print("ERROR: Projectile scene is NULL")
		return

	var targets: Array[Area2D] = get_priority_targets(1, target)

	if targets.is_empty():
		return

	var target: Area2D = targets[0]

	if not is_instance_valid(target) or target.get("flying")==true or target.get("stealthed")==true:
		return

	var movement := get_enemy_direction(target, 5.0)
	var predicted_position := target.global_position - movement * 10.0
	var angle := global_position.direction_to(predicted_position).angle()
	var projectile = active_upgrade.projectile_scene.instantiate()
	projectile.source = self
	
	get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)

	projectile.setup(
		global_position,
		angle,
		active_upgrade.projectile_damage,
		attack_range / 20
	)
