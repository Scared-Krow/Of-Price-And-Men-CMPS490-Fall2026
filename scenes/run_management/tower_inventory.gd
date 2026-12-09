class_name TowerInventory
extends RefCounted

var towers: Array[TowerProgress] = []

var max_towers: int


var current_towers: int:
	get:
		return towers.size()


func add_tower(progress: TowerProgress) -> bool:
	if is_full():
		return false

	if progress == null:
		return false

	if has_tower_data(progress.tower_data):
		return false

	towers.append(progress)
	return true


func add_towers(new_towers: Array[TowerProgress]) -> bool:
	if current_towers + new_towers.size() > max_towers:
		return false

	for progress in new_towers:
		if progress == null:
			return false

		if has_tower_data(progress.tower_data):
			return false

	for progress in new_towers:
		towers.append(progress)

	return true


func remove_tower_by_data(tower_data: TowerData) -> bool:
	for progress in towers:
		if progress.tower_data == tower_data:
			towers.erase(progress)
			return true

	return false
	
func remove_tower(progress: TowerProgress) -> bool:
	var index := towers.find(progress)

	if index == -1:
		return false

	towers.remove_at(index)
	return true

func has_tower_data(tower_data: TowerData) -> bool:
	for progress in towers:
		if progress.tower_data == tower_data:
			return true

	return false


func has_tower(progress: TowerProgress) -> bool:
	return progress in towers


func is_full() -> bool:
	return current_towers >= max_towers


func has_space() -> bool:
	return current_towers < max_towers

func replace_tower(
	old_tower: TowerProgress,
	new_tower: TowerProgress
) -> bool:

	if old_tower == null or new_tower == null:
		return false

	if not has_tower(old_tower):
		return false

	if has_tower_data(new_tower.tower_data):
		return false

	var index := towers.find(old_tower)

	towers[index] = new_tower

	return true

func award_exp(amount: int = 1) -> void:
	for progress in towers:
		if progress.gain_exp(amount):
			pass
