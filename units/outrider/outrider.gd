extends Tower

@export var projectile_scene: PackedScene

@export var status_effects: Array[StatusEffect] = []

var active_upgrade: TowerUpgrade

func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()
	
func _ready() -> void:
	can_see_fliers = true
	can_see_stealthed = false

func update_stats() -> void:
	var bonus_range := 0.0
	var bonus_firerate := 0.0
	var bonus_damage := 0.0
	var range_multiplier := 1.0
	var firerate_multiplier := 1.0
	var damage_multiplier := 1.0

	if active_upgrade is IronSights:
		bonus_range = active_upgrade.range_bonus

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
	var targets: Array[Area2D] = get_priority_targets(1)

	if targets.is_empty():
		return

	if projectile_scene == null:
		print("ERROR: No projectile scene assigned!")
		return

	for enemy: Area2D in targets:
		var shot_damage: float = damage

		if active_upgrade is SkeetShot:
			shot_damage = active_upgrade.modify_damage(
				shot_damage,
				enemy
			)
		if active_upgrade is Crackshot:
			shot_damage = active_upgrade.modify_damage(
				shot_damage
			)

		var angle: float = (
			enemy.global_position - global_position
		).angle()

		var projectile = projectile_scene.instantiate()
		get_tree().current_scene.get_node("Projectiles").add_child(projectile)

		projectile.setup(
			global_position,
			angle,
			shot_damage
		)
