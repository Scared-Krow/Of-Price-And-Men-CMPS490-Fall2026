extends Tower

@export var projectile_scene: PackedScene

@export var reload_time := 1.1
@export var shots_before_reload := 2

var shots_fired := 0
var is_reloading := false

var active_upgrade: TowerUpgrade

@onready var reload_timer: Timer = $ReloadTimer


func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()


func _ready() -> void:
	can_see_fliers = false

	reload_timer.wait_time = reload_time
	reload_timer.one_shot = true

	if not reload_timer.timeout.is_connected(_on_reload_finished):
		reload_timer.timeout.connect(_on_reload_finished)


func update_stats() -> void:
	var bonus_range := 0.0
	var bonus_firerate := 0.0
	var bonus_damage := 0.0
	var range_multiplier := 1.0
	var firerate_multiplier := 1.0
	var damage_multiplier := 1.0

	if active_upgrade is Slugs:
		bonus_range = active_upgrade.range_bonus
		damage_multiplier = active_upgrade.damage_multiplier
		projectile_scene = active_upgrade.projectile_scene

	elif active_upgrade is Buckshot:
		projectile_scene = active_upgrade.projectile_scene

	elif active_upgrade is IncendiaryRounds:
		projectile_scene = active_upgrade.projectile_scene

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
	if is_reloading:
		return

	var targets: Array[Area2D] = get_priority_targets(1)

	if targets.is_empty():
		return

	if projectile_scene == null:
		print("ERROR: No projectile scene assigned!")
		return

	var target: Area2D = targets[0]

	if not is_instance_valid(target):
		return

	var angle: float = (
		target.global_position - global_position
	).angle()

	var cone = projectile_scene.instantiate()

	get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(cone)

	cone.setup(
		global_position,
		angle - .2,
		damage
	)

	shots_fired += 1

	if shots_fired >= shots_before_reload:
		_start_reload()


func _start_reload() -> void:
	is_reloading = true
	firerate.stop()
	reload_timer.start()


func _on_reload_finished() -> void:
	shots_fired = 0
	is_reloading = false

	if not enemies.is_empty():
		try_shoot()
