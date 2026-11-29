class_name GoldChange
extends EventEffect

@export var amount: int = 0

func execute() -> void:
	if amount > 0:
		GoldManager.add_gold(amount)
	elif amount < 0:
		GoldManager.remove_gold(abs(amount))
