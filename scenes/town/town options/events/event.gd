extends Control

const BUTTON_SCENE = preload(
	"res://scenes/town/town options/events/choice_button.tscn"
)

@export var event_pool: Array[EventData] = []

var event_data: EventData

@onready var title_label: Label = $MainContainer/EventPanel/Title
@onready var description_label: RichTextLabel = $MainContainer/EventPanel/Description
@onready var option_container: VBoxContainer = $MainContainer/EventPanel/OptionContainer
@onready var continue_button: Button = $MainContainer/EventPanel/Continue


func _ready() -> void:
	continue_button.hide()
	continue_button.pressed.connect(_on_continue_pressed)

	select_random_event()

	if event_data == null:
		return

	load_event()


func select_random_event() -> void:
	var valid_events: Array[EventData] = []

	for event in event_pool:
		if event == null:
			continue

		if RunManager.seen_events.has(event):
			continue

		valid_events.append(event)

	if valid_events.is_empty():
		return

	var index := RunManager.event_random_range(
		0,
		valid_events.size() - 1
	)

	event_data = valid_events[index]

	RunManager.seen_events.append(event_data)

func load_event() -> void:
	title_label.text = event_data.event_name
	description_label.text = event_data.description

	for child in option_container.get_children():
		child.queue_free()

	for choice in event_data.choices:
		var button = BUTTON_SCENE.instantiate()
		option_container.add_child(button)

		button.get_node("RichTextLabel").text = choice.choice_name
		
		button.pressed.connect(
			_on_choice_selected.bind(choice)
		)


func _on_choice_selected(choice: EventChoice) -> void:
	for effect in choice.effects:
		if effect != null:
			effect.execute()

	description_label.text = choice.result_description

	for child in option_container.get_children():
		child.queue_free()

	continue_button.show()


func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/town/town_select.tscn"
	)
