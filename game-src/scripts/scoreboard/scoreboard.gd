extends Control

@onready var displayed_scores = $MarginContainer/VBoxContainer/Scores

const ScoreCard = preload("res://scripts/scoreboard/score_card.gd")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	display_scores()

# Goes back to main menu if escape it pressed
func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


## Handles taking the saved score data and filling in the placeholder scorecards
func display_scores() -> void:
	var score_cards = displayed_scores.get_children()
	for i in range(SavedScores._MAX_SAVES):
		var card: ScoreCard = score_cards[i]
		var score: SavedScores.Score = SavedScores.scores[i]
		# Skip if score is blank
		if score.score_is_blank():
			card.visible = false
			continue

		card.fill_card(i+1,score)


## Handler the back button interaction, sends the scene back to main menu
func _on_back_gui_input(event: InputEvent) -> void:
	if (
		Input.is_action_just_pressed("ui_accept")
		or event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.is_pressed()
	):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


## Handler for the reset button, clears all saved scores
func _on_reset_gui_input(event: InputEvent) -> void:
	if (
		Input.is_action_just_pressed("ui_accept")
		or event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT
		and event.is_pressed()
	):
		SavedScores.clear_scores()
		display_scores()
