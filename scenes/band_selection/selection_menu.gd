extends Control


const TOWER_GROUP_SCENE = preload(
	"res://scenes/band_selection/band_select.tscn"
)

var tower_groups: Array[TowerGroupData] = [
	preload("res://scenes/band_selection/bands/Prowlers.tres"),
	preload("res://scenes/band_selection/bands/Oracles of the Nine Divines.tres"),
	preload("res://scenes/band_selection/bands/Midnight Bliss.tres"),
]

var selected_group: TowerGroupData

func _ready() -> void:
	RunManager.run_seed = -1
	generate_groups()

func generate_groups() -> void:
	for group in tower_groups:
		var group_ui = TOWER_GROUP_SCENE.instantiate()

		$GroupContainer.add_child(group_ui)

		group_ui.setup(group)

		group_ui.group_selected.connect(_on_group_selected)


func _on_group_selected(group: TowerGroupData) -> void:
	selected_group = group

	print("Selected group: ", group.group_name)


func _on_confirmation_pressed() -> void:
	if selected_group == null:
		print("Please select a tower group first.")
		return

	if RunManager.run_seed != 0:
		RunManager.start_new_run(RunManager.run_seed)
	else:
		RunManager.start_new_run(-1)

	#set inventory size
	RunManager.inventory.max_towers = selected_group.max_towers

	#creates progress for all towers
	var starting_towers: Array[TowerProgress] = []

	for tower_data in selected_group.towers:
		var progress := TowerProgress.new(tower_data)
		starting_towers.append(progress)

	#add the towers to the inventory
	if not RunManager.inventory.add_towers(starting_towers):
		push_error("Failed to add starting towers!")
		return

	print("Confirmed: ", selected_group.group_name)
	print(
		"Inventory now contains: ",
		RunManager.inventory.current_towers,
		" towers"
	)
	GoldManager.set_gold(selected_group.starting_gold)

	get_tree().change_scene_to_file("res://scenes/town/town_select.tscn")
	
