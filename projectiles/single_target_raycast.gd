class_name SingleTarget
extends RayCast2D

var direction: float
var damage: float = 0.0
var source: Node

func setup(pos: Vector2, angle: float, tower_damage: float) -> void:
	global_position = pos
	rotation = angle
	target_position = Vector2.RIGHT * 1000
	damage = tower_damage
