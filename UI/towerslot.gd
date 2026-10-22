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

	var preview := TextureRect.new()
	preview.texture = tower_data.icon
	preview.custom_minimum_size = Vector2(64, 64)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	set_drag_preview(preview)

	return tower_data
