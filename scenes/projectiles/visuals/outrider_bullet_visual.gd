extends Node2D

@onready var line: Line2D = $Core
@onready var particles: GPUParticles2D = $GPUParticles2D

func setup(start: Vector2, end: Vector2) -> void:
	global_position = start

	var local_end := to_local(end)

	line.points = PackedVector2Array([
		Vector2.ZERO,
		local_end
	])

	particles.emitting = true

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.15)
	tween.tween_callback(queue_free)
