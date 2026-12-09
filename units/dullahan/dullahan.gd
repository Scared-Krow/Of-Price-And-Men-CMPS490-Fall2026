extends Tower

@export var projectile_scene: PackedScene

@onready var active_upgrade: TowerUpgrade

var damage_bonus = 2

func initialize(tower_progress: TowerProgress) -> void:
	super.initialize(tower_progress)
	active_upgrade = progress.selected_upgrade
	update_stats()

func update_stats() -> void:
	if active_upgrade is FanTheFlames:
		damage_bonus = 3
	
	update_tower_stats()
	detection_collision.shape.radius = attack_range
	firerate.wait_time = fire_rate
	update_range_indicator()

func _ready() -> void:
	can_see_fliers = true


func _shoot() -> void:
	var targets: Array[Area2D] = get_priority_targets(1, target)

	if targets.is_empty():
		return

	if projectile_scene == null:
		print("ERROR: No projectile scene assigned!")
		return

	var target: Area2D = targets[0]

	if not is_instance_valid(target):
		return

	var angle: float = (
		target.global_position - global_position
	).angle()

	var shot_damage: float = modify_damage(damage, target)
	
	var projectile = projectile_scene.instantiate()
	projectile.source = self

	get_tree().current_scene.get_node("Projectiles").add_child.call_deferred(projectile)

	projectile.setup(
			global_position,
			angle,
			shot_damage,
		)

func modify_damage(current_damage: float, enemy: Area2D) -> float:
	for status in enemy.active_status_effects:
		if status.effect.effect_name == "Burn":
			return current_damage * bonus_damage

	return current_damage
