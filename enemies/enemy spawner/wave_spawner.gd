class_name WaveSpawner
extends Node2D

@export var level_data: LevelData
@export var path: Path2D

var current_wave: int = 0
var active_enemies: int = 0
var spawning_finished: bool = false

var enemies_alive: Array[Node] = []


func _ready() -> void:
	start_level()


func start_level() -> void:
	current_wave = 0
	active_enemies = 0
	spawning_finished = false
	enemies_alive.clear()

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

	# Wait until every enemy from this wave is gone.
	while not enemies_alive.is_empty():
		await get_tree().process_frame

	# Start the next wave only after the current wave is cleared.
	start_next_wave()


func spawn_wave(wave: Wave) -> void:
	for group in wave.groups:

		if group.enemy_scenes.size() != group.enemy_amounts.size():
			push_warning("Enemy scenes and amounts arrays do not match!")
			continue

		for i in range(group.enemy_scenes.size()):

			var enemy_scene: PackedScene = group.enemy_scenes[i]
			var amount: int = group.enemy_amounts[i]

			for j in range(amount):
				spawn_enemy(enemy_scene)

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

	enemies_alive.append(enemy)

	enemy.tree_exiting.connect(
		_on_enemy_removed.bind(enemy),
		CONNECT_ONE_SHOT
	)

	enemy.setup(follow)

	active_enemies = enemies_alive.size()


func _on_enemy_removed(enemy: Node) -> void:
	enemies_alive.erase(enemy)
	active_enemies = enemies_alive.size()

	check_level_complete()


func check_level_complete() -> void:
	if spawning_finished and enemies_alive.is_empty():
		level_complete()


func level_complete() -> void:
	GoldManager.add_gold(level_data.payout)
	get_tree().change_scene_to_file(
		"res://scenes/shop/shop.tscn"
	)
