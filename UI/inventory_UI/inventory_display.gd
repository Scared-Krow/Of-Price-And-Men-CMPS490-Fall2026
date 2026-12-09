extends Control

const TOWER_ENTRY = preload(
	"res://UI/inventory_UI/tower_entry.tscn"
)

const UPGRADE_ENTRY = preload(
	"res://UI/inventory_UI/tower_upgrade_entry.tscn"
)

@onready var tower_entries: GridContainer = \
	$MainPanel/Content/TowerEntries

@onready var close_button: Button = \
	$MainPanel/Header/CloseButton

@onready var tower_image: TextureRect = \
	$MainPanel/Content/TowerDetails/Details/TowerImage

@onready var tower_name: Label = \
	$MainPanel/Content/TowerDetails/Details/TowerName

@onready var tower_level: Label = \
	$MainPanel/Content/TowerDetails/Details/TowerLevel

@onready var tower_description: Label = \
	$MainPanel/Content/TowerDetails/Details/TowerDescription

@onready var damage_label: Label = \
	$MainPanel/Content/TowerDetails/Details/StatsContainer/Damage

@onready var range_label: Label = \
	$MainPanel/Content/TowerDetails/Details/StatsContainer/Range

@onready var firerate_label: Label = \
	$MainPanel/Content/TowerDetails/Details/StatsContainer/Firerate

@onready var upgrade_container: HBoxContainer = \
	$MainPanel/Content/TowerDetails/Details/UpgradeContainer


func _ready() -> void:
	close_button.pressed.connect(_on_close_pressed)
	populate_tower_list()

func populate_tower_list() -> void:
	for child in tower_entries.get_children():
		child.queue_free()

	var inventory := RunManager.inventory

	if inventory == null:
		return

	for progress in inventory.towers:
		var entry = TOWER_ENTRY.instantiate()

		tower_entries.add_child(entry)
		entry.setup(progress)

		entry.tower_selected.connect(
			_on_tower_selected
		)


func _on_tower_selected(progress: TowerProgress) -> void:
	display_tower(progress)


func display_tower(progress: TowerProgress) -> void:
	if progress == null:
		return

	var data := progress.tower_data

	tower_image.texture = data.full_detail
	tower_name.text = data.tower_name
	tower_level.text = "Level %d" % [
		progress.tower_level + 1,
	]

	tower_description.text = data.description
	
	var dmg_label_text = String.num(progress.get_damage(),2)
	damage_label.text = "Damage: "+dmg_label_text
	var fr_label_text = String.num(progress.get_fire_rate(),3)
	firerate_label.text = "Firerate: "+fr_label_text
	var range_label_text = String.num(progress.get_attack_range(),2)
	range_label.text = "Range: "+range_label_text

	display_upgrades(progress)


func display_upgrades(progress: TowerProgress) -> void:
	for child in upgrade_container.get_children():
		child.queue_free()

	var upgrades := progress.tower_data.upgrades

	for upgrade in upgrades:
		if upgrade == null:
			continue

		var entry = UPGRADE_ENTRY.instantiate()

		upgrade_container.add_child(entry)

		entry.setup(
			upgrade,
			progress.selected_upgrade == upgrade
		)


func _on_close_pressed() -> void:
	queue_free()
