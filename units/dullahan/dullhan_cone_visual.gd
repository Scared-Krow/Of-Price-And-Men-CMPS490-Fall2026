extends Node2D

@export var cone_angle: float = 55.0
@export var start_angle: float = 6.0      # how narrow the flame is at first
@export var range: float = 110.0
@export var particle_lifetime: float = 0.35
@export var particle_amount: int = 60

func setup(start: Vector2, direction: Vector2) -> void:
	global_position = start
	rotation = direction.angle()  

	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	_add_flames(additive)

	await get_tree().create_timer(particle_lifetime * 2.0 + 0.1).timeout
	queue_free()


func _add_flames(mat: Material) -> void:
	var p := CPUParticles2D.new()
	p.material = mat
	p.texture = _make_flame_texture()

	p.one_shot = true
	p.amount = particle_amount
	p.lifetime = particle_lifetime
	p.explosiveness = 0.0        
	p.randomness = 0.4
	p.local_coords = false

	p.direction = Vector2.RIGHT
	p.spread = start_angle       
	p.gravity = Vector2.ZERO

	var speed := 2.0 * range / particle_lifetime
	p.initial_velocity_min = speed * 0.8
	p.initial_velocity_max = speed * 1.1
	p.damping_min = speed * 0.8 / particle_lifetime
	p.damping_max = speed * 1.1 / particle_lifetime

	p.angle_min = -20.0
	p.angle_max = 20.0
	p.hue_variation_min = -0.06
	p.hue_variation_max = 0.04

	p.scale_amount_min = 1.0
	p.scale_amount_max = 1.6
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.3))
	curve.add_point(Vector2(0.4, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = curve

	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.15, 0.5, 1.0])
	ramp.colors = PackedColorArray([
		Color(0.95, 1.0, 0.7, 1.0),
		Color(0.35, 1.0, 0.15, 0.9),
		Color(0.0, 0.0, 0.0, 0.35),
		Color(0.0, 0.0, 0.0, 0.0),
	])
	p.color_ramp = ramp

	add_child(p)
	p.emitting = true

	create_tween().tween_property(p, "spread", cone_angle / 2.0, particle_lifetime)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _make_flame_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([
		Color(1, 1, 1, 1),
		Color(1, 1, 1, 0.35),
		Color(1, 1, 1, 0.0),
	])

	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 64
	tex.height = 64
	return tex
