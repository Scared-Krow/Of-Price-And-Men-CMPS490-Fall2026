extends PanelContainer

@onready var enemy_list: VBoxContainer = $VBoxContainer

func _ready() -> void:
	add_to_group("upcoming_enemies")
	print("UPCOMING PANEL REGISTERED")


func update_upcoming_wave(level_data: LevelData, wave_index: int) -> void:
	print("PANEL UPDATE CALLED: ", wave_index)

	clear_list()

	if wave_index >= level_data.waves.size():
		add_label("All waves complete!")
		return

	var wave: Wave = level_data.waves[wave_index]
	var enemy_counts: Dictionary = {}

	for group in wave.groups:
		if group.enemy_scenes.size() != group.enemy_amounts.size():
			push_warning("Enemy arrays don't match!")
			continue

		for i in range(group.enemy_scenes.size()):
			var scene: PackedScene = group.enemy_scenes[i]
			var enemy = scene.instantiate()

			var enemy_name: String = enemy.enemy_name
			enemy.free()

			enemy_counts[enemy_name] = (
				enemy_counts.get(enemy_name, 0)
				+ group.enemy_amounts[i]
			)

	if enemy_counts.is_empty():
		add_label("No enemies in this wave.")
		return

	for enemy_name in enemy_counts:
		add_label(
			"%dx %s" % [
				enemy_counts[enemy_name],
				enemy_name
			]
		)


func add_label(text_value: String) -> void:
	var label := Label.new()
	label.text = text_value
	enemy_list.add_child(label)


func clear_list() -> void:
	for child in enemy_list.get_children():
		child.queue_free()
