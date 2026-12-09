extends Tower

@export var projectile_scene: PackedScene

var active_upgrade: TowerUpgrade

func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()
	
	if active_upgrade is Moonlight:
		setup_upgrade_timer(active_upgrade.effect_interval)

func _ready() -> void:
	can_see_fliers = false

func update_stats() -> void:
	if active_upgrade is RipAndTear:
		projectile_effects.append(active_upgrade.status_effect)
		
	update_tower_stats()
	detection_collision.shape.radius = attack_range
	firerate.wait_time = fire_rate
	update_range_indicator()

func _shoot() -> void:
	var targets: Array[Area2D] = get_priority_targets(1, target)

	if targets.is_empty():
		return

	if projectile_scene == null:
		print("ERROR: No projectile scene assigned!")
		return

	var target: Area2D = targets[0]

	if not is_instance_valid(target):
		return

	var movement := get_enemy_direction(target, 5.0)
	var predicted_position := target.global_position - movement * 10.0

	var angle := global_position.direction_to(predicted_position).angle()
	var projectile = projectile_scene.instantiate()
	projectile.source = self

	get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)

	projectile.setup(
		global_position,
		angle,
		damage,
		attack_range / 20
	)

func _upgrade_effect() -> void:
	if not active_upgrade is Moonlight:
		print("ERROR: Wrong upgrade")
		return

	if active_upgrade.projectile_scene == null:
		print("ERROR: Projectile scene is NULL")
		return

	var projectile = active_upgrade.projectile_scene.instantiate()

	projectile.setup(
		global_position,
		active_upgrade.projectile_damage,
		attack_range 
	)
	get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)
