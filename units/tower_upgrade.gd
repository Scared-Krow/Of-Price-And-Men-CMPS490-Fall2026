class_name TowerUpgrade
extends Resource

@export var upgrade_id: String
@export var upgrade_name: String
@export_multiline var description: String
@export var upgrade_cost: int

func activate(tower: Tower) -> void:
	pass
