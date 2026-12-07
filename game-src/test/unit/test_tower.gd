extends GutTest
## Script for testing tower methods

# Must use the scene itself to check visibility
const Tower := preload("res://scenes/run/tower.tscn")
var test_tower


## Instatiate a tower before each test
func before_each() -> void:
	test_tower = add_child_autofree(Tower.instantiate())
	


## Check the is_selected and ExtraInfo visibility after using the 
## toggle_selected() method
func test_toggle_selected() -> void:
	# False by default
	assert_eq(test_tower.is_selected, false)
	assert_eq(test_tower.ExtraInfo.visible, false)
	test_tower.toggle_selected()
	# Should be true now
	assert_eq(test_tower.is_selected, true)
	assert_eq(test_tower.ExtraInfo.visible, true)
	# Toggle back to false
	test_tower.toggle_selected()
	assert_eq(test_tower.is_selected, false)
	assert_eq(test_tower.ExtraInfo.visible, false)
