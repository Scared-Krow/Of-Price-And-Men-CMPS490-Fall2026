extends PanelContainer

var tower_progress: TowerProgress
var adjusted_price: int


func setup(progress: TowerProgress) -> void:
	tower_progress = progress

	var tower_data := progress.tower_data

	var multiplier = RunManager.shop_price_multiplier()
	adjusted_price = roundi(tower_data.shop_price * multiplier)

	$Button/VBoxContainer/TowerName.text = tower_data.tower_name
	$Button/VBoxContainer/Price.text = str(adjusted_price) + " Gold"
	$Button/VBoxContainer/Icon.texture = tower_data.full_detail
	$Button/VBoxContainer/Description.text = tower_data.description


func _on_button_pressed() -> void:
	if not RunManager.inventory.has_space():
		return

	if GoldManager.spend(adjusted_price):
		RunManager.inventory.add_tower(tower_progress)

		$Button.disabled = true
		$Button/VBoxContainer/TowerName.text = "SOLD"
		$Button/VBoxContainer/Price.text = ""
		$Button/VBoxContainer/Icon.texture = null
		$Button/VBoxContainer/Description.text = ""
