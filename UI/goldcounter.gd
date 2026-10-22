extends Label

func _ready() -> void:
	GoldManager.gold_changed.connect(_on_gold_changed)
	_on_gold_changed(GoldManager.gold)


func _on_gold_changed(new_amount: int) -> void:
	text = str(new_amount)
