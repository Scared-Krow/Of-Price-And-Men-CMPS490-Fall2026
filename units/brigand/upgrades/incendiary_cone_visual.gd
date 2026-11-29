
extends Node2D

@onready var lines: Array[Line2D] = [
	$Core,
	$Core2,
	$Core3,
	$Core4,
	$Core5
]

@export var cone_angle: float = 50.0
@export var range: float = 145.0
@export var line_color: Color = Color(0.927, 0.899, 0.088, 0.965)

func setup(start: Vector2, direction: Vector2) -> void:
	global_position = start
	
	var base_angle := direction.angle()
	var half_angle := deg_to_rad(cone_angle / 2.0)

	for line in lines:
		var angle := randf_range(
			base_angle - half_angle,
			base_angle + half_angle
		)

		var length := randf_range(range * 0.8, range)
		var end_point := Vector2.RIGHT.rotated(angle) * length

		line.points = PackedVector2Array([
			Vector2.ZERO,
			end_point
		])

		var gradient := Gradient.new()

		gradient.set_color(0, Color(1.0, 0.461, 0.17, 1.0))
		gradient.set_color(1, Color(0.992, 0.939, 0.258, 0.965))


		line.gradient = gradient

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.12)
	tween.tween_callback(queue_free)
