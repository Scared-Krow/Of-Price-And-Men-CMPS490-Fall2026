class_name TowerEntry
extends Button

signal tower_selected(progress: TowerProgress)

var tower_progress: TowerProgress


@onready var tower_icon: TextureRect = $Icon


func setup(progress: TowerProgress) -> void:
	tower_progress = progress

	var data := progress.tower_data

	tower_icon.texture = data.icon


func _pressed() -> void:
	tower_selected.emit(tower_progress)
