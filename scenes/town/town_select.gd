extends Control

const BUTTON_SCENE = preload("res://scenes/town/select_button.tscn")

@export_group("Act Combat Pools")
@export var act_1_combat: Array[TownOption] = []
@export var act_2_combat: Array[TownOption] = []
@export var act_3_combat: Array[TownOption] = []
@export var act_4_combat: Array[TownOption] = []

@export_group("Act Boss Pools")
@export var act_1_boss: Array[TownOption] = []
@export var act_2_boss: Array[TownOption] = []
@export var act_3_boss: Array[TownOption] = []
@export var act_4_boss: Array[TownOption] = []

@export var other_options: Array[TownOption] = []

@export_range(3, 5, 1) var min_options: int = 3
@export_range(3, 5, 1) var max_options: int = 5

@onready var option_container: VBoxContainer = $OptionContainer

@onready var title_label: Label = $Label
@onready var days_label: Label = $Days


func _ready() -> void:
	RunManager.current_day += 1
	RunManager.update_act()
	RunManager.process_expeditions()
	generate_options()


func generate_options() -> void:
	for child in option_container.get_children():
		child.queue_free()

	title_label.text = str(GoldManager.gold)
	days_label.text = "Day " + str(RunManager.current_day)

	if RunManager.current_day % 10 == 0:
		var boss_pool := _get_boss_pool()
		var boss_option := _pick_weighted_option(boss_pool)

		if boss_option == null:
			push_error("No valid boss encounters for Act %d!" % RunManager.current_act)
			return

		_create_option_button(boss_option)
		return

	var option_count := RunManager.encounter_random_range(
		min_options,
		max_options
	)

	var combat_pool := _get_combat_pool()
	var combat_option := _pick_weighted_option(combat_pool)

	if combat_option == null:
		push_error("No valid combat encounters for Act %d!" % RunManager.current_act)
		return

	_create_option_button(combat_option)

	var available_options: Array[TownOption] = []

	for option in other_options:
		if option != null and not option.is_combat:
			available_options.append(option)

	for i in range(option_count - 1):
		if available_options.is_empty():
			break

		var chosen := _pick_weighted_option(available_options)

		if chosen == null:
			break

		_create_option_button(chosen)
		available_options.erase(chosen)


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

	
	var index := RunManager.encounter_random_range(
		0,
		option.scene_pool.size() - 1
	)

	var destination: PackedScene = option.scene_pool[index]

	if destination == null:
		push_error("Encounter has a missing destination scene!")
		return

	get_tree().change_scene_to_packed(destination)
	
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			RunManager.current_day = 9
			get_viewport().set_input_as_handled()
			generate_options()
	
func _get_combat_pool() -> Array[TownOption]:
	match RunManager.current_act:
		1:
			return act_1_combat
		2:
			return act_2_combat
		3:
			return act_3_combat
		4:
			return act_4_combat

	return []
	
func _get_boss_pool() -> Array[TownOption]:
	match RunManager.current_act:
		1:
			return act_1_boss
		2:
			return act_2_boss
		3:
			return act_3_boss
		4:
			return act_4_boss

	return []
