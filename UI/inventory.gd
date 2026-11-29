extends Control

@export var slot_scene: PackedScene

@onready var grid: GridContainer = $GridContainer


func _ready() -> void:
	refresh_inventory()


func refresh_inventory() -> void:
	for child in grid.get_children():
		child.queue_free()

	for tower_progress in RunManager.inventory.towers:
		var slot: TowerSlot = slot_scene.instantiate()

		slot.tower_progress = tower_progress
		grid.add_child(slot)
