class_name TowerSlot
extends Panel

var tower_progress: TowerProgress

@onready var icon: TextureRect = $Icon
@onready var label: Label = $Label
@onready var cost: Label = $Cost

var placement_manager: Control

var drag_preview: Control
var preview_range: Polygon2D
var preview_icon: TextureRect

const VALID_RANGE_COLOR := Color(0.2, 0.7, 1.0, 0.2)
const INVALID_RANGE_COLOR := Color(1.0, 0.0, 0.0, 0.3)

func setup(progress: TowerProgress) -> void:
	tower_progress = progress

	if is_node_ready():
		update_display()


func _ready() -> void:
	update_display()

func update_display() -> void:
	if tower_progress == null:
		return

	icon.texture = tower_progress.tower_data.icon
	label.text = tower_progress.tower_data.tower_name
	cost.text = str(tower_progress.tower_data.cost)

func get_placement_manager() -> Control:
	return get_tree().get_first_node_in_group("tower_placement") as Control

func _get_drag_data(_at_position: Vector2) -> Variant:

	if tower_progress == null:
		return null

	var tower_data := tower_progress.tower_data

	drag_preview = Control.new()
	drag_preview.custom_minimum_size = Vector2(400, 400)
	drag_preview.size = Vector2(400, 400)

	preview_range = Polygon2D.new()
	var points := PackedVector2Array()

	var current_range := get_current_range()

	for i in range(100):
		var angle := TAU * float(i) / 100.0
		points.append(Vector2(cos(angle), sin(angle)) * current_range)

	preview_range.polygon = points
	preview_range.color = VALID_RANGE_COLOR

	drag_preview.add_child(preview_range)

	preview_icon = TextureRect.new()
	preview_icon.texture = tower_data.icon
	preview_icon.position = Vector2(-35, -35)
	preview_icon.size = Vector2(64, 64)
	preview_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	drag_preview.add_child(preview_icon)

	set_drag_preview(drag_preview)

	return tower_progress

func _process(_delta: float) -> void:

	if drag_preview == null:
		return

	if placement_manager == null:
		placement_manager = get_placement_manager()

	if placement_manager == null:
		return

	var mouse_position := placement_manager.get_global_mouse_position()
	var valid: bool = placement_manager.can_place_tower(mouse_position)

	if valid:
		preview_range.color = VALID_RANGE_COLOR
		preview_icon.modulate = Color.WHITE
	else:
		preview_range.color = INVALID_RANGE_COLOR
		preview_icon.modulate = Color.RED

func get_current_range() -> float:
	var tower_data := tower_progress.tower_data

	var upgrade_range_bonus := 0.0
	var upgrade_range_multiplier := 1.0

	var upgrade = tower_progress.selected_upgrade

	if upgrade != null:
		for property in upgrade.get_property_list():
			if property.name == "range_bonus":
				upgrade_range_bonus = upgrade.get("range_bonus")

			if property.name == "range_multiplier":
				upgrade_range_multiplier = upgrade.get("range_multiplier")

	return (
		tower_data.attack_range +
		tower_data.level_range_increase * tower_progress.tower_level +
		upgrade_range_bonus
	) * upgrade_range_multiplier
