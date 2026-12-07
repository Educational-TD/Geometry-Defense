extends Control

	# Uses a default input map to return back to title screen upon release of esc key
func _input(event: InputEvent) -> void:
	if Input.is_action_just_released("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
