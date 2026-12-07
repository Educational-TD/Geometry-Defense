extends CenterContainer

@export var MenuDarken: Control
@export var QuestionText: RichTextLabel
@export var Answer: LineEdit
@export var SubmitButton: Button
@export var Cooldown: Timer

signal submit_answer(answer: String)

## Reason for unused argument is to support all of Submit button, Enter key, and `ui_cancel`.
func _on_answer_submitted(_text: String = "") -> void:
	if Cooldown.time_left == 0:
		submit_answer.emit(Answer.text)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and visible:
		accept_event()
		if Cooldown.time_left == 0:
			submit_answer.emit("")


func ask_question() -> bool:
	# Open menu
	MenuDarken.show()
	show()
	Answer.grab_focus.call_deferred()
	
	# Display the question.
	var question = QuestionBank.generate_question(Settings.difficulty)
	QuestionText.text = question.prompt
	
	# Handle player's answer.
	var is_correct = QuestionBank.is_correct_answer(await submit_answer, question)
	if not is_correct:
		Cooldown.start()
		
		QuestionText.add_theme_color_override("default_color", Color.DARK_RED)
		QuestionText.text = "Incorrect!\n\nSolution:\n" + question.explanation + " = " + question.answer
		Answer.editable = false
		SubmitButton.text = "Continue"
		SubmitButton.grab_focus.call_deferred()
		
		await submit_answer
		QuestionText.add_theme_color_override("default_color", Color.BLACK)
		Answer.editable = true
		SubmitButton.text = "Submit"
	
	# Close menu.
	MenuDarken.hide()
	hide()
	Answer.text = ""
	return is_correct
