extends Control

@export var tower_parent: Node2D


func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return data is TowerData


func _drop_data(_position: Vector2, data: Variant) -> void:
	var tower_data := data as TowerData

	if tower_data == null:
		print("ERROR: No TowerData")
		return

	if tower_data.tower_scene == null:
		print("ERROR: No tower scene")
		return

	if not GoldManager.can_afford(tower_data.cost):
		print("Not enough gold!")
		return

	GoldManager.spend(tower_data.cost)

	var tower = tower_data.tower_scene.instantiate()

	tower_parent.add_child(tower)
	tower.initialize(tower_data)

	tower.global_position = get_global_mouse_position()

	print("SPAWNED TOWER: ", tower)
	print("GOLD REMAINING: ", GoldManager.gold)
