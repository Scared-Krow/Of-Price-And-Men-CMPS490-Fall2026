extends Tower

@export var projectile_scene: PackedScene
@export var reload_time := 1.1
@export var shots_before_reload := 2

var shots_fired := 0
var is_reloading := false

#This is for allowing the Brigand's unique reload mechanic
@onready var reload_timer: Timer = $ReloadTimer


func _ready() -> void:
	super._ready()

	#connects the reload timer with the firerate timer
	reload_timer.wait_time = reload_time
	reload_timer.one_shot = true
	reload_timer.timeout.connect(_on_reload_finished)
	firerate.timeout.connect(_on_firerate_timeout)

#if reloading and calls shoot, it returns nothing
func _shoot() -> void:
	if is_reloading:
		return

	if enemies.is_empty():
		return

	var enemy: Area2D = enemies[0]

	if not is_instance_valid(enemy):
		return

	var angle: float = (
		enemy.global_position - global_position
	).angle()

	if projectile_scene == null:
		print("ERROR: No projectile scene assigned!")
		return

	var cone = projectile_scene.instantiate()

	get_tree().current_scene.get_node("Projectiles").add_child(cone)

	cone.setup(
		global_position,
		angle + 0.1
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
		firerate.start()
