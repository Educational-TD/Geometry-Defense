extends SceneTree
## Standalone test: run with Godot --headless --script.
const Bank = preload("res://scripts/run/question_bank.gd")
const SAMPLES_PER_TEMPLATE: int = 100

var failures: int = 0
var generated: int = 0

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		if failures <= 20:
			printerr("FAIL: ", message)

func _initialize() -> void:
	for grade in [6, 7, 8]:
		var grade_topics: Dictionary = {}
		print("\n========== GRADE ", grade, " ==========")
		for template_index in range(Bank.TEMPLATES_PER_GRADE):
			var prompts: Dictionary = {}
			var topic: String = ""
			for sample_index in range(SAMPLES_PER_TEMPLATE):
				var q: Dictionary = Bank.generate_question(grade, template_index)
				generated += 1
				var context: String = "grade %d, template %d, sample %d" % [grade, template_index, sample_index]
				var valid_shape: bool = q.has_all(["grade", "topic", "question", "answer", "solution"])
				_check(valid_shape, context + ": missing fields")
				if not valid_shape:
					continue
				_check(q["grade"] == grade, context + ": incorrect grade")
				var numeric_answer: bool = typeof(q["answer"]) == TYPE_INT or typeof(q["answer"]) == TYPE_FLOAT
				_check(numeric_answer, context + ": answer is not numeric")
				if not numeric_answer:
					continue
				var answer: float = float(q["answer"])
				_check(is_finite(answer), context + ": non-finite answer")
				var prompt: String = str(q["question"])
				_check(not prompt.is_empty(), context + ": empty question")
				_check(not str(q["solution"]).is_empty(), context + ": empty solution")
				prompts[prompt] = true
				if sample_index == 0:
					topic = str(q["topic"])
					print("  ", topic, ": ", prompt)
					print("    Answer: ", q["answer"])
				_check(not topic.is_empty() and q["topic"] == topic, context + ": inconsistent topic")
				var correct_text: String = "%.5f" % answer
				_check(Bank.is_correct(correct_text, q), context + ": correct answer rejected")
				_check(Bank.is_correct(" " + correct_text + " ", q), context + ": whitespace rejected")
				_check(not Bank.is_correct("%.5f" % (answer + 1.0), q), context + ": incorrect answer accepted")
				_check(not Bank.is_correct("abc", q), context + ": nonnumeric answer accepted")
				_check(not Bank.is_correct("", q), context + ": blank answer accepted")
			_check(prompts.size() > 1, "grade %d template %d: no variation" % [grade, template_index])
			_check(not grade_topics.has(topic), "grade %d: duplicate topic %s" % [grade, topic])
			grade_topics[topic] = true
		_check(grade_topics.size() == 12, "grade %d: expected 12 topics" % grade)
		for i in range(100):
			var q: Dictionary = Bank.generate_question(grade)
			_check(q.get("grade", -1) == grade and grade_topics.has(q.get("topic", "")), "random selection returned wrong grade or topic")

	_check(Bank.is_correct("0", {"answer": 0}), "zero rejected")
	_check(not Bank.is_correct("abc", {"answer": 0}), "invalid text accepted as zero")
	_check(Bank.is_correct("-3.50", {"answer": -3.5}), "negative decimal rejected")
	_check(Bank.is_correct("0.00012", {"answer": 0.00012}), "small decimal rejected")
	_check(not Bank.is_correct("0.00013", {"answer": 0.00012}), "incorrect small decimal accepted")
	print("\nTemplates checked: 36")
	print("Generated template samples: ", generated)
	print("Random-selection checks: 300")
	print("Failures: ", failures)
	if failures == 0:
		print("QUESTION BANK TEST PASSED")
		quit(0)
	else:
		print("QUESTION BANK TEST FAILED")
		quit(1)
