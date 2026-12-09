class_name ItemInventory
extends RefCounted

var items: Array[ItemData] = []
var max_items = 10

var current_items: int:
	get:
		return items.size()

func add_item(item: ItemData):
	items.append(item)


func add_items(new_items: Array[ItemData]):
	for item in new_items:
		add_item(item)


func sell_item(item: ItemData):
	item.erase(item)
	GoldManager.add_gold(item.price)


func has_item(item: ItemData) -> bool:
	return item in items
	
func is_full() -> bool:
	return current_items >= max_items


func has_space() -> bool:
	return current_items < max_items
