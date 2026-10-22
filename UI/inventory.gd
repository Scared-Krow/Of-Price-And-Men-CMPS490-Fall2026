extends Control

@export var slot_scene: PackedScene

@onready var grid: GridContainer = $GridContainer


func _ready() -> void:
	refresh_inventory()


func refresh_inventory() -> void:
	for child in grid.get_children():
		child.queue_free()

	for tower_data in RunManager.inventory.towers:
		var slot: TowerSlot = slot_scene.instantiate()

		slot.tower_data = tower_data
		grid.add_child(slot)
