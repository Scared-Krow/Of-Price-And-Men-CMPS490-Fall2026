class_name TowerProgress
extends RefCounted

var tower_data: TowerData

var tower_level: int = 0
var current_exp: int = 0

var selected_upgrade: TowerUpgrade


func _init(data: TowerData) -> void:
	tower_data = data


func get_exp_required() -> int:
	return 2 + (2 * tower_level)


func gain_exp(amount: int = 1) -> bool:
	if tower_level >= tower_data.max_level:
		return false

	current_exp += amount

	var leveled_up := false

	while (
		tower_level < tower_data.max_level
		and current_exp >= get_exp_required()
	):
		current_exp -= get_exp_required()
		tower_level += 1
		leveled_up = true

		print(
			tower_data.tower_name,
			" leveled up to level ",
			tower_level
		)

	return leveled_up


func can_purchase_upgrade(upgrade: TowerUpgrade) -> bool:
	if selected_upgrade != null:
		return false

	if not tower_data.upgrades.has(upgrade):
		return false

	return true


func purchase_upgrade(upgrade: TowerUpgrade) -> bool:
	if not can_purchase_upgrade(upgrade):
		return false

	if not GoldManager.spend(upgrade.upgrade_cost):
		return false

	selected_upgrade = upgrade
	return true
	

func get_damage() -> float:
	return (
		tower_data.damage
		+ tower_data.level_damage_increase * tower_level
	)

func get_attack_range() -> float:
	return (
		tower_data.attack_range
		+ tower_data.level_range_increase * tower_level
	)

func get_fire_rate() -> float:
	return (
		tower_data.fire_rate
		- tower_data.level_fire_rate_decrease * tower_level
	)
