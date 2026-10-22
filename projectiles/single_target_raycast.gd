class_name SingleTarget extends RayCast2D

var direction: float

func setup(pos: Vector2, angle: float):
	global_position = pos
	rotation = angle
	target_position = Vector2.RIGHT * 1000
	
