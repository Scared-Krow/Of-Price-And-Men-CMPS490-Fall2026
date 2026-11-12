extends Node2D

@onready var line: Line2D = $Core

func setup(start: Vector2, end: Vector2) -> void:
	global_position = start

	var local_end := to_local(end)

	line.clear_points()
	line.visible = true

	var points := PackedVector2Array()
	var segments := 12
	var perpendicular := local_end.normalized().orthogonal()

	points.append(Vector2.ZERO)

	for i in range(1, segments):
		var progress := float(i) / segments
		var point := local_end * progress

		point += perpendicular * randf_range(-30.0, 30.0)
		points.append(point)

	points.append(local_end)

	line.points = points

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.15)
	tween.tween_callback(queue_free)
