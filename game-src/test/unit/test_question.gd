extends GutTest
## Script for testing question methods

# Need the run scene for MenuDarken in ask_question()
const Run := preload("res://scenes/run/run.tscn")
var _run

const Question := preload("res://scripts/run/question_menu.gd")
var test_question: Question

## Instatiate a run scene/question before each test
func before_each() -> void:
	_run = add_child_autofree(Run.instantiate())
	test_question = _run.find_child("QuestionMenu")


## Checks the return value of ask_question()
func test_ask_question() -> void:
	pass
	#var answer := "test_answer"
	#test_question.submit_answer.emit.call_deferred(answer)
	#var resp = await test_question.ask_question()
	#await get_tree().create_timer(1.0)
	#test_question._on_answer_submitted("111111") # this will likely be wrong
	#assert_eq(resp, false)
