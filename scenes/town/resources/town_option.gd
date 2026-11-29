class_name TownOption
extends Resource

@export var option_name: String = "Encounter"
@export_multiline var description: String = ""
@export var is_combat: bool = false

@export_range(0.0, 100.0, 0.5) var weight: float = 10.0

@export var scene_pool: Array[PackedScene] = []
