extends Panel

@onready var name_label = $HBoxContainer/Name
@onready var range_label = $HBoxContainer/Range
@onready var damage_label = $HBoxContainer/Damage
@onready var fire_rate_label = $HBoxContainer/Firerate


func _ready() -> void:
	print("TowerStats initialized")
	print("Children: ", get_children())

	print("HBoxContainer exists: ", has_node("HBoxContainer"))

	if has_node("HBoxContainer"):
		print("Name exists: ", has_node("HBoxContainer/Name"))

	add_to_group("tower_stats")
	hide()


func display_tower(tower: Tower) -> void:
	name_label.text = tower.name
	range_label.text = "Range: %s" % tower.attack_range
	damage_label.text = "Damage: %s" % tower.damage
	fire_rate_label.text = "Fire Rate: %s" % tower.fire_rate

	show()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var space_state = get_world_2d().direct_space_state

			var query = PhysicsPointQueryParameters2D.new()
			query.position = get_global_mouse_position()
			query.collide_with_areas = true
			query.collide_with_bodies = false

			var results = space_state.intersect_point(query)

			for result in results:
				if result.collider.name == "ClickArea":
					return

			deselect_all_towers()


func deselect_all_towers() -> void:
	for tower in get_tree().get_nodes_in_group("towers"):
		if tower.selected:
			tower.deselect()

	hide()
