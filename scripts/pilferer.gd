extends Area2D

var path_follow: PathFollow2D 
var speed := 200.0 
var health := 16



func setup(new_path_follow: PathFollow2D): 
	path_follow = new_path_follow 
	
func _process(delta: float) -> void: 
	path_follow.progress += speed * delta 
	if path_follow.progress_ratio >= 0.99: 
		queue_free() 
		
func take_damage(amount: int) -> void:
	health -= amount 
	print("Enemy took ", amount, " damage. Health: ", health) 
	if health <= 0: 
		queue_free()
