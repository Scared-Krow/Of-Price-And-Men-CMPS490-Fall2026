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
	can_see_fliers = active_upgrade is Slugs


func _ready() -> void:

	reload_timer.wait_time = reload_time
	reload_timer.one_shot = true

	if not reload_timer.timeout.is_connected(_on_reload_finished):
		reload_timer.timeout.connect(_on_reload_finished)


func update_stats() -> void:
	if active_upgrade is Slugs:
		bonus_range = active_upgrade.range_bonus
		damage_multiplier = active_upgrade.damage_multiplier
		projectile_scene = active_upgrade.projectile_scene

	elif active_upgrade is Buckshot:
		bonus_range = active_upgrade.range_bonus
		projectile_scene = active_upgrade.projectile_scene

	elif active_upgrade is IncendiaryRounds:
		projectile_scene = active_upgrade.projectile_scene

	update_tower_stats()
	detection_collision.shape.radius = attack_range
	firerate.wait_time = fire_rate
	update_range_indicator()

func _shoot() -> void:
	if is_reloading and shots_fired >= 2:
		return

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
	
	if active_upgrade is Slugs:
		projectile.setup(
			global_position,
			angle,
			damage
		)
	else: 
		projectile.setup(
			global_position,
			angle,
			damage,
			attack_range / 20
		)

	shots_fired += 1
	_start_reload()


func _start_reload() -> void:
	if shots_fired <= 0:
		can_fire = false
		firerate.stop()
	is_reloading = true
	reload_timer.start()


func _on_reload_finished() -> void:
	shots_fired = 0
	is_reloading = false
	can_fire = true
	firerate.start()

	if not enemies.is_empty():
		try_shoot()
		
func on_wave_started() -> void:
	super()
	shots_fired = 0
	is_reloading = false
