extends HBoxContainer


func _on_map_selected_tower_update(has_selected_tower: bool, tower: Control) -> void:
	if has_selected_tower:
		show()
	else:
		hide()
