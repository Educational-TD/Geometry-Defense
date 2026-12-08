extends Button

@export var exit_on_cancel: bool = false

func _pressed() -> void:
	get_tree().paused = false
	Music.player.stop()
	Music.player.volume_db = 0
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

## Allows cancellation to exit the run when enabled.
func _input(event: InputEvent) -> void:
	if exit_on_cancel and is_visible_in_tree():
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_pressed()
