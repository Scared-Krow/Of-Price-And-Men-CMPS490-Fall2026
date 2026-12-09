extends Node

signal gold_changed(new_amount: int)

var gold: int
var inventory: Array = []

func _ready() -> void:
	gold_changed.emit(gold)


func can_afford(amount: int) -> bool:
	return gold > amount

#remove gold but it cant spend more than you have
func spend(amount: int) -> bool:
	if not can_afford(amount):
		return false

	gold -= amount
	gold_changed.emit(gold)
	if gold <= 0:
		lose_run()

	return true

func remove_gold(amount: int) -> void:
	gold = max(0, gold - amount)
	gold_changed.emit(gold)
	if gold <= 0:
		lose_run()


func add_gold(amount: int) -> void:
	gold += amount
	gold_changed.emit(gold)

func set_gold(amount: int) -> void:
	gold = amount
	gold_changed.emit(gold)

#add items
func buy_item(item: ItemData) -> bool:
	if not spend(item.price):
		return false

	inventory.append(item)
	return true
	
#add towers
func buy_tower(tower: TowerProgress) -> bool:
	if not spend(tower.shop_price):
		return false

	RunManager.inventory.add_tower(tower)
	return true
	
func lose_run() -> void:
	get_tree().change_scene_to_file("res://UI/lose_screen.tscn")
