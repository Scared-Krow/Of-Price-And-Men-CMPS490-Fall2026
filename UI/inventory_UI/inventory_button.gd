extends Button

const INVENTORY_DISPLAY = preload(
	"res://UI/inventory_UI/inventory_display.tscn"
)

var collection_instance: Control


func _pressed() -> void:
	if is_instance_valid(collection_instance):
		return

	collection_instance = INVENTORY_DISPLAY.instantiate()

	get_tree().root.add_child(collection_instance)

	collection_instance.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)
