class_name TowerChange
extends EventEffect

enum ChangeType {
	ADD,
	REMOVE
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
