extends Node
## This calss is used for loading and saving obtained scores.
##
## On game start this class will attempt to load any previously saved scores
## if no scores have been saved (this is the first time the user plays) then
## placeholder scores are put in the global scores array.

const _file_path: String = "user://scores.cfg" ## Default save location
const _MAX_SAVES: int = 5 ## Only save 5 scores in total
## Mapping of months to ints
const _MONTHS = {
	0: "Jan",
	1: "Feb",
	2: "Mar",
	3: "Apr",
	4: "May",
	5: "Jun",
	6: "Jul",
	7: "Aug",
	8: "Sep",
	9: "Oct",
	10: "Nov",
	11: "Dec",
}

var _scores_config: ConfigFile ## Stores loaded file
var _total_saved := 0 ## Keeps track of the number of saved scores
var scores: Array[Score] ## Stores scores to be used in the scoreboard

## The Score class serves as a simple data class.
class Score:
	var score: int ## Calculated score
	var wave: int ## Wave reached
	var time: String ## Duration of run
	var date: String ## Date of run completion

	func _init(
		score: int = 0,
		wave: int = 0,
		time: String = "",
		date: String = "",
	) -> void:
		self.score = score
		self.wave = wave
		self.time = time
		self.date = date

	## Return true if the score is a placeholder 
	func score_is_blank() -> bool:
		# If values have been set this is a real score
		if score and wave and time and date:
			return false
		else:
			return true
		
	func _serialize() -> Dictionary[String, String]:
		return {
			"score": str(score),
			"wave": str(wave),
			"time": time,
			"date": date,
		}
	
	func _deserialize(data: Dictionary[String, String]) -> void:
		score = int(data["score"])
		wave = int(data["wave"])
		time = data["time"]
		date = data["date"]


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_scores_config = ConfigFile.new()
	var err = _scores_config.load(_file_path)
	# Initially fill top_scores with blanks
	for i in range(_MAX_SAVES):
		scores.append(Score.new())
	
	if err != OK:
		pass # Use default blank scores
	else:
		load_scores() # Get current settings


## Take the values saved in the ConfigFile and load them into
## the scores array.
func load_scores() -> void:
	_total_saved = 0

	for i in range(_MAX_SAVES):
		# Get serialized saved data
		var data: Dictionary
		data = _scores_config.get_value("Scores", str(i), {})

		scores[i] = Score.new()
		if not data.is_empty():
			scores[i]._deserialize(data) # Build new object
			if not scores[i].score_is_blank():
				_total_saved += 1


## Save local top scores into the ConfigFile object and save to default location.
func save_scores() -> void:
	for i in range(_MAX_SAVES):
		# Save object as serialized data
		var data: Dictionary
		data = scores[i]._serialize()
		_scores_config.set_value("Scores", str(i), data)

	# Save config to file system
	var err = _scores_config.save(_file_path)
	if err != OK:
		print("Error in saving config")


## Resets the saved scores
func clear_scores() -> void:
	_scores_config.clear()
	_scores_config.save(SavedScores._file_path)
	load_scores()


## Checks if no scores have been saved yet
##
## returns true if no score have yet been saved.
func no_saved_scores() -> bool:
	for i in range(_MAX_SAVES):
		if not scores[i].score_is_blank():
			return false
	return true


## Attempts to save a new score by comparing it to the current top 5 scores
##
## new_score - The new score to be compared
## returns the index where the score was saved or -1 if it was not a top 5 score
func save_new_score(new_score: Score) -> int:
	var score_saved := -1
	for i in range(_MAX_SAVES):
		if scores[i].score_is_blank() or _compare_score(new_score, scores[i]):
			if _total_saved != _MAX_SAVES:
				scores.insert(i, new_score)
			else:
				scores[i] = new_score
			score_saved = i
			_total_saved += 1
			# Quickly save scores to file if the new_score is a top 5
			save_scores()
			break
	return score_saved
	


## Sorts the saved scores in the following order: by score, by playtime
## and finally by date achieved
func _sort_scores() -> void:
	scores.sort_custom(_compare_score)


## Compares the score of two scores for sorting
##
## score1 - the first score
## score2 - the second score
## returns true if score1 is a higher score than score2
func _compare_score(score1: Score, score2: Score) -> bool:
	var comp = score1.score - score2.score
	if comp == 0: # Tie
		return _compare_playtime(score1, score2)
	else:
		return comp > 0 # Higher score goes first


## Compares the playtime of two scores for sorting
##
## score1 - the first score
## score2 - the second score
## returns true if score2 took less time than score1
func _compare_playtime(score1: Score, score2: Score) -> bool:
	var comp = score1.time.naturalnocasecmp_to(score2.time)
	if comp == 0:
		return _compare_date(score1, score2)
	else:
		return comp < 0 # Less playtime comes first


## Compares the date of two scores for sorting
##
## score1 - the first score
## score2 - the second score
## returns true if score2 was achieved before score1
func _compare_date(score1: Score, score2: Score) -> bool:
	var converted1 = _date_to_int(score1.date)
	var converted2 = _date_to_int(score2.date)
	return (converted1 - converted2) < 0 # Earlier date comes first


## Convert a date into a string.
##
## date - The date to convert
## returns a number representing YYYYMMDD
func _date_to_int(date: String) -> int:
	var parts = date.split(",")
	
	var year = int(parts[1].substr(parts[1].length() - 4))
	var month = _MONTHS.find_key(parts[0].substr(0, 3))
	var day = int(parts[0].substr(4))
	
	var formatted = "%04d%02d%02d" % [year, month, day]
	return int(formatted)
