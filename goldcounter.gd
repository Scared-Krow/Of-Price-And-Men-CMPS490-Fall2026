extends Label


func _ready() -> void:
	# Display starting gold
	update_gold(GoldManager.gold)

	# Update
	GoldManager.gold_changed.connect(update_gold)

func update_gold(amount: int) -> void:
	text = "Gold: " + str(amount)
