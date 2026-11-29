class_name EventData
extends Resource

@export_category("Event Information")
@export var event_name: String = ""
@export_multiline var description: String = ""

@export_category("Choices")
@export var choices: Array[EventChoice] = []
