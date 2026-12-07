extends GutTest
## Script for testing all score saving methods

var score_1: SavedScores.Score
var score_2: SavedScores.Score
var score_3: SavedScores.Score
var score_4: SavedScores.Score
var score_5: SavedScores.Score

## Refresh score variables with default state:
## score = 10
## wave = 1
## time = 12:34:56
## date = Jan 1, 2026
func before_each() -> void:
	# Reset save file
	SavedScores._scores_config.clear()
	SavedScores._scores_config.save(SavedScores._file_path)
	SavedScores.load_scores()
	
	score_1 = SavedScores.Score.new(
		10,
		1,
		"12:34:56",
		"Jan 1, 2026"
	)
	score_2 = SavedScores.Score.new(
		10,
		1,
		"12:34:56",
		"Jan 1, 2026"
	)
	score_3 = SavedScores.Score.new(
		10,
		1,
		"12:34:56",
		"Jan 1, 2026"
	)
	score_4 = SavedScores.Score.new(
		10,
		1,
		"12:34:56",
		"Jan 1, 2026"
	)
	score_5 = SavedScores.Score.new(
		10,
		1,
		"12:34:56",
		"Jan 1, 2026"
	)


## Check if sorting by score works, higher score should come first
func test_sort_by_score() -> void:
	score_1.score = 100
	
	# Compare 100 > 10
	var comp = SavedScores._compare_score(score_1, score_2)
	assert_eq(comp, true)
	
	score_2.score = 200
	
	# Compare 100 > 200
	comp = SavedScores._compare_score(score_1, score_2)
	assert_eq(comp, false)


## Check if sorting by play time works, less play time should come first
func test_sort_by_time() -> void:
	score_1.time = "11:11:11"
	
	# Compare 11:11:11 < 12:34:56
	var comp = SavedScores._compare_playtime(score_1, score_2)
	assert_eq(comp, true)
	
	score_2.time = "00:11:00"
	
	# Compare 11:11:11 < 00:11:00
	comp = SavedScores._compare_playtime(score_1, score_2)
	assert_eq(comp, false)


## Check if sorting by date works, earlier dates should come first
func test_sort_by_date() -> void:
	score_1.date = "Dec 31, 2025"
	
	# Compare Dec 31, 2025 < Jan 1, 2026
	var comp = SavedScores._compare_date(score_1, score_2)
	assert_eq(comp, true)
	
	score_2.date = "Dec 30, 2025"
	
	# Compare Dec 31, 2025 < Dec 30, 2025
	comp = SavedScores._compare_date(score_1, score_2)
	assert_eq(comp, false)


## Saves a new score to file and checks if the score persists after loading 
## scores from file.
func test_saving_scores() -> void:
	var random_score := randi_range(1, 1000)

	score_1.score = random_score
	# score_1 is placed in index 0 since scores array is empty currently
	var i = SavedScores.save_new_score(score_1)
	SavedScores.scores[0].score = 0
	SavedScores.load_scores()

	var loaded_val := SavedScores.scores[i].score
	assert_eq(loaded_val, random_score)


## Check that adding new scores in reverse sort order will result in
## correctly ordered scores.
func test_new_score_ordering() -> void:
	score_2.score = 11
	score_3.score = 12
	score_4.score = 13
	score_5.score = 14
	# saving them in this order should result in array with scores [14,13,12,11,10]
	SavedScores.save_new_score(score_1)
	SavedScores.save_new_score(score_2)
	SavedScores.save_new_score(score_3)
	SavedScores.save_new_score(score_4)
	SavedScores.save_new_score(score_5)

	for i in range(SavedScores._MAX_SAVES):
		assert_eq(SavedScores.scores[i].score, 14 - i)


## Checks that if a new score which is lower than the current top 5 is passed 
## to save_new_score, then the new score will not actually be saved.
func test_new_low_score() -> void:
	score_2.score = 11
	score_3.score = 12
	score_4.score = 13
	score_5.score = 14
	# scores will be [14,13,12,11,10]
	SavedScores.save_new_score(score_1)
	SavedScores.save_new_score(score_2)
	SavedScores.save_new_score(score_3)
	SavedScores.save_new_score(score_4)
	SavedScores.save_new_score(score_5)
	SavedScores.load_scores()
	score_1.score = 5 # less than the lowest saved score
	var i: int = SavedScores.save_new_score(score_1)
	# returns -1 if the score wasn't saved
	assert_eq(i, -1)


## Checks that score_is_blank returns true if a score is missing any attribute
func test_score_is_blank() -> void:
	var test_score := SavedScores.Score.new()
	
	assert_eq(true, test_score.score_is_blank())
	test_score.score = 1
	assert_eq(true, test_score.score_is_blank())
	test_score.wave = 1
	assert_eq(true, test_score.score_is_blank())
	test_score.time = "12:34:56"
	assert_eq(true, test_score.score_is_blank())
	test_score.date = "Jan 1, 2026"
	assert_eq(false, test_score.score_is_blank())
	test_score.score = 0
	assert_eq(true, test_score.score_is_blank())
