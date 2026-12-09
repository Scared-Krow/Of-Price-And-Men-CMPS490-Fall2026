extends Tower

@export var projectile_scene: PackedScene

@onready var active_upgrade: TowerUpgrade

func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()


func _ready() -> void:
	can_see_fliers = false

func update_stats() -> void:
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
	
	if active_upgrade is CleanCut:
		projectile.status_effects.clear()
		projectile.status_effects.append(active_upgrade.status_effect)
	else:
		projectile.status_effects.append_array(projectile_effects)
	projectile.source = self

	get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)

	projectile.setup(
			global_position,
			angle,
			damage,
			attack_range / 20
		)
	
	
func on_enemy_killed(_enemy: Enemy) -> void:
	if not active_upgrade is JudgeAndJury:
		return

	if active_upgrade.status_effect == null:
		return

	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue

		if enemy.current_speed < 0.0:
			continue

		enemy.apply_status_effect(active_upgrade.status_effect, self)
