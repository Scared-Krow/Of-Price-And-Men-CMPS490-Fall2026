extends Node2D

@onready var line: Line2D = $Core

@export var max_range: float
@export var segments: int = 64
@export var pulse_duration: float = 0.25
@export var line_width: float = 3.0

func setup(start: Vector2, tower_range: float) -> void:
	global_position = start
	max_range = tower_range

	line.width = line_width
	line.default_color = Color(0.454, 0.743, 0.84, 0.753)
	line.closed = true

	modulate.a = 1.0

	var tween := create_tween()

	tween.tween_method(
		update_pulse,
		0.0,
		1.0,
		pulse_duration
	)

	tween.parallel().tween_property(
		self,
		"modulate:a",
		0.0,
		pulse_duration
	)

	tween.tween_callback(queue_free)


func update_pulse(progress: float) -> void:
	var points := PackedVector2Array()
	var current_radius: float = max_range * progress

	for i in range(segments):
		var angle: float = TAU * float(i) / float(segments)

		points.append(
			Vector2(cos(angle), sin(angle)) * current_radius
		)

	line.points = points
