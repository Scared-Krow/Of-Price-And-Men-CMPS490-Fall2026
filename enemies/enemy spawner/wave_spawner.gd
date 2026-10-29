class_name WaveSpawner
extends Node2D

@export var level_data: LevelData
@export var path: Path2D

var current_wave: int = 0
var active_enemies: int = 0
var spawning_finished: bool = false


func _ready() -> void:
	start_level()


func start_level() -> void:
	current_wave = 0
	active_enemies = 0
	spawning_finished = false
	start_next_wave()


func start_next_wave() -> void:
	if current_wave >= level_data.waves.size():
		spawning_finished = true
		check_level_complete()
		return

	var wave: Wave = level_data.waves[current_wave]
	current_wave += 1

	await get_tree().create_timer(
		wave.delay_before_wave
	).timeout

	await spawn_wave(wave)

	start_next_wave()


func spawn_wave(wave: Wave) -> void:
	for group in wave.groups:
		for i in range(group.amount):
			spawn_enemy(group.enemy_scene)

			if group.spawn_interval > 0.0:
				await get_tree().create_timer(
					group.spawn_interval
				).timeout


func spawn_enemy(enemy_scene: PackedScene) -> void:
	var follow := PathFollow2D.new()
	path.add_child(follow)

	var enemy = enemy_scene.instantiate()
	follow.add_child(enemy)

	var offset := randf_range(-20.0, 20.0)
	enemy.position.y = offset

	active_enemies += 1
	enemy.tree_exited.connect(_on_enemy_removed)

	enemy.setup(follow)


func _on_enemy_removed() -> void:
	active_enemies -= 1
	check_level_complete()


func check_level_complete() -> void:
	if spawning_finished and active_enemies <= 0:
		level_complete()


func level_complete() -> void:
	get_tree().change_scene_to_file(
        "res://scenes/shop/shop.tscn"
	)
