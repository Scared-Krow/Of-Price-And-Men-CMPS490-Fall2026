class_name TowerInventory
extends RefCounted

var towers: Array[TowerData] = []


func add_tower(tower: TowerData):
	towers.append(tower)


func add_towers(new_towers: Array[TowerData]):
	for tower in new_towers:
		add_tower(tower)


func remove_tower(tower: TowerData):
	towers.erase(tower)


func has_tower(tower: TowerData) -> bool:
	return tower in towers
