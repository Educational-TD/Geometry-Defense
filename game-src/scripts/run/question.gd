
extends CenterContainer

@export var MenuDarken: Control
@export var Answer: LineEdit

const Bank = preload("res://scripts/run/question_bank.gd")

@onready var QuestionText: RichTextLabel = $QuestionData/Question
@onready var SubmitButton: Button = $QuestionData/AnswerSpace/Submit

signal submit_answer(answer: String)

var question_active: bool = false


func _ready() -> void:
	QuestionText.bbcode_enabled = false
	QuestionText.add_theme_color_override("default_color", Color.BLACK)
	QuestionText.add_theme_font_size_override("normal_font_size", 20)


## Supports both the Submit button and Enter key.
func _on_answer_submitted(_text: String = "") -> void:
	if question_active:
		submit_answer.emit(Answer.text)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and visible and question_active:
		accept_event()
		submit_answer.emit("")


func ask_question() -> bool:
	if question_active:
		return false

	# Convert difficulty enum (0, 1, 2) into grade (6, 7, 8).
	var grade: int = int(Settings.difficulty) + 6

	# Generate a randomized question.
	var question: Dictionary = Bank.generate_question(grade)

	if question.is_empty():
		return false

	question_active = true

	# Display the question.
	QuestionText.text = str(question["question"])
	Answer.text = ""
	Answer.editable = true
	SubmitButton.text = "Submit"

	MenuDarken.show()
	show()
	Answer.grab_focus.call_deferred()

	# Wait for the player's answer.
	var response: String = await submit_answer

	# Validate the answer.
	var correct: bool = Bank.is_correct(response, question)

	
	if correct:
		QuestionText.text = "Correct!\n\nWell done!\n\n" + str(question["solution"])
		QuestionText.add_theme_color_override("default_color", Color.DARK_GREEN)
	else:
		QuestionText.text = "Incorrect!\n\nSolution:\n" + str(question["solution"])
		QuestionText.add_theme_color_override("default_color", Color.DARK_RED)

	Answer.editable = false
	SubmitButton.text = "Continue"
	SubmitButton.grab_focus.call_deferred()

	await submit_answer

	QuestionText.add_theme_color_override("default_color", Color.BLACK)

	# Reset and close the question menu.
	MenuDarken.hide()
	hide()

	Answer.text = ""
	Answer.editable = true
	SubmitButton.text = "Submit"
	question_active = false

	return correct
