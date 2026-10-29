extends Control

const SHOP_ITEM_SCENE = preload("res://scenes/shop/shop_item.tscn")

#all common items
var common_items: Array[ItemData] = [
	preload("res://scenes/shop/items/test_item.tres"),
	# more common items...
]

#all uncommon items
var uncommon_items: Array[ItemData] = [
	preload("res://scenes/shop/items/test_item.tres"),
	# more uncommon items...
]

#all rare items
var rare_items: Array[ItemData] = [
	preload("res://scenes/shop/items/test_item.tres"),
	# more rare items...
]

func _ready():
	generate_shop()


func generate_shop():
	for i in range(5):
		var item = get_random_item()
		
		var shop_item = SHOP_ITEM_SCENE.instantiate()

		$ItemContainer.add_child(shop_item)
		shop_item.setup(item)


func get_random_item() -> ItemData:
	var roll := RunManager.shop_random_float()

	if roll < 0.60:
		return get_random_from_pool(common_items)
	elif roll < 0.90:
		return get_random_from_pool(uncommon_items)
	else:
		return get_random_from_pool(rare_items)


func get_random_from_pool(pool: Array[ItemData]) -> ItemData:
	if pool.is_empty():
		return null

	var index := RunManager.shop_random_range(
		0,
		pool.size() - 1
	)

	return pool[index]


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/town/town_select.tscn")
