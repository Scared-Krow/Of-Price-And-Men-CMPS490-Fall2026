class_name SingleTarget extends RayCast2D

func _ready() -> void:
	add_to_group("attack")

var direction: float

func setup(pos: Vector2, angle: float, projectile_enum):
	global_position = pos
	rotation = angle
	target_position = Vector2.RIGHT * 1000
	
