extends Label

func _ready() -> void:
	RunManager.day_changed.connect(_on_next_day)
	_on_next_day(RunManager.current_day)


func _on_next_day(current_day: int) -> void:
	text = "Day "+str(current_day)
