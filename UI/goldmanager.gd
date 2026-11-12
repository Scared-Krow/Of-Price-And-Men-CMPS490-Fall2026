extends Node

signal gold_changed(new_amount: int)

var gold: int
var inventory: Array = []


func _ready() -> void:
	gold_changed.emit(gold)


# Checks if the player can afford something.
func can_afford(amount: int) -> bool:
	return gold >= amount


# Used whenever the player BUYS something.
func spend(amount: int) -> bool:
	if not can_afford(amount):
		return false

	gold -= amount
	gold_changed.emit(gold)

	return true


# Used whenever money is FORCEFULLY removed from the player.
func remove_gold(amount: int) -> void:
	gold = max(0, gold - amount)
	gold_changed.emit(gold)
	if gold <= 0:
		lose_run()


# Adds gold to the player.
func add_gold(amount: int) -> void:
	gold += amount
	gold_changed.emit(gold)


# Buys an item and adds it to the inventory.
func buy_item(item: ItemData) -> bool:
	if not spend(item.price):
		return false

	inventory.append(item)

	return true
	
func lose_run() -> void:
	return
