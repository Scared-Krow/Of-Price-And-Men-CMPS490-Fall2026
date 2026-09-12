extends Tower

func _on_firerate_timeout() -> void:
	if (enemies[0]!=null):
		shoot.emit(position, atan2((position.x - enemies[0].position.x),(position.y - enemies[0].position.y)), Data.Projectile.Outrider_Bullet)
