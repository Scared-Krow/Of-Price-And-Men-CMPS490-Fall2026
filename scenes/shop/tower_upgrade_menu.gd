
extends Control

@onready var tower_list: VBoxContainer = $MainContainer/Layout/Content/TowerPanel/TowerList
@onready var upgrade_list: VBoxContainer = $MainContainer/Layout/Content/UpgradePanel/VBoxContainer/UpgradeList
@onready var upgrade_title: Label = $MainContainer/Layout/Content/UpgradePanel/VBoxContainer/UpgradeTitle
@onready var description: Label = $MainContainer/Layout/Content/UpgradePanel/VBoxContainer/Description
@onready var buy_button: Button = $MainContainer/Layout/Content/UpgradePanel/VBoxContainer/BuyButton
@onready var close_button: Button = $CloseButton

var selected_tower: TowerProgress
var selected_upgrade: TowerUpgrade


func _ready() -> void:
	close_button.pressed.connect(queue_free)
	buy_button.pressed.connect(_on_buy_pressed)

	buy_button.disabled = true

	populate_towers()


func populate_towers() -> void:
	for child in tower_list.get_children():
		child.queue_free()

	for progress in RunManager.inventory.towers:
		var button := Button.new()

		button.text = progress.tower_data.tower_name

		if progress.selected_upgrade != null:
			button.text += " (Upgraded)"

		tower_list.add_child(button)

		button.pressed.connect(_select_tower.bind(progress))


func _select_tower(progress: TowerProgress) -> void:
	selected_tower = progress
	selected_upgrade = null

	populate_upgrades()


func populate_upgrades() -> void:
	for child in upgrade_list.get_children():
		child.queue_free()

	buy_button.disabled = true
	description.text = ""

	if selected_tower == null:
		upgrade_title.text = "Select a tower"
		return

	if selected_tower.selected_upgrade != null:
		upgrade_title.text = "Already upgraded!"
		description.text = "Selected upgrade: " + selected_tower.selected_upgrade.upgrade_name
		return

	upgrade_title.text = selected_tower.tower_data.tower_name + " Upgrades"

	for upgrade in selected_tower.tower_data.upgrades:
		var button := Button.new()

		button.text = "%s - %d Gold" % [
			upgrade.upgrade_name,
			upgrade.upgrade_cost
		]

		upgrade_list.add_child(button)

		button.pressed.connect(_select_upgrade.bind(upgrade))


func _select_upgrade(upgrade: TowerUpgrade) -> void:
	selected_upgrade = upgrade

	description.text = upgrade.upgrade_name + "\n\n" + upgrade.description

	buy_button.text = "Purchase - %d Gold" % upgrade.upgrade_cost
	buy_button.disabled = false


func _on_buy_pressed() -> void:
	if selected_tower == null or selected_upgrade == null:
		return

	if not selected_tower.purchase_upgrade(selected_upgrade):
		return

	selected_upgrade = null

	populate_towers()
	populate_upgrades()
