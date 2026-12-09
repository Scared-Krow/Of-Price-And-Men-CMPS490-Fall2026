extends Node2D

@onready var cone: Polygon2D = $Cone
@onready var core: Polygon2D = $Core

@export var cone_angle: float = 60.0
@export var segments: int = 32
@export var core_width_ratio: float = 0.35  
@export var duration: float = 0.50

func setup(start: Vector2, direction: Vector2, attack_range: float) -> void:
	global_position = start
	rotation = direction.angle() 

	_build_cone(cone, cone_angle, attack_range,
		Color(1.0, 0.883, 0.46, 0.6),   
		Color(1.0, 1.0, 1.0, 0.0))   

	_build_cone(core, cone_angle * core_width_ratio, attack_range * 0.9,
		Color(0.93, 0.833, 0.484, 1.0),
		Color(0.76, 0.691, 0.441, 0.639))

	scale = Vector2(0.2, 1.0)
	modulate.a = 1.0

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale:x", 1.0, duration * 0.4)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, duration)\
		.set_delay(duration * 0.3)
	tween.chain().tween_callback(queue_free)


func _build_cone(poly: Polygon2D, angle_deg: float, length: float,
		near_color: Color, far_color: Color) -> void:
	var half_angle := deg_to_rad(angle_deg / 2.0)

	var points := PackedVector2Array()
	var colors := PackedColorArray()

	points.append(Vector2.ZERO)
	colors.append(near_color)

	for i in range(segments + 1):
		var t := float(i) / segments
		var angle := -half_angle + t * half_angle * 2.0
		points.append(Vector2(cos(angle), sin(angle)) * length)
		colors.append(far_color)

	poly.polygon = points
	poly.vertex_colors = colors
