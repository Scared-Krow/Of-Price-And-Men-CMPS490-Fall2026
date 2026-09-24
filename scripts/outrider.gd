extends Tower


func _on_firerate_timeout() -> void:
	if enemies.size() > 0 and enemies[0] != null:
		var angle = (
			enemies[0].global_position - global_position
		).angle()

		shoot.emit(
			global_position,
			angle+.1,
			Data.Projectile.Outrider_Bullet
		)
