extends Control

const SHOP_ITEM_SCENE = preload("res://scenes/shop/shop_item.tscn")
const SHOP_TOWER_SCENE = preload("res://scenes/shop/shop_tower.tscn")
const UPGRADE_MENU = preload("res://scenes/shop/tower_upgrade_menu.tscn")

@onready var upgrade_button: Button = $UpgradeButton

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

#all towers (maybe a better way to do this? idk
var towers: Array[TowerData] = [
	preload("res://units/templar/templar.tres"),
	preload("res://units/outrider/outrider.tres"),
	preload("res://units/incubus/incubus.tres"),
	preload("res://units/highwayman/highwayman.tres"),
	preload("res://units/gorgon/gorgon.tres"),
	preload("res://units/dullahan/dullahan.tres"),
	preload("res://units/dhampir/dhampir.tres"),
	preload("res://units/deacon/deacon.tres"),
	preload("res://units/brigand/brigand.tres"),
	preload("res://units/bishop/bishop.tres"),
	preload("res://units/lycanthrope/lycanthrope.tres"),
	preload("res://units/executioner/executioner.tres"),
	# more towers...
]

func _ready():
	generate_shop()

func generate_shop():
	for i in range(3):
		var item = get_random_item()

		var shop_item = SHOP_ITEM_SCENE.instantiate()
		$ItemContainer.add_child(shop_item)
		shop_item.setup(item)

	var available_towers: Array[TowerData] = get_available_towers()

	available_towers.shuffle()

	var tower_count: int = mini(2, available_towers.size())

	for i in range(tower_count):
		var tower_data: TowerData = available_towers[i]

		var tower_progress := TowerProgress.new(tower_data)
		var shop_tower = SHOP_TOWER_SCENE.instantiate()

		$TowerContainer.add_child(shop_tower)
		shop_tower.setup(tower_progress)


func get_random_item() -> ItemData:
	var roll := RunManager.shop_random_float()

	if roll < 0.60:
		return get_random_from_pool(DatabaseManager.DATABASE.common_items)
	elif roll < 0.90:
		return get_random_from_pool(DatabaseManager.DATABASE.uncommon_items)
	else:
		return get_random_from_pool(DatabaseManager.DATABASE.rare_items)

func get_random_tower(pool: Array[TowerData]) -> TowerData:
	if pool.is_empty():
		return null

	var index := RunManager.shop_random_range(
		0,
		pool.size() - 1
	)

	return pool[index]

func get_random_from_pool(pool: Array[ItemData]) -> ItemData:
	if pool.is_empty():
		return null

	var index := RunManager.shop_random_range(
		0,
		pool.size() - 1
	)

	return pool[index]

#checks 
func get_available_towers() -> Array[TowerData]:
	var available: Array[TowerData] = []

	for tower in DatabaseManager.DATABASE.towers:
		if tower != null and not RunManager.inventory.has_tower_data(tower):
			available.append(tower)

	return available

func _on_town_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/town/town_select.tscn")
	
func _on_upgrade_button_pressed() -> void:
	var menu = UPGRADE_MENU.instantiate()
	add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
