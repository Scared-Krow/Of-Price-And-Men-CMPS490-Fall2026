class_name GameDatabase
extends Resource

@export_group("Towers")
@export var towers: Array[TowerData] = []

@export_group("Items")
@export var common_items: Array[ItemData] = []
@export var uncommon_items: Array[ItemData] = []
@export var rare_items: Array[ItemData] = []
