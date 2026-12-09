class_name AreaTarget
extends Area2D

@export var lifetime := 0.1

var damage: float = 0.0
var attack_range: float = 0.0
var source: Node

func _ready() -> void:
	await get_tree().create_timer(lifetime).timeout
	queue_free()


func setup(start_position: Vector2, tower_damage: float, tower_range: float) -> void:
	global_position = start_position
	damage = tower_damage
	attack_range = tower_range

	var collision: CollisionShape2D = $CollisionShape2D

	if collision.shape is CircleShape2D:
		collision.shape = collision.shape.duplicate()
		collision.shape.radius = attack_range
