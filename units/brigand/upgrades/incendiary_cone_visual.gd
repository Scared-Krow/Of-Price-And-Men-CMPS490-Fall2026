
extends Node2D

@onready var lines: Array[Line2D] = [
	$Core,
	$Core2,
	$Core3,
	$Core4,
	$Core5
]

@export var cone_angle: float = 50.0
@export var line_color: Color = Color(0.927, 0.899, 0.088, 0.965)

func setup(start: Vector2, direction: Vector2, attack_range: float) -> void:
	global_position = start

	var base_angle := direction.angle()
	var half_angle := deg_to_rad(cone_angle / 2.0)

	var left_angle := base_angle - half_angle
	var right_angle := base_angle + half_angle

	var angles: Array[float] = [
		left_angle,
		randf_range(left_angle, right_angle),
		randf_range(left_angle, right_angle),
		randf_range(left_angle, right_angle),
		right_angle
	]

	for i in range(lines.size()):
		var angle := angles[i]
		var end_point := Vector2.RIGHT.rotated(angle) * attack_range

		lines[i].points = PackedVector2Array([
			Vector2.ZERO,
			end_point
		])


		var gradient := Gradient.new()

		gradient.set_color(0, Color(1.0, 0.461, 0.17, 1.0))
		gradient.set_color(1, Color(0.992, 0.939, 0.258, 0.965))


		lines[i].gradient = gradient

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.12)
	tween.tween_callback(queue_free)
