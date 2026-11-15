class_name TowerSlot
extends Panel

@export var tower_data: TowerData

@onready var icon: TextureRect = $Icon
@onready var label: Label = $Label


func _ready() -> void:
	if tower_data == null:
		return

	icon.texture = tower_data.icon
	label.text = tower_data.tower_name


func _get_drag_data(_at_position: Vector2) -> Variant:
	if tower_data == null:
		return null

	var preview := Control.new()
	preview.custom_minimum_size = Vector2(400, 400)
	preview.size = Vector2(400, 400)

	# Range circle
	var range_circle := Polygon2D.new()
	var points := PackedVector2Array()

	for i in range(100):
		var angle := TAU * float(i) / 100.0

		points.append(Vector2(
			cos(angle),
			sin(angle)
		) * tower_data.attack_range)

	range_circle.polygon = points
	range_circle.color = Color(0.2, 0.7, 1.0, 0.2)
	range_circle.position = Vector2(0, 0)

	preview.add_child(range_circle)

	# Tower icon
	var preview_icon := TextureRect.new()
	preview_icon.texture = tower_data.icon
	preview_icon.position = Vector2(-35, -35)
	preview_icon.size = Vector2(64, 64)
	preview_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	preview.add_child(preview_icon)

	set_drag_preview(preview)

	return tower_data
