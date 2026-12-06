extends GutTest
## Script for testing question methods

# Need the run scene for MenuDarken in ask_question()
const Run := preload("res://scenes/run/run.tscn")
var _run

const Question := preload("res://scripts/run/question.gd")
var test_question: Question

## Instatiate a run scene/question before each test
func before_each() -> void:
	_run = add_child_autofree(Run.instantiate())
	test_question = _run.find_child("QuestionMenu")


## Checks the return value of ask_question()
func test_ask_question() -> void:
	var answer := "test_answer"
	test_question.submit_answer.emit.call_deferred(answer)
	var resp = await test_question.ask_question()
	# TODO: change this once ask_question validates answers
	assert_eq(resp, true)
