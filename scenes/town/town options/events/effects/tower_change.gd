class_name TowerChange
extends EventEffect

enum ChangeType {
	ADD,
	REMOVE,
	ADD_RANDOM
}

@export var change_type: ChangeType = ChangeType.ADD

@export_category("Towers")
@export var towers: Array[TowerData] = []


func execute() -> void:
	var inventory: TowerInventory = RunManager.inventory

	match change_type:
		ChangeType.ADD:
			add_towers(inventory)

		ChangeType.REMOVE:
			remove_towers(inventory)

		ChangeType.ADD_RANDOM:
			add_random_tower(inventory)


func add_towers(inventory: TowerInventory) -> void:
	for tower_data in towers:
		if tower_data == null:
			continue

		var progress := TowerProgress.new(tower_data)

		if inventory.add_tower(progress):
			print("Added tower: ", tower_data.tower_name)
		else:
			print("Could not add tower: ", tower_data.tower_name)


func remove_towers(inventory: TowerInventory) -> void:
	for tower_data in towers:
		if tower_data == null:
			continue

		if inventory.remove_tower_by_data(tower_data):
			print("Removed tower: ", tower_data.tower_name)
		else:
			print("Could not find tower: ", tower_data.tower_name)
			
func add_random_tower(inventory: TowerInventory) -> void:
	var available_towers: Array[TowerData] = []

	for tower_data in DatabaseManager.DATABASE.towers:
		if tower_data == null:
			continue
			
		if inventory.has_tower_data(tower_data):
			continue

		available_towers.append(tower_data)

	if available_towers.is_empty():
		print("No available towers to add!")
		return

	var index := RunManager.result_random_range(
		0,
		available_towers.size() - 1
	)

	var selected_tower: TowerData = available_towers[index]
	var progress := TowerProgress.new(selected_tower)

	if inventory.add_tower(progress):
		print("Added random tower: ", selected_tower.tower_name)
	else:
		print("Could not add random tower: ", selected_tower.tower_name)
