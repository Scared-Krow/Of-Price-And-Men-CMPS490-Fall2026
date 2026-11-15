extends Control

const BUTTON_SCENE = preload("res://scenes/town/select_button.tscn")

# Assign these resources in the Inspector.
@export var combat_scenes: Array[PackedScene] = []
@export var other_options: Array[TownOption] = []

@export_range(3, 5, 1) var min_options: int = 3
@export_range(3, 5, 1) var max_options: int = 5

@onready var option_container: VBoxContainer = $OptionContainer

@onready var title_label: Label = $Label
@onready var days_label: Label = $Days


func _ready() -> void:
	RunManager.current_day += 1
	generate_options()


func generate_options() -> void:
	for child in option_container.get_children():
		child.queue_free()

	var option_count := RunManager.encounter_random_range(
		min_options,
		max_options
	)

	title_label.text = str(GoldManager.gold)
	days_label.text = "Day "+str(RunManager.current_day)

	#first choice is always a combat
	var combat_scene := _pick_random_combat()

	if combat_scene == null:
		return

	_create_combat_button(combat_scene)

	# Generate the remaining non-combat choices.
	var available_options := other_options.duplicate()

	for i in range(option_count - 1):
		if available_options.is_empty():
			break

		var chosen := _pick_weighted_option(available_options)

		if chosen == null:
			break

		_create_option_button(chosen)
		available_options.erase(chosen)


func _pick_random_combat() -> PackedScene:
	var valid_scenes: Array[PackedScene] = []

	for scene in combat_scenes:
		if scene != null:
			valid_scenes.append(scene)

	if valid_scenes.is_empty():
		push_error("No combat scenes assigned!")
		return null

	var index := RunManager.encounter_random_range(
		0,
		valid_scenes.size() - 1
	)

	return valid_scenes[index]


func _pick_weighted_option(pool: Array[TownOption]) -> TownOption:
	var valid: Array[TownOption] = []
	var total_weight: float = 0.0

	for option in pool:
		if option == null:
			continue

		if option.scene_pool.is_empty() or option.weight <= 0.0:
			continue

		valid.append(option)
		total_weight += option.weight

	if valid.is_empty() or total_weight <= 0.0:
		return null

	var roll := RunManager.encounter_random_float() * total_weight

	for option in valid:
		roll -= option.weight

		if roll < 0.0:
			return option

	return valid.back()


func _create_combat_button(scene: PackedScene) -> void:
	var button = BUTTON_SCENE.instantiate()
	option_container.add_child(button)

	button.text = "Random Combat"

	button.pressed.connect(
		_on_combat_selected.bind(scene)
	)


func _on_combat_selected(scene: PackedScene) -> void:
	if scene == null:
		return

	get_tree().change_scene_to_packed(scene)

func _create_option_button(option: TownOption) -> void:
	var button = BUTTON_SCENE.instantiate()
	option_container.add_child(button)

	button.setup(option)

	button.pressed.connect(
		_on_option_selected.bind(option)
	)


func _on_option_selected(option: TownOption) -> void:
	if option.scene_pool.is_empty():
		return

	# Resolve the actual encounter using the seeded RNG.
	var index := RunManager.encounter_random_range(
		0,
		option.scene_pool.size() - 1
	)

	var destination: PackedScene = option.scene_pool[index]

	if destination == null:
		push_error("Encounter has a missing destination scene!")
		return

	get_tree().change_scene_to_packed(destination)
	
	
