extends Node2D

@onready var line: Line2D = $Core

@export var cone_angle: float = 60.0
@export var range: float = 110.0
@export var segments: int = 32

func setup(start: Vector2, direction: Vector2) -> void:
	global_position = start

	var half_angle := deg_to_rad(cone_angle / 2.0)
	var base_angle := direction.angle()

	var points := PackedVector2Array()

	for i in range(segments + 1):
		var t := float(i) / segments
		var angle := base_angle - half_angle + t * half_angle * 2.0

		points.append(Vector2(cos(angle), sin(angle)) * range)

	line.points = points
	
	line.default_color = Color(1.0, 1.0, 1.0, 1.0)

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.12)
	tween.tween_callback(queue_free)
