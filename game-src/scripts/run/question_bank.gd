class_name QuestionBank
extends RefCounted
## Randomized numeric math questions for Grades 6-8.
## Each result includes grade, topic, question, answer and solution.

const TEMPLATES_PER_GRADE: int = 12

## Pass grade 6, 7 or 8. Omit template_index for random selection.
## Explicit indices 0-11 are useful for testing every topic.
static func generate_question(grade: int, template_index: int = -1) -> Dictionary:
	if grade < 6 or grade > 8 or template_index < -1 or template_index >= TEMPLATES_PER_GRADE:
		push_error("Invalid question grade or template index")
		return {}
	var index: int = template_index
	if index == -1:
		index = randi_range(0, TEMPLATES_PER_GRADE - 1)
	match grade:
		6:
			return _grade_6(index)
		7:
			return _grade_7(index)
		8:
			return _grade_8(index)
	return {}

## Accept numeric input only, including negative numbers and decimals.
static func is_correct(response: String, question: Dictionary) -> bool:
	var cleaned: String = response.strip_edges().replace("−", "-")
	if not cleaned.is_valid_float() or not question.has("answer"):
		return false
	var value: float = cleaned.to_float()
	return is_finite(value) and absf(value - float(question["answer"])) <= 0.000000001

static func _make(grade: int, topic: String, prompt: String, answer: float, explanation: String) -> Dictionary:
	return {
		"grade": grade,
		"topic": topic,
		"question": prompt,
		"answer": answer,
		"solution": "%s = %s" % [explanation, str(answer)]
	}

static func _scores(low: int, high: int) -> Array[int]:
	var scores: Array[int] = []
	for i in range(5):
		scores.append(randi_range(low, high))
	return scores

static func _score_text(scores: Array[int]) -> String:
	var parts: PackedStringArray = []
	for score in scores:
		parts.append(str(score))
	return ", ".join(parts)

