extends Control

@export var tower_parent: Node2D

func can_place_tower(position: Vector2) -> bool:
	var query := PhysicsPointQueryParameters2D.new()

	query.position = position
	query.collide_with_areas = true
	query.collide_with_bodies = false

	var results = get_world_2d().direct_space_state.intersect_point(query)

	for result in results:
		if result.collider is Area2D:
			if result.collider.name == "ClickArea":
				return false

	return true

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return data is TowerData


func _drop_data(_position: Vector2, data: Variant) -> void:
	var tower_data := data as TowerData

	if tower_data == null:
		return

	if tower_data.tower_scene == null:
		return

	var placement_position = get_global_mouse_position()

	if not can_place_tower(placement_position):
		return

	if not GoldManager.can_afford(tower_data.cost):
		return

	GoldManager.spend(tower_data.cost)

	var tower = tower_data.tower_scene.instantiate()

	tower_parent.add_child(tower)
	tower.initialize(tower_data)

	tower.global_position = placement_position
