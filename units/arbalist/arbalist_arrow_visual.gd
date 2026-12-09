extends Node2D

@onready var line: Line2D = $Core

func setup(start: Vector2, end: Vector2) -> void:
	global_position = start

	var local_end := to_local(end) * 2.5

	line.points = PackedVector2Array([
		Vector2.ZERO,
		local_end
	])

	var gradient := Gradient.new()

	gradient.colors = PackedColorArray([
	Color(1, 1, 1, 0.0),
	Color(1, 1, 1, 1.0)  
])

	gradient.offsets = PackedFloat32Array([0.0, 0.8])

	line.gradient = gradient

	var tween := create_tween()

	tween.tween_property(
		gradient,
		"offsets",
		PackedFloat32Array([0.9, 1.0]),
		0.08
	)

	tween.tween_callback(queue_free)
