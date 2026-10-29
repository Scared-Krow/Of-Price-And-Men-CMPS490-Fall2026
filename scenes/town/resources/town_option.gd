class_name TownOption
extends Resource

@export var option_name: String = "Encounter"
@export_multiline var description: String = ""

# Higher weight means this option is more likely to appear.
@export_range(0.0, 100.0, 0.5) var weight: float = 10.0

# One or more possible destination scenes for this option.
@export var scene_pool: Array[PackedScene] = []
