class_name TowerInventory
extends RefCounted

var towers: Array[TowerData] = []

var max_towers: int


var current_towers: int:
	get:
		return towers.size()


func add_tower(tower: TowerData) -> bool:
	if current_towers >= max_towers:
		return false

	towers.append(tower)
	current_towers += 1
	return true

#adds multiple, couldve maybe just made it the same as add_tower but idk
func add_towers(new_towers: Array[TowerData]) -> bool:
	if current_towers + new_towers.size() > max_towers:
		return false

	for tower in new_towers:
		towers.append(tower)
		current_towers += 1

	return true

func remove_tower(tower: TowerData):
	towers.erase(tower)
	current_towers -= 1


func has_tower(tower: TowerData) -> bool:
	return tower in towers

#is the tower inventory full?
func is_full() -> bool:
	return current_towers >= max_towers


# Check if inventory has space
func has_space() -> bool:
	return current_towers < max_towers
