extends Node2D

@onready var tower_container: Node2D = $Towers
@onready var stats_panel = $UI/CanvasLayer/TowerStats

var selected_tower: Tower = null


func _ready() -> void:
	for tower in tower_container.get_children():
		if tower is Tower:
			connect_tower(tower)


func connect_tower(tower: Tower) -> void:
	if not tower.selection_requested.is_connected(select_tower):
		tower.selection_requested.connect(select_tower)


func select_tower(tower: Tower) -> void:
	if selected_tower == tower:
		return

	deselect_current_tower()

	selected_tower = tower
	selected_tower.select()

	stats_panel.display_tower(selected_tower)


func deselect_current_tower() -> void:
	if selected_tower:
		selected_tower.deselect()

	selected_tower = null
	stats_panel.hide()
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			deselect_current_tower()
