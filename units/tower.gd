class_name Tower
extends Node2D

var enemies: Array[Area2D] = []
var can_fire: bool = true

#
@export var tower_data: TowerData

@onready var detection_area: Area2D = $EnemyDetection
@onready var detection_collision: CollisionShape2D = $EnemyDetection/CollisionShape2D
@onready var firerate: Timer = $Firerate
@onready var click_area: Area2D = $ClickArea
@onready var range_indicator: Polygon2D = $RangeIndicator

@export var can_see_fliers: bool = false

@onready var stats_panel = get_tree().get_first_node_in_group("tower_stats")
@export_group("Tower Stats")
@export var attack_range: float 
@export var damage: float
@export var fire_rate: float

@export_group("Range Display")
@export var range_color: Color = Color(0.2, 0.7, 1.0, 0.2)

var selected: bool = false

func initialize(data: TowerData) -> void:
	tower_data = data
	update_tower_stats()
	
func _enter_tree() -> void:
	add_to_group("towers")
	
#this is a failsafe. tried to do it through signals & couldn't figure out why it was erroring out
func _ready() -> void:
	if tower_data != null:
		apply_tower_data()
	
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

func update_tower_stats() -> void:
	if tower_data == null:
		push_error("Tower has no TowerData assigned!")
		return

	# Load stats from TowerData
	attack_range = tower_data.attack_range
	damage = tower_data.damage
	fire_rate = tower_data.fire_rate

	# Update detection radius
	if detection_collision.shape is CircleShape2D:
		detection_collision.shape.radius = attack_range

	# Update firing interval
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

	# Remove invalid enemies and sort remaining enemies
	for i in range(enemies.size() - 1, -1, -1):
		var enemy = enemies[i]

		if not is_instance_valid(enemy):
			enemies.remove_at(i)

		elif enemy.get("flying") == true and not can_see_fliers:
			continue

	# Sort by path progress, furthest first
	var sorted_enemies = enemies.duplicate()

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


func _shoot() -> void:
	pass


func try_shoot() -> void:
	if not can_fire:
		return

	if get_priority_targets(1).is_empty():
		return

	can_fire = false
	_shoot()
	firerate.start()


func _on_enemy_detection_area_entered(area: Area2D) -> void:
	if area not in enemies:
		enemies.append(area)

	try_shoot()


func _on_enemy_detection_area_exited(area: Area2D) -> void:
	if area in enemies:
		enemies.erase(area)


func _on_firerate_timeout() -> void:
	can_fire = true

	if not enemies.is_empty():
		try_shoot()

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
	print(name, " showing range")


func hide_area() -> void:
	range_indicator.visible = false
	print(name, " hiding range: ", range_indicator.visible)
