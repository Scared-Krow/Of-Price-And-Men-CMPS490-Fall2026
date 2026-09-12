extends Tower

func _process(_delta: float) -> void:
	if enemies.size() > 0:
		$Sprite2D.look_at(enemies[0].get_parent().global_position)


func _on_firerate_timeout() -> void:
	shoot.emit(position, $Sprite2D.rotation, Data.Projectile.Outrider_Bullet)