static func _grade_6(index: int) -> Dictionary:
	match index:
		0: # Unit rate
			var rate: int = randi_range(8, 30)
			var hours: int = randi_range(2, 6)
			var parcels: int = rate * hours
			return _make(6, "Unit Rate", "A courier delivers %d parcels in %d hours at a constant rate. How many parcels per hour?" % [parcels, hours], rate, "%d ÷ %d" % [parcels, hours])
		1: # Total cost
			var price: float = [1.25, 1.50, 1.75, 2.0, 2.50, 3.50].pick_random()
			var count: int = randi_range(2, 10)
			return _make(6, "Total Cost", "Each notebook costs $%.2f. How many dollars do %d notebooks cost?" % [price, count], price * count, "%.2f × %d" % [price, count])
		2: # Evaluate expression
			var b: int = randi_range(2, 9)
			var c: int = randi_range(1, 9)
			var answer: int = randi_range(1, 20)
			var a: int = b * c + answer
			return _make(6, "Evaluate an Expression", "When x = %d, what is %d − %dx?" % [c, a, b], answer, "%d − %d × %d" % [a, b, c])
		3: # Percent of a quantity
			var count: int = 20 * randi_range(1, 10)
			var percent: int = [5, 10, 20, 25, 50, 75].pick_random()
			return _make(6, "Percent of a Quantity", "A class collects %d cans. %d%% are soda cans. How many soda cans did the class collect?" % [count, percent], count * percent / 100.0, "%d × %d ÷ 100" % [count, percent])
		4: # Median
			var scores: Array[int] = _scores(0, 20)
			var prompt: String = "What is the median of these five scores? %s" % _score_text(scores)
			scores.sort()
			return _make(6, "Median", prompt, scores[2], "Middle value of [%s]" % _score_text(scores))
		5: # Coordinate shift
			var x: int = randi_range(-6, 6)
			var y: int = randi_range(-6, 6)
			var distance: int = randi_range(1, 8)
			return _make(6, "Coordinate Shift", "A marker starts at (%d, %d) and moves %d units right. What is its new x-coordinate?" % [x, y, distance], x + distance, "%d + %d" % [x, distance])
		6: # Equivalent ratios
			var blue: int = randi_range(2, 6)
			var red: int = randi_range(2, 6)
			var multiplier: int = randi_range(2, 5)
			var total_red: int = red * multiplier
			return _make(6, "Equivalent Ratios", "A pattern uses %d blue tiles for every %d red tiles. If it uses %d red tiles, how many blue tiles does it use?" % [blue, red, total_red], blue * multiplier, "%d × %d ÷ %d" % [blue, total_red, red])
		7: # Missing amount
			var price: int = randi_range(20, 90)
			var saved: int = randi_range(1, price - 1)
			return _make(6, "Missing Amount", "A pass costs %d coins. You have %d coins. How many more coins do you need?" % [price, saved], price - saved, "%d − %d" % [price, saved])
		8: # Range
			var scores: Array[int] = _scores(2, 30)
			var prompt: String = "Your last five scores were %s. What is their range?" % _score_text(scores)
			scores.sort()
			return _make(6, "Range", prompt, scores[4] - scores[0], "%d − %d" % [scores[4], scores[0]])
		9: # Absolute value
			var x: int = randi_range(-20, -1)
			return _make(6, "Absolute Value", "A point sits at %d on a number line. How many units is it from zero?" % x, absi(x), "|%d|" % x)
		10: # Triangle area
			var base: int = 2 * randi_range(1, 8)
			var height: int = randi_range(2, 10)
			return _make(6, "Triangle Area", "A triangle has a base of %d cm and a perpendicular height of %d cm. What is its area in square centimeters?" % [base, height], base * height / 2.0, "%d × %d ÷ 2" % [base, height])
		11: # Decimal division
			var divisor_tenths: int = randi_range(2, 5)
			var answer: int = randi_range(2, 9)
			var divisor: float = divisor_tenths / 10.0
			var dividend: float = divisor_tenths * answer / 10.0
			return _make(6, "Decimal Division", "What is %.1f divided by %.1f?" % [dividend, divisor], answer, "%.1f ÷ %.1f" % [dividend, divisor])
	return {}

