extends LineEdit

func _ready() -> void:
	text_changed.connect(_on_text_changed)

func _on_text_changed(new_text: String) -> void:
	if new_text.is_valid_int():
		RunManager.set_seed(int(new_text))
