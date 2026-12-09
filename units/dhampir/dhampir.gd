extends Tower

@export var projectile_scene: PackedScene

@onready var active_upgrade: TowerUpgrade

func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()

func _ready() -> void:
	can_see_fliers = true
	
func update_stats() -> void:
	update_tower_stats()
	detection_collision.shape.radius = attack_range
	firerate.wait_time = fire_rate
	update_range_indicator()

func _shoot() -> void:
	var targets: Array[Area2D] = get_priority_targets(2, target)

	if targets.is_empty() or projectile_scene == null:
		return

	for enemy: Area2D in targets:
		var angle: float = (
			enemy.global_position - global_position
		).angle()

		var projectile = projectile_scene.instantiate()
		get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)
		projectile.setup(global_position, angle, damage)
