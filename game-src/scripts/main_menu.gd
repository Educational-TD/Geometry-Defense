extends Control

var SCENES = {
	"title": "res://scenes/main_menu.tscn",
	"game": "res://scenes/run/run.tscn",
	"start_game": "res://scenes/start_game_menu/start_game_menu.tscn",
	"settings": "res://scenes/settings_menu/settings_menu.tscn",
	"scoreboard": "res://scenes/scoreboard/scoreboard.tscn",
	"credits": "res://scenes/credits_screen/credits_screen.tscn",
}

const SETTINGS_MENU = preload("res://scenes/settings_menu/settings_menu.tscn")
var _settings: Control = null


func _ready() -> void:
	$MarginContainer/VBoxContainer/MenuOptions/NewGame.grab_focus()

func _on_new_game_gui_input(event: InputEvent) -> void:
	if (
		Input.is_action_just_pressed("ui_accept")
		or event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.is_pressed()
	):
		transition_scene(SCENES["start_game"])

func _on_settings_gui_input(event: InputEvent) -> void:
	if (
		Input.is_action_just_pressed("ui_accept")
		or event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.is_pressed()
	):
		_settings = SETTINGS_MENU.instantiate()
		add_child(_settings)
		_settings.exit.connect(_on_close_settings)

func _on_close_settings() -> void:
	_settings.queue_free()


func transition_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)


func _on_scoreboard_gui_input(event: InputEvent) -> void:
	if (
		Input.is_action_just_pressed("ui_accept")
		or event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.is_pressed()
	):
		transition_scene(SCENES["scoreboard"])

# Credits inputEvent function to bring user to credit scene when credits is pressed	
func _on_credits_gui_input(event: InputEvent) -> void:
	if (
		Input.is_action_just_pressed("ui_accept")
		or event is InputEventMouseButton 
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.is_pressed()
	):
		transition_scene(SCENES["credits"])
