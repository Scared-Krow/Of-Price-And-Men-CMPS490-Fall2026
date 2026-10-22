extends Node2D

var enemy_scene = preload("res://enemies/enemy_types/pilferer/pilferer.tscn")

func _ready() -> void:
	var path_follow = PathFollow2D.new()
	var enemy = enemy_scene.instantiate()

	enemy.setup(path_follow)

	path_follow.add_child(enemy)
	$Path2D.add_child(path_follow)
