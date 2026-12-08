extends Control

## Sets the initial keyboard focus when the menu opens.
func _ready() -> void:
	$CenterContainer/VBoxContainer/Grade6.grab_focus()

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		
func _start_game(difficulty: Settings.Difficulty) -> void:
	Settings.difficulty = difficulty
	Settings.save_user_config()
	Music.player.play()
	get_tree().change_scene_to_file("res://scenes/run/run.tscn")

func _on_grade_6_pressed() -> void:
	_start_game(Settings.Difficulty.GRADE_6)

func _on_grade_7_pressed() -> void:
	_start_game(Settings.Difficulty.GRADE_7)

func _on_grade_8_pressed() -> void:
	_start_game(Settings.Difficulty.GRADE_8)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
