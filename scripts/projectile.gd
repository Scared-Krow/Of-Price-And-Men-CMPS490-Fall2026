class_name Projectile extends Area2D

var direction: Vector2
var speed = 2000

func setup(pos, angle, projectile_enum):
	pos = position
	direction = Vector2.DOWN.rotated(angle)
	rotation = angle
	
func _process(delta: float) -> void:
	position += direction * speed * delta
