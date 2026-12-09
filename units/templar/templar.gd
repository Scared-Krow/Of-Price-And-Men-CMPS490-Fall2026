extends Tower

@export var projectile_scene: PackedScene

@export var status_effects: Array[StatusEffect] = []

var active_upgrade: TowerUpgrade

func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()
	
	if active_upgrade is SearingStrike:
		setup_upgrade_timer(active_upgrade.effect_interval)

func _ready() -> void:
	can_see_fliers = false
	

func update_stats() -> void:
	if active_upgrade is HolyCrusader:
		projectile_scene = active_upgrade.projectile_scene

	update_tower_stats()
	detection_collision.shape.radius = attack_range
	firerate.wait_time = fire_rate
	update_range_indicator()

func _shoot() -> void:
	if projectile_scene == null:
		return

	var projectile = projectile_scene.instantiate()

	#needs unique fix i guess, otherwise errors out
	get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)

	projectile.setup(
		global_position,
		damage,
		attack_range
		)
		
func _upgrade_effect() -> void:
	if not active_upgrade is SearingStrike:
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
