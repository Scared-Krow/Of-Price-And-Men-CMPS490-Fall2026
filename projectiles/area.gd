class_name AreaTarget
extends Area2D

@export var lifetime := 0.1


func _ready() -> void:
	await get_tree().create_timer(lifetime).timeout
	queue_free()


func setup(start_position: Vector2) -> void:
	global_position = start_position
