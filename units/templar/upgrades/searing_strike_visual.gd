extends Node2D

@onready var line: Line2D = $Core

@export var max_range: float
@export var segments: int = 32
@export var arc_angle: float = 150.0
@export var rotation_duration: float = 0.25
@export var rotations: float = 1.0

func setup(start: Vector2, tower_range: float) -> void:
	global_position = start
	max_range = tower_range - 16

	line.width = 30.0
	line.default_color = Color.WHITE
	line.clear_points()

	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.4, 0.8, 1.0])
	gradient.colors = PackedColorArray([
	Color(1.0, 0.15, 0.15, 0.69), 
	Color(1.0, 0.589, 0.15, 1.0),  
	Color(1.0, 0.85, 0.2, 1.0),   
	Color(1.0, 1.0, 0.9, 1.0),    
	])

	line.gradient = gradient

	modulate.a = 1.0

	var tween := create_tween()

	tween.tween_method(
	update_sweep,
	-PI / 2.0,
	-PI / 2.0 + TAU * rotations,
	rotation_duration
	)

	tween.parallel().tween_property(
		self,
		"modulate:a",
		0.0,
		rotation_duration
	)

	tween.tween_callback(queue_free)

	
func update_sweep(angle: float) -> void:
	var points := PackedVector2Array()
	var half_angle: float = deg_to_rad(arc_angle / 2.0)

	for i in range(segments + 1):
		var t: float = float(i) / float(segments)

		var current_angle: float = angle - half_angle + t * half_angle * 2.0

		points.append(
			Vector2(cos(current_angle), sin(current_angle)) * max_range
		)

	line.points = points
