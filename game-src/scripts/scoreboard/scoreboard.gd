extends Control

@onready var scores = $MarginContainer/VBoxContainer/Scores
const HIGH_SCORE: PackedScene = preload("res://scenes/scoreboard/score_card.tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_highscores()


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func get_highscores() -> void:
	var same_wave = "12" # Simulate same score sorting
	var same_time = "12:34:56" # Simulate same time sorting
	# Temp values
	for i in range(5):
		var new_score = HIGH_SCORE.instantiate()
		scores.add_child(new_score)
		# TODO: Replace this with real values
		var temp_wave = _temp_wave() if i % 2 == 1 else same_wave
		var temp_time = same_time if i in [0,2] else _temp_time()
		new_score.setup(
			str(i), 
			_temp_score(temp_wave), 
			temp_wave, 
			temp_time, 
			_temp_date(),
		)
	_sort_scores()


## TEMPORARY METHOD FOR UI PROTOTYPE
#func _temp_score(wave: String) -> String:
	#return wave+"0"
#
#func _temp_wave() -> String:
	#return str(randi_range(1, 100))
#
## TEMPORARY METHOD FOR UI PROTOTYPE
#func _temp_date() -> String:
	#var month = randi_range(0, 11)
	#var day = randi_range(1, 30)
	##var year = randi_range(2026, 2030)
	#
	#return "%s %02d, %d" % [_MONTHS[month], day, 2012]
#
#
## TEMPORARY METHOD FOR UI PROTOTYPE
#func _temp_time() -> String:
	#var hour = randi_range(0, 100)
	#var minute = randi_range(0, 59)
	#var second = randi_range(0, 59)
	#
	#return "%02d:%02d:%02d" % [hour, minute, second]


func _on_back_gui_input(event: InputEvent) -> void:
	if (
		Input.is_action_just_pressed("ui_accept")
		or event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.is_pressed()
	):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
