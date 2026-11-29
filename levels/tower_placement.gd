extends Control

@export var tower_parent: Node2D
@export var placement_regions: Array[TowerPlacementRegion] = []

func _ready() -> void:
	add_to_group("tower_placement")

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	return data is TowerProgress

func is_inside_placement_region(world_position: Vector2) -> bool:
	for region in placement_regions:
		if region.allows_placement(world_position):
			return true

	return false


func can_place_tower(world_position: Vector2) -> bool:

	if not is_inside_placement_region(world_position):
		return false

	var query := PhysicsPointQueryParameters2D.new()

	query.position = world_position
	query.collide_with_areas = true
	query.collide_with_bodies = false

	var results = get_world_2d().direct_space_state.intersect_point(query)

	for result in results:
		if result.collider is Area2D:
			if result.collider.name == "ClickArea":
				return false

	return true


func _drop_data(_position: Vector2, data: Variant) -> void:
	var tower_progress := data as TowerProgress

	if tower_progress == null:
		return

	var tower_data := tower_progress.tower_data

	if tower_data == null or tower_data.tower_scene == null:
		return

	var placement_position := get_global_mouse_position()

	if not can_place_tower(placement_position):
		return

	if not GoldManager.can_afford(tower_data.cost):
		print("Not enough gold!")
		return

	if not GoldManager.spend(tower_data.cost):
		return

	var tower = tower_data.tower_scene.instantiate()
	tower_parent.add_child(tower)

	tower.initialize(tower_progress)
	tower.global_position = placement_position
