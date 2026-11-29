extends Control

const BUTTON_SCENE = preload(
	"res://scenes/town/select_button.tscn"
)

enum ExpeditionType {
	SHORT,
	MEDIUM,
	LONG
}

@onready var expedition_container: HBoxContainer = $MainContainer/ExpeditionContainer
@onready var continue_button: Button = $ContinueButton


func _ready() -> void:
	continue_button.hide()
	continue_button.pressed.connect(_on_continue_pressed)

	generate_expeditions()


func generate_expeditions() -> void:

	var available: Array[TowerProgress] = []

	for tower in RunManager.inventory.towers:
		available.append(tower)

	available.shuffle()

	var count := mini(3, available.size())

	var types := [
		ExpeditionType.SHORT,
		ExpeditionType.MEDIUM,
		ExpeditionType.LONG
	]

	for i in range(count):
		create_expedition_button(
			available[i],
			types[i]
		)

	if count == 0:
		continue_button.show()


func create_expedition_button(
	tower: TowerProgress,
	type: ExpeditionType
) -> void:

	var button = BUTTON_SCENE.instantiate()
	
	button.custom_minimum_size = Vector2(350, 100)
	button.size = Vector2(350, 100)

	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	expedition_container.add_child(button)

	var days: int
	var gold: int
	var exp: int = 0
	var upgrade: bool = false
	
	button.custom_minimum_size = Vector2(200, 300)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	match type:
		ExpeditionType.SHORT:
			days = RunManager.encounter_random_range(3, 6)
			gold = RunManager.encounter_random_range(100, 150)

		ExpeditionType.MEDIUM:
			days = RunManager.encounter_random_range(7, 10)
			gold = RunManager.encounter_random_range(200, 300)
			exp = RunManager.encounter_random_range(1,2)

		ExpeditionType.LONG:
			days = RunManager.encounter_random_range(11, 14)
			gold = RunManager.encounter_random_range(400, 550)
			exp = RunManager.encounter_random_range(3,5)
			upgrade = true

	var button_text := ""

	match type:
		ExpeditionType.SHORT:
			button_text = "Short Expedition"

		ExpeditionType.MEDIUM:
			button_text = "Medium Expedition"

		ExpeditionType.LONG:
			button_text = "Long Expedition"

	button.text = (
		button_text
		+ "\n"
		+ tower.tower_data.tower_name
		+ " - "
		+ str(days)
		+ " Days"
		+ "\n"
		+ str(gold)
		+ " Gold"
	)

	if exp > 0:
		button.text += " | " + str(exp) + " EXP"

	if upgrade:
		button.text += " | Random Upgrade"

	button.pressed.connect(
		_on_expedition_selected.bind(
			tower,
			type,
			days,
			gold,
			exp,
			upgrade
		)
	)


func _on_expedition_selected(
	tower: TowerProgress,
	type: ExpeditionType,
	days: int,
	gold: int,
	exp: int,
	upgrade: bool
) -> void:

	var success := RunManager.send_on_expedition(
		tower,
		days,
		gold,
		exp,
		upgrade
	)

	if not success:
		return

	for child in expedition_container.get_children():
		child.queue_free()

	continue_button.show()


func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/town/town_select.tscn"
	)
