extends Control

signal group_selected(group: TowerGroupData)

var group_data: TowerGroupData


func setup(data: TowerGroupData) -> void:
	group_data = data

	$Button/VBoxContainer/GroupName.text = data.group_name
	
	for tower in data.towers:
		#later create tower display
		pass


func _on_button_pressed() -> void:
	group_selected.emit(group_data)
