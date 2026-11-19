extends Tower

@export var projectile_scene: PackedScene
@export var reload_time := 1.1
@export var shots_before_reload := 2

var shots_fired := 0
var is_reloading := false

@onready var reload_timer: Timer = $ReloadTimer


func _ready() -> void:
	can_see_fliers = false

	reload_timer.wait_time = reload_time
	reload_timer.one_shot = true

	if not reload_timer.timeout.is_connected(_on_reload_finished):
		reload_timer.timeout.connect(_on_reload_finished)


func _shoot() -> void:
	if is_reloading:
		return
		

	var targets: Array[Area2D] = get_priority_targets(1)

	if targets.is_empty():
		return

	if projectile_scene == null:
		print("ERROR: No projectile scene assigned!")
		return

	for enemy: Area2D in targets:
		if not is_instance_valid(enemy):
			continue

		var angle: float = (
			enemy.global_position - global_position
		).angle()

		var cone = projectile_scene.instantiate()

		get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(cone)

		cone.setup(
			global_position,
			angle + 0.1,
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
	can_fire = true

	if not enemies.is_empty():
		try_shoot()
