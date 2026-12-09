class_name ConeTarget
extends Area2D

var direction: float
var source: Node

@export var lifetime := 0.05
var damage: float = 0.0
var attack_range: float

func _ready() -> void:
	await get_tree().create_timer(lifetime).timeout
	queue_free()


func setup(
	start: Vector2,
	direction: float,
	tower_damage: float,
	tower_range: float = -1.0
) -> void:
	global_position = start
	global_rotation = direction
	damage = tower_damage
	attack_range = tower_range

	if attack_range > 0.0:
		scale = Vector2(attack_range, 1.0)
