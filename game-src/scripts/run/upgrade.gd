extends Button

enum TowerAttributes {DAMAGE = 0, FIRE_RATE = 1, RANGE = 2}

@export var attribute : TowerAttributes
@export var QuestionMenu : Control

var has_selected_tower: bool
var selected_tower: Control


func _on_map_selected_tower_update(has_selected_tower: bool, tower: Control) -> void:
	self.has_selected_tower = has_selected_tower
	selected_tower = tower

## Clicking one of the stat upgrade buttons will open a question
##
## upgrade_state - identifier for which btn was clicked
func _on_pressed(upgrade_stat: int) -> void:
	if has_selected_tower:
		var success = await QuestionMenu.ask_question()
		grab_focus.call_deferred()
		if success: # If answer was answered correctly, upgrade the stat
			match upgrade_stat:
				TowerAttributes.DAMAGE:
					selected_tower.damage += 1
				TowerAttributes.FIRE_RATE:
					selected_tower.fire_rate *= 0.95
				TowerAttributes.RANGE:
					selected_tower.range += 20
