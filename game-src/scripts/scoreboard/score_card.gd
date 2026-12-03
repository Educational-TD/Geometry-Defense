extends PanelContainer

## Helper function to quickly set the values of the placeholder scorecards
func fill_card(index: int, score: SavedScores.Score) -> void:
	$HBoxContainer/Index.text = str(index)
	$HBoxContainer/Score.text = str(score.score)
	$HBoxContainer/Wave.text = str(score.wave)
	$HBoxContainer/Time.text = score.time
	$HBoxContainer/Date.text = score.date
	
	visible = true # make this card visible
