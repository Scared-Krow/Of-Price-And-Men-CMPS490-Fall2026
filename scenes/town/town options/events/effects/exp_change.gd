class_name ExpChange
extends EventEffect

@export var amount: int = 0

func execute() -> void:
	RunManager.inventory.award_exp(amount)
