
extends PanelContainer

@onready var upgrade_name: Label = $MarginContainer/VBoxContainer/UpgradeName
@onready var upgrade_description: Label = $MarginContainer/VBoxContainer/UpgradeDescription


func setup(upgrade: TowerUpgrade, is_selected: bool) -> void:
	upgrade_name.text = upgrade.upgrade_name
	upgrade_description.text = upgrade.description

	if is_selected:
		add_theme_stylebox_override(
			"panel",
			_create_highlight_style()
		)


func _create_highlight_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()

	style.bg_color = Color(0.2, 0.35, 0.2, 1.0)
	style.border_color = Color(0.3, 0.9, 0.4, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 8
	style.content_margin_bottom = 8

	return style
