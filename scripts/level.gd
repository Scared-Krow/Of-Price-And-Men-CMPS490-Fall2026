extends Node2D

var enemy_scene = preload("res://scenes/enemies/test_enemy.tscn")
var projectile_scene = preload("res://scenes/projectiles/outrider_bullet.tscn")

func _ready() -> void:
	var path_follow = PathFollow2D.new()
	var enemy = enemy_scene.instantiate()
	enemy.setup(path_follow)
	path_follow.add_child(enemy)
	$Path2D.add_child(path_follow)
	$Towers/Outrider.connect('shoot',create_projectile)

func create_projectile (pos: Vector2, angle: float, projectile_enum: Data.Projectile):
	var projectile = projectile_scene.instantiate()
	projectile.setup(pos, angle, projectile_enum)
	$Projectiles.add_child(projectile)
