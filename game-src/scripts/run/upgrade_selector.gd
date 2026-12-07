extends HBoxContainer

@onready var QuestionMenu = %QuestionMenu

func _input(event: InputEvent) -> void:
	if QuestionMenu.visible == false:
		if Input.is_action_just_pressed("upgrade_damage"):
			$DamageUpgrade/InputDetector.pressed.emit()
			accept_event()
		if Input.is_action_just_pressed("upgrade_fire_rate"):
			$FireRateUpgrade/InputDetector.pressed.emit()
			accept_event()
		if Input.is_action_just_pressed("upgrade_range"):
			$RangeUpgrade/InputDetector.pressed.emit()
			accept_event()

func _on_map_selected_tower_update(has_selected_tower: bool, tower: Control) -> void:
	if has_selected_tower:
		show()
	else:
		hide()
