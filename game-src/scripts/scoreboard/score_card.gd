extends PanelContainer


func fill_card(index: int, score: SavedScores.Score) -> void:
	$HBoxContainer/Index.text = str(index)
	$HBoxContainer/Score.text = str(score.score)
	$HBoxContainer/Wave.text = str(score.wave)
	$HBoxContainer/Time.text = score.time
	$HBoxContainer/Date.text = score.date
