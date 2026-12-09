extends Node2D

@onready var lines: Array[Line2D] = [
	$Core,
	$Core2,
	$Core3
]

@export var cone_angle: float = 60.0
@export var segments: int = 24
@export var arc_color: Color = Color(1.0, 1.0, 1.0, 0.922)

func setup(start: Vector2, direction: Vector2, attack_range: float) -> void:
	global_position = start

	var base_angle: float = direction.angle()
	var half_angle: float = deg_to_rad(cone_angle / 2.0)

	var radiuses: Array[float] = [
		attack_range - 50.0,
		attack_range - 25.0,
		attack_range
	]

	for i in range(3):
		var points := PackedVector2Array()

		for j in range(segments + 1):
			var t: float = float(j) / float(segments)
			var angle: float = base_angle - half_angle + t * half_angle * 2.0

			var point: Vector2 = Vector2(
				cos(angle),
				sin(angle)
			) * radiuses[i]

			points.append(point)

		lines[i].points = points
		lines[i].default_color = arc_color

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.12)
	tween.tween_callback(queue_free)
