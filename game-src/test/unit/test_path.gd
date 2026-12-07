extends GutTest
## Script for testing path methods

const Path := preload("res://scripts/run/map/path.gd")
var test_path: Path


## Create a new instance of the path before each test
func before_each() -> void:
	test_path = add_child_autofree(Path.new())


## Checks that spawning a new enemy will in fact add the enemy to the scene tree
func test_spawn_enemy() -> void:
	test_path.spawn_enemy()
	# Should be at 0 beforehand and 1 spawning
	assert_eq(test_path.get_child_count(), 1)
