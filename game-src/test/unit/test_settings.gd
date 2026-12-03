extends GutTest
## Script for testing all setting changes


## Saves a new volume value to file and checks if the change persists
## after loading the settings from config again.
func test_saving_volume_change() -> void:
	var old_volume := Settings.volume
	var new_volume: float
	if old_volume == 0:
		new_volume = 0.5
	else:
		new_volume = old_volume * 0.5
	
	Settings.volume = new_volume
	Settings.save_user_config() # Save after changing volume
	Settings.volume = old_volume
	Settings.load_from_config() # Load from file
	assert_eq(new_volume, Settings.volume)

## Saves a new difficulty value to file and checks if the change persists
## after loading the settings from config again.
func test_saving_difficulty_change() -> void:
	var old_diff := Settings.difficulty
	var new_diff: Settings.Difficulty
	if (
		old_diff == Settings.Difficulty.GRADE_6
		or old_diff == Settings.Difficulty.GRADE_8
	):
		new_diff = Settings.Difficulty.GRADE_7
	else:
		new_diff = Settings.Difficulty.GRADE_6

	Settings.difficulty = new_diff
	Settings.save_user_config() # Save after changing difficulty
	Settings.difficulty = old_diff
	Settings.load_from_config() # Load from file
	assert_eq(new_diff, Settings.difficulty)

## Saves a new keybind for the damage_upgrade action and checks if the change
## persists after loading the settings from config again.
func test_saving_keybind_change() -> void:
	var dmg := "upgrade_damage"
	var old_keybind := Settings.keybinds[dmg]
	var new_keybind: String
	if old_keybind == "1":
		new_keybind = "0"
	else:
		new_keybind = "1"

	Settings.keybinds[dmg] = new_keybind
	Settings.save_user_config() # Save after changing keybind
	Settings.keybinds[dmg] = old_keybind
	Settings.load_from_config() # Load from file
	assert_eq(new_keybind, Settings.keybinds[dmg])
