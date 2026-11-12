
extends Node2D

@onready var line: Line2D = $Core

func setup(start: Vector2, end: Vector2) -> void:
	global_position = start

	var local_end := to_local(end)

	line.points = PackedVector2Array([
		Vector2.ZERO,
		local_end
	])

	var gradient := Gradient.new()
	gradient.set_color(0, Color(0.946, 0.329, 0.357, 0.1))
	gradient.set_color(1, Color(0.924, 0.223, 0.454, 1.0))

	line.gradient = gradient

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.1)
	tween.tween_callback(queue_free)
