extends PanelContainer

var item: ItemData
var adjusted_price: int


func setup(item_data: ItemData):
	item = item_data

	var multiplier = RunManager.shop_price_multiplier()
	adjusted_price = roundi(item.price * multiplier)

	$Button/VBoxContainer/ItemName.text = item.item_name
	$Button/VBoxContainer/Description.text = item.description
	$Button/VBoxContainer/Price.text = str(adjusted_price) + " Gold"

func _on_button_pressed():
	if GoldManager.spend(adjusted_price):
		GoldManager.inventory.append(item)

		$Button.disabled = true
		$Button/VBoxContainer/ItemName.text = "SOLD"
		$Button/VBoxContainer/Description.text = ""
		$Button/VBoxContainer/Price.text = ""
