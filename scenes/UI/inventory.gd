extends Control

@export var slot_scene: PackedScene
@export var towers: Array[TowerData]

@onready var grid: GridContainer = $GridContainer


func _ready() -> void:
	for tower_data in towers:
		var slot: TowerSlot = slot_scene.instantiate()

		slot.tower_data = tower_data
		grid.add_child(slot)
