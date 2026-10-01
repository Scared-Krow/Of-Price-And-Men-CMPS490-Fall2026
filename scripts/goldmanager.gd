extends Node

signal gold_changed(new_amount: int)

@export var starting_gold: int = 500

var gold: int


func _ready() -> void:
	gold = starting_gold
	gold_changed.emit(gold)


func can_afford(amount: int) -> bool:
	return gold >= amount


func spend(amount: int) -> bool:
	if not can_afford(amount):
		return false

	gold -= amount
	gold_changed.emit(gold)

	return true


func add_gold(amount: int) -> void:
	gold += amount
	gold_changed.emit(gold)