static func _grade_7(index: int) -> Dictionary:
	match index:
		0: # Temperature change
			var temperature: int = randi_range(-20, 5)
			var rise: int = randi_range(1, 30)
			return _make(7, "Temperature Change", "The temperature is %d°F. It rises by %d degrees. What is the new temperature in °F?" % [temperature, rise], temperature + rise, "%d + %d" % [temperature, rise])
		1: # Arithmetic pattern
			var a: int = randi_range(1, 10)
			var step: int = randi_range(2, 6)
			var position: int = randi_range(5, 10)
			return _make(7, "Arithmetic Pattern", "A pattern starts %d, %d, %d and increases by the same amount each time. What number is in position %d?" % [a, a + step, a + 2 * step, position], a + (position - 1) * step, "%d + (%d − 1) × %d" % [a, position, step])
		2: # Spinner probability
			var sections: int = [4, 5, 10, 20].pick_random()
			var red: int = randi_range(1, sections - 1)
			return _make(7, "Spinner Probability", "A fair spinner has %d equal sections, and %d are red. What percentage of spins would you expect to land on red? Enter a number without the %% sign." % [sections, red], 100.0 * red / sections, "100 × %d ÷ %d" % [red, sections])
		3: # Drawing scale
			var distance: int = randi_range(2, 8)
			var scale_value: int = [5, 10, 15, 20].pick_random()
			var length: int = distance * scale_value
			return _make(7, "Drawing Scale", "On a map, %d cm represents %d meters. How many meters does 1 cm represent?" % [distance, length], scale_value, "%d ÷ %d" % [length, distance])
		4: # Sale price
			var price: int = 20 * randi_range(1, 10)
			var discount: int = [5, 10, 15, 20, 25, 50].pick_random()
			return _make(7, "Sale Price", "A backpack costs $%d before a %d%% discount. What is its sale price in dollars before tax?" % [price, discount], price * (100 - discount) / 100.0, "%d × (100 − %d) ÷ 100" % [price, discount])
		5: # Fractional time
			var quarters: int = randi_range(1, 3)
			var speed: int = [8, 12, 16, 20].pick_random()
			var time_text: String = ["1/4", "1/2", "3/4"][quarters - 1]
			var distance: int = int(speed * quarters / 4.0)
			return _make(7, "Fractional Time", "A cyclist rides %d miles in %s of an hour at a constant speed. How many miles would they ride in one hour?" % [distance, time_text], speed, "%d ÷ (%s)" % [distance, time_text])
		6: # Missing factor
			var a: int = randi_range(2, 9)
			var k: int = randi_range(2, 9)
			var b: int = a * k
			return _make(7, "Missing Factor", "The expressions %dx + %d and %d(x + k) are equal for every x. What is k?" % [a, b, a], k, "%d ÷ %d" % [b, a])
		7: # Signed decimals
			var a: float = [-7.5, -5.5, -3.5].pick_random()
			var b: int = [2, 4, 6].pick_random()
			return _make(7, "Signed Decimals", "What is %.1f + %d?" % [a, b], a + b, "%.1f + %d" % [a, b])
		8: # Percent increase
			var price: int = 20 * randi_range(1, 5)
			var increase: int = [5, 10, 15, 25].pick_random()
			return _make(7, "Percent Increase", "A ticket cost $%d last year. The price rose by %d%%. What is the new price in dollars?" % [price, increase], price * (100 + increase) / 100.0, "%d × (100 + %d) ÷ 100" % [price, increase])
		9: # Signed multiplication
			var a: int = randi_range(-9, -2)
			var b: int = randi_range(1, 9)
			if randi_range(0, 1) == 0:
				b = -b
			return _make(7, "Signed Multiplication", "What is (%d) × (%d)?" % [a, b], a * b, "(%d) × (%d)" % [a, b])
		10: # Two-step equation
			var a: int = randi_range(2, 6)
			var x: int = randi_range(3, 9)
			var b: int = randi_range(1, 5)
			var c: int = a * x - b
			return _make(7, "Two-Step Equation", "What value of x makes %dx − %d = %d true?" % [a, b, c], x, "(%d + %d) ÷ %d" % [c, b, a])
		11: # Maximum within a budget
			var total: int = randi_range(25, 50)
			var spent: int = randi_range(5, 15)
			var price: int = randi_range(3, 8)
			return _make(7, "Maximum Within a Budget", "You have %d coins. After spending %d coins, how many whole packs costing %d coins each can you still buy at most?" % [total, spent, price], floorf(float(total - spent) / price), "Round down ((%d − %d) ÷ %d)" % [total, spent, price])
	return {}

