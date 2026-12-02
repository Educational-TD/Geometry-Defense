extends Node
## This calss is used for loading and saving obtained scores.
##
## On game start this class will attempt to load any previously saved scores
## if no scores have been saved (this is the first time the user plays) then
## placeholder scores are put in the global scores array.

const _file_path: String = "user://scores.cfg" ## Default save location

var _scores_config: ConfigFile ## Stores loaded file
var scores: Array[Score] ## Stores scores to be used in the scoreboard

## The Score class serves as a simple data class.
class Score:
	var score: int ## Calculated score
	var wave: int ## Wave reached
	var time: String ## Duration of run
	var date: String ## Date of run completion
	var _placeholder: bool = false ## Indicator if the score exists

	func _init(score: int = 0, wave: int = 0, time: String = "", date: String = "") -> void:
		self.score = score
		self.wave = wave
		self.time = time
		self.date = date

	## Return true if the score is a placeholder 
	func score_is_blank() -> bool:
		return _placeholder

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_scores_config = ConfigFile.new()
	var err = _scores_config.load(_file_path)
	# Initially fill top_scores with blanks
	for i in range(5):
		scores.append(Score.new())
	
	if err != OK:
		pass # Use default blank scores
	else:
		load_scores() # Get current settings

## Take the values saved in the ConfigFile and load them into
## the scores array.
func load_scores() -> void:
	for i in range(5):
		scores[i] = _scores_config.get_value("Scores", str(i), Score.new())

## Save local top scores into the ConfigFile object and save to default location.
func save_scores() -> void:
	# set values
	for i in range(5):
		_scores_config.set_value("Scores", str(i), scores[i])
	# save config to file system
	var err = _scores_config.save(_file_path)
	
	if err != OK:
		print("Error in saving config")
