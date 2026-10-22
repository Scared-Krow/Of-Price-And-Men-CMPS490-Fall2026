extends Control

const TOWER_GROUP_SCENE = preload(
	"res://scenes/band_selection/band_select.tscn"
)

var tower_groups: Array[TowerGroupData] = [
	preload("res://scenes/band_selection/bands/Prowlers.tres"),
]

var selected_group: TowerGroupData

func _ready() -> void:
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

	RunManager.inventory.add_towers(selected_group.towers)

	print("Confirmed: ", selected_group.group_name)
	print("Inventory now contains: ", RunManager.inventory.towers.size(), " towers")
	get_tree().change_scene_to_file("res://levels/test_scene.tscn")
