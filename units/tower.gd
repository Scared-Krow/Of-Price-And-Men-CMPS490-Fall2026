class_name Tower
extends Node2D

var enemies: Array[Area2D] = []
var can_fire: bool = true
var progress: TowerProgress

#upgrade & tower effects
var projectile_effects: Array[StatusEffect] = []
var upgrade_timer: Timer
var upgrade_ready: bool = false
var wave_active: bool = false

@export var tower_data: TowerData

@onready var detection_area: Area2D = $EnemyDetection
@onready var detection_collision: CollisionShape2D = $EnemyDetection/CollisionShape2D
@onready var firerate: Timer = $Firerate
@onready var click_area: Area2D = $ClickArea
@onready var range_indicator: Polygon2D = $RangeIndicator

@export var can_see_fliers: bool = false
@export var can_see_stealthed: bool = false

@onready var stats_panel = get_tree().get_first_node_in_group("tower_stats")
@export_group("Tower Stats")
@export var attack_range: float 
@export var damage: float
@export var fire_rate: float

@export_group("Range Display")
@export var range_color: Color = Color(0.2, 0.7, 1.0, 0.2)

var selected: bool = false

func initialize(tower_progress: TowerProgress) -> void:
	progress = tower_progress
	tower_data = progress.tower_data

	update_tower_stats()
	
func _enter_tree() -> void:
	add_to_group("towers")
	

func _ready() -> void:
	if tower_data != null:
		apply_tower_data()
	
	#failsafe
	if not firerate.timeout.is_connected(_on_firerate_timeout):
		firerate.timeout.connect(_on_firerate_timeout)

	update_range_indicator()
	update_tower_stats()
	hide_area()


func apply_tower_data() -> void:
	if tower_data == null:
		return

	attack_range = tower_data.attack_range
	damage = tower_data.damage
	fire_rate = tower_data.fire_rate

#unsure if this is even necessary now, keeping as failsafe
func update_tower_stats() -> void:
	if tower_data == null:
		push_error("Tower has no TowerData assigned!")
		return

	var level_bonus := progress.tower_level

	damage = (tower_data.damage + tower_data.level_damage_increase * level_bonus)
	attack_range = (tower_data.attack_range + tower_data.level_range_increase * level_bonus)
	fire_rate = maxf(0.05, tower_data.fire_rate - tower_data.level_fire_rate_decrease * level_bonus)

	if detection_collision.shape is CircleShape2D:
		detection_collision.shape.radius = attack_range

	firerate.wait_time = fire_rate

	update_range_indicator()
	
	
func get_enemy_progress(enemy: Area2D) -> float:
	var current: Node = enemy

	while current != null:
		if current is PathFollow2D:
			return current.progress_ratio

		current = current.get_parent()

	return -1.0


func get_priority_targets(amount: int) -> Array[Area2D]:
	var targets: Array[Area2D] = []

	for i in range(enemies.size() - 1, -1, -1):
		if not can_target(enemies[i]):
			enemies.remove_at(i)

	var sorted_enemies := enemies.duplicate()
	sorted_enemies.sort_custom(
		func(a: Area2D, b: Area2D) -> bool:
			return get_enemy_progress(a) > get_enemy_progress(b)
	)

	for enemy in sorted_enemies:
		if targets.size() >= amount:
			break

		if get_enemy_progress(enemy) >= 0.0:
			targets.append(enemy)

	return targets

#this is a conditional that has towers ignore towers on conditions
func can_target(enemy: Area2D) -> bool:
	if not is_instance_valid(enemy):
		return false
	if enemy.get("flying") == true and not can_see_fliers:
		return false
	if enemy.get("stealthed") == true and not can_see_stealthed:
		return false
	return true


func _shoot() -> void:
	pass

#trys to shoot but if it cant it doesnt
func try_shoot() -> void:
	if not can_fire:
		return

	if get_priority_targets(1).is_empty():
		return

	can_fire = false
	_shoot()
	firerate.start()


func _on_enemy_detection_area_entered(area: Area2D) -> void:
	if not can_target(area):
		return

	if area not in enemies:
		enemies.append(area)

	try_shoot()
	try_activate_upgrade()


func _on_enemy_detection_area_exited(area: Area2D) -> void:
	if area in enemies:
		enemies.erase(area)


func _on_firerate_timeout() -> void:
	can_fire = true

	if not enemies.is_empty():
		try_shoot()

func gain_exp(amount: int = 1) -> void:
	if progress.gain_exp(amount):
		update_tower_stats()

		print(
			tower_data.tower_name,
			" leveled up to level ",
			progress.tower_level
		)


#all towers do a check to see if they're being clicked
#not the most efficient but hey it works
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:

			var query := PhysicsPointQueryParameters2D.new()
			query.position = get_global_mouse_position()
			query.collide_with_areas = true
			query.collide_with_bodies = false

			var results = get_world_2d().direct_space_state.intersect_point(query)

			for result in results:
				if result.collider == click_area:
					select()
					get_viewport().set_input_as_handled()
					return

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			deselect_all_towers()

		
func _on_click_area_input_event(
	_viewport: Node,
	_event: InputEvent,
	_shape_idx: int
) -> void:
	pass

func select() -> void:
	for tower in get_tree().get_nodes_in_group("towers"):
		if tower != self:
			tower.selected = false
			tower.hide_area()

	selected = true
	show_area()

	if is_instance_valid(stats_panel):
		stats_panel.display_tower(self)


func deselect() -> void:
	selected = false
	hide_area()

	if is_instance_valid(stats_panel):
		stats_panel.hide()
		
func deselect_all_towers() -> void:
	for tower in get_tree().get_nodes_in_group("towers"):
		tower.deselect()
		
func update_range_indicator() -> void:
	var points := PackedVector2Array()
	var segments := 100

	for i in range(segments):
		var angle := TAU * float(i) / segments

		var point := Vector2(
			cos(angle),
			sin(angle)
		) * attack_range

		points.append(point)

	range_indicator.polygon = points
	range_indicator.color = range_color

func show_area() -> void:
	update_range_indicator()
	range_indicator.visible = true

func hide_area() -> void:
	range_indicator.visible = false
	
func setup_upgrade_timer(interval: float) -> void:
	if upgrade_timer == null:
		upgrade_timer = Timer.new()
		add_child(upgrade_timer)
		upgrade_timer.timeout.connect(_on_upgrade_timer_timeout)

	upgrade_timer.wait_time = interval
	upgrade_timer.one_shot = true 
	upgrade_ready = false
	upgrade_timer.start()
	
	var spawner := get_tree().get_first_node_in_group("wave_spawner")
	wave_active = spawner.is_wave_active()

	if wave_active:
		upgrade_timer.start()
	else:
		upgrade_timer.stop()
	
func _on_upgrade_timer_timeout() -> void:
	upgrade_ready = true
	try_activate_upgrade()

func try_activate_upgrade() -> void:
	if not wave_active or not upgrade_ready:
		return

	if get_priority_targets(1).is_empty():
		return

	upgrade_ready = false
	_upgrade_effect()
	upgrade_timer.start()

func _upgrade_effect() -> void:
	pass

func on_wave_started() -> void:
	wave_active = true
	upgrade_ready = false

	if upgrade_timer != null:
		upgrade_timer.start()

func on_wave_ended() -> void:
	wave_active = false
	reset_upgrade_timer()

func reset_upgrade_timer() -> void:
	upgrade_ready = false

	if upgrade_timer != null:
		upgrade_timer.stop()
