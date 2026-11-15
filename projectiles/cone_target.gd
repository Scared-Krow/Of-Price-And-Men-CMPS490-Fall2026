class_name ConeTarget
extends Area2D

var direction: float

@export var lifetime := 0.05
var damage: float = 0.0

func _ready() -> void:
	await get_tree().create_timer(lifetime).timeout
	queue_free()


func setup(start_position: Vector2, direction: float, tower_damage: float) -> void:
	global_position = start_position
	self.direction = direction
	rotation = direction
	damage = tower_damage
