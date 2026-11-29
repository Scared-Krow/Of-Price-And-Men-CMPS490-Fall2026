class_name WaveSpawner
extends Node2D

@export var level_data: LevelData
@export var path: Path2D
@export var next_wave_button: Button

var current_wave: int = 0
var active_enemies: int = 0
var spawning_finished: bool = false
var wave_in_progress: bool = false
var level_is_completing: bool = false
var enemies_escaped: int = 0

var enemies_alive: Array[Node] = []
var upcoming_enemies: Node

func _ready() -> void:
	add_to_group("wave_spawner")
	next_wave_button.pressed.connect(_on_next_wave_pressed)

	start_level()
	call_deferred("find_upcoming")


func find_upcoming() -> void:
	upcoming_enemies = get_tree().get_first_node_in_group(
		"upcoming_enemies"
	)

	if upcoming_enemies == null:
		push_error("UPCOMING PANEL NOT FOUND!")
		return

	print("FOUND PANEL: ", upcoming_enemies.name)

	upcoming_enemies.update_upcoming_wave(
		level_data,
		current_wave
	)


func start_level() -> void:
	current_wave = 0
	active_enemies = 0
	enemies_escaped = 0
	spawning_finished = false
	wave_in_progress = false
	level_is_completing = false
	enemies_alive.clear()

	next_wave_button.disabled = false
	update_wave_button()
	
	if upcoming_enemies:
		upcoming_enemies.update_upcoming_wave(
		level_data,
		current_wave
		)

func _on_next_wave_pressed() -> void:
	if wave_in_progress:
		return

	if not enemies_alive.is_empty():
		return

	if current_wave >= level_data.waves.size():
		return

	start_next_wave()


func start_next_wave() -> void:
	if current_wave >= level_data.waves.size():
		spawning_finished = true
		check_level_complete()
		return

	wave_in_progress = true
	spawning_finished = false
	next_wave_button.disabled = true
	get_tree().call_group("towers", "on_wave_started")
	
	#hide upcoming enemies indicator
	if upcoming_enemies:
		upcoming_enemies.hide()

	var wave: Wave = level_data.waves[current_wave]
	current_wave += 1

	if upcoming_enemies:
		upcoming_enemies.update_upcoming_wave(
			level_data,
			current_wave
		)

	update_wave_button()

	await get_tree().create_timer(
		wave.delay_before_wave
	).timeout

	await spawn_wave(wave)
	spawning_finished = true
	wave_in_progress = false

	check_wave_finished()

func remove_enemy(enemy: Node) -> void:
	enemies_alive.erase(enemy)
	active_enemies = enemies_alive.size()

	check_wave_finished()


func check_wave_finished() -> void:
	if not spawning_finished or not enemies_alive.is_empty():
		return

	get_tree().call_group("towers", "on_wave_ended")
	
	if current_wave >= level_data.waves.size():
		check_level_complete()
	else:
		next_wave_button.disabled = false

	update_wave_button()
	if upcoming_enemies:
		upcoming_enemies.show()


func update_wave_button() -> void:
	if current_wave <= level_data.waves.size():
		next_wave_button.text = "Start Wave %d" % (current_wave + 1)

#for towers
func is_wave_active() -> bool:
	return wave_in_progress or not enemies_alive.is_empty()

func spawn_wave(wave: Wave) -> void:
	for group in wave.groups:

		if group.enemy_scenes.size() != group.enemy_amounts.size():
			push_warning("Enemy scenes and amounts arrays do not match!")
			continue

		if group.initial_spawn_delay > 0.0:
			await get_tree().create_timer(group.initial_spawn_delay).timeout

		for i in range(group.enemy_scenes.size()):

			var enemy_scene: PackedScene = group.enemy_scenes[i]
			var amount: int = group.enemy_amounts[i]

			for j in range(amount):
				spawn_enemy(enemy_scene)

				if group.spawn_interval > 0.0:
					await get_tree().create_timer(group.spawn_interval).timeout


func spawn_enemy(enemy_scene: PackedScene) -> void:
	var follow := PathFollow2D.new()
	path.add_child(follow)

	var enemy = enemy_scene.instantiate()
	follow.add_child(enemy)

	var offset := randf_range(-20.0, 20.0)
	enemy.position.y = offset

	enemies_alive.append(enemy)
	enemy.setup(follow)
	active_enemies = enemies_alive.size()

func register_enemy_escape() -> void:
	enemies_escaped += 1

func check_level_complete() -> void:
	if spawning_finished and enemies_alive.is_empty():
		level_complete()

func calculate_payout() -> int:
	var base_payout: float = level_data.payout

	if enemies_escaped == 0:
		base_payout *= 1.10
	else:
		base_payout *= maxf(
			0.0,
			1.0 - (enemies_escaped * 0.2)
		)

	return roundi(base_payout)

func level_complete() -> void:
	if RunManager.current_day == 10:
		RunManager.win_run()
	else:
		if level_is_completing:
			return
		level_is_completing = true
		next_wave_button.disabled = true
		var final_payout := calculate_payout()
		GoldManager.add_gold(final_payout)
		RunManager.inventory.award_exp(1)

		get_tree().call_deferred(
		"change_scene_to_file",
		"res://scenes/shop/shop.tscn"
		)
