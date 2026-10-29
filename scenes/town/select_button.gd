extends Button


func setup(option: TownOption) -> void:
	text = option.option_name

	if not option.description.is_empty():
		tooltip_text = option.description
