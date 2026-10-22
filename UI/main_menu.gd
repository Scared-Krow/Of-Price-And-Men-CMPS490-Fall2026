extends Control

func _ready():
	$CenterContainer/MenuButtons/NewRun.grab_focus()


func _on_new_run_pressed():
	RunManager.start_new_run()
	get_tree().change_scene_to_file("res://scenes/band_selection/selection_menu.tscn")

func _on_settings_pressed():
	print("Opening settings...")
	
func _on_quit_pressed():
	get_tree().quit()