static func _grade_8(index: int) -> Dictionary:
	match index:
		0: # Scientific notation
			var mantissa: float = randi_range(12, 99) / 10.0
			var exponent: int = randi_range(-4, 4)
			var answer: float = snappedf(mantissa * pow(10.0, exponent), 0.00001)
			return _make(8, "Scientific Notation", "Write %.1f × 10^(%d) as an ordinary decimal." % [mantissa, exponent], answer, "%.1f × 10^(%d)" % [mantissa, exponent])
		1: # Cube roots
			var answer: int = randi_range(2, 10)
			var number: int = answer * answer * answer
			return _make(8, "Cube Roots", "What value of x makes x³ = %d true?" % number, answer, "Cube root of %d" % number)
		2: # Slope
			var slope: int = randi_range(-4, 4)
			var intercept: int = randi_range(-10, 10)
			var x1: int = randi_range(-4, 4)
			var x2: int = randi_range(-4, 3)
			if x2 >= x1:
				x2 += 1
			var y1: int = slope * x1 + intercept
			var y2: int = slope * x2 + intercept
			return _make(8, "Slope", "A line passes through (%d, %d) and (%d, %d). What is its slope?" % [x1, y1, x2, y2], slope, "(%d − (%d)) ÷ (%d − (%d))" % [y2, y1, x2, x1])
		3: # Pythagorean theorem
			var triple: Vector3i = [Vector3i(3, 4, 5), Vector3i(5, 12, 13), Vector3i(8, 15, 17)].pick_random()
			triple *= randi_range(1, 2)
			return _make(8, "Pythagorean Theorem", "The legs of a right triangle are %d cm and %d cm long. How long is its hypotenuse in centimeters?" % [triple.x, triple.y], triple.z, "√(%d² + %d²)" % [triple.x, triple.y])
		4: # Systems of equations
			var m: int = randi_range(2, 4)
			var k: int = randi_range(2, 4)
			var x: int = randi_range(1, 6)
			var c: int = x * (1 + k * m)
			return _make(8, "Systems of Equations", "If y = %dx and x + %dy = %d, what is x?" % [m, k, c], x, "%d ÷ (1 + %d × %d)" % [c, k, m])
		5: # Product of powers
			var b: int = randi_range(2, 9)
			var m: int = randi_range(2, 8)
			var n: int = randi_range(2, 8)
			return _make(8, "Product of Powers", "If %d^%d × %d^%d = %d^k, what is k?" % [b, m, b, n, b], m + n, "%d + %d" % [m, n])
		6: # Estimate a square root
			var k: int = randi_range(2, 9)
			var number: int = randi_range(k * k + 1, (k + 1) * (k + 1) - 1)
			return _make(8, "Estimate a Square Root", "Between which two consecutive integers does √%d lie? Enter the smaller integer." % number, k, "Smaller integer between bounds %d and %d" % [k, k + 1])
		7: # Cone volume
			var radius: int = randi_range(2, 6)
			var height: int = 3 * randi_range(1, 4)
			return _make(8, "Cone Volume", "A cone has radius %d cm and height %d cm. Its volume is kπ cubic centimeters. What is k?" % [radius, height], radius * radius * height / 3.0, "%d² × %d ÷ 3" % [radius, height])
		8: # Length after translation
			var x: int = randi_range(-5, 5)
			var a: int = randi_range(-8, 8)
			var b: int = randi_range(-8, 7)
			if b >= a:
				b += 1
			var distance: int = randi_range(1, 5)
			return _make(8, "Length After Translation", "A vertical segment joins (%d, %d) and (%d, %d). It moves %d units right. How long is the translated segment in units?" % [x, a, x, b, distance], absi(b - a), "|%d − (%d)|" % [b, a])
		9: # Triangle angles
			var a: int = [30, 40, 55, 65, 80].pick_random()
			var b: int = [30, 40, 55, 65, 80].pick_random()
			return _make(8, "Triangle Angles", "Two interior angles of a triangle measure %d° and %d°. How many degrees is the third angle?" % [a, b], 180 - a - b, "180 − %d − %d" % [a, b])
		10: # Half-turn about the origin
			var x: int = randi_range(1, 9)
			var y: int = randi_range(1, 9)
			if randi_range(0, 1) == 0:
				x = -x
			if randi_range(0, 1) == 0:
				y = -y
			return _make(8, "Half-Turn About the Origin", "Rotate (%d, %d) by 180° about the origin. What is the new x-coordinate?" % [x, y], -x, "−(%d)" % x)
		11: # Similar triangles
			var base: int = randi_range(2, 8)
			var height: int = randi_range(2, 8)
			var multiplier: int = randi_range(2, 4)
			var new_base: int = base * multiplier
			return _make(8, "Similar Triangles", "A triangle has base %d cm and height %d cm. A similar triangle has corresponding base %d cm. What is its corresponding height in cm?" % [base, height, new_base], height * multiplier, "%d × %d ÷ %d" % [height, new_base, base])
	return {}