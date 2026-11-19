extends PanelContainer

var tower: TowerData
var adjusted_price: int


func setup(tower_data: TowerData):
	tower = tower_data

	var multiplier = RunManager.shop_price_multiplier()
	adjusted_price = roundi(tower.shop_price * multiplier)

	$Button/VBoxContainer/TowerName.text = tower.tower_name
	$Button/VBoxContainer/Price.text = str(adjusted_price) + " Gold"
	$Button/VBoxContainer/Icon.texture = tower_data.full_detail


func _on_button_pressed():
	if GoldManager.spend(adjusted_price) and RunManager.inventory.has_space():
		RunManager.inventory.add_tower(tower)

		$Button.disabled = true
		$Button/VBoxContainer/TowerName.text = "SOLD"
		$Button/VBoxContainer/Price.text = ""
		$Button/VBoxContainer/Icon.texture = null
	else:
		return
