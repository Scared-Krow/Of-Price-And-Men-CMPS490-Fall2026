extends PanelContainer

var item: ItemData


func setup(item_data: ItemData):
	item = item_data

	$Button/VBoxContainer/ItemName.text = item.item_name
	$Button/VBoxContainer/Description.text = item.description
	$Button/VBoxContainer/Price.text = str(item.price) + " Gold"


func _on_button_pressed():
	if GoldManager.buy_item(item):
		$Button.disabled = true
		$Button/VBoxContainer/ItemName.text = "SOLD"
		$Button/VBoxContainer/Description.text = ""
		$Button/VBoxContainer/Price.text = ""
