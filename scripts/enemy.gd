extends Area2D
var path_follow: PathFollow2D

var speed = 250

func setup(new_path_follow: PathFollow2D):
	path_follow = new_path_follow

func _process(delta: float) -> void:
	path_follow.progress += speed * delta
	if path_follow.progress_ratio >= 0.99:
		queue_free()
