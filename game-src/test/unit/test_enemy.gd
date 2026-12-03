extends GutTest
## Script for testing enemy methods

const Enemy := preload("res://scripts/run/map/enemy.gd")
var test_enemy: Enemy


## Instatiate an enemy before each test
func before_each() -> void:
	test_enemy = autofree(Enemy.new())


## Ensure that a given number of sides returns the correct number of vec2
## needed to draw that shape. Additionally the first and last vectors should
## be the same.
func test_get_regular_polygon() -> void:
	var triangle := 3
	var square := 4
	var pentagon := 5
	var shape: PackedVector2Array
	
	shape = test_enemy.get_regular_polygon(triangle)
	assert_eq(shape.size(), triangle + 1)
	assert_almost_eq(shape[0], shape[shape.size()-1], Vector2(0.001, 0.001))
	shape = test_enemy.get_regular_polygon(square)
	assert_eq(shape.size(), square + 1)
	assert_almost_eq(shape[0], shape[shape.size()-1], Vector2(0.001, 0.001))
	shape = test_enemy.get_regular_polygon(pentagon)
	assert_eq(shape.size(), pentagon + 1)
	assert_almost_eq(shape[0], shape[shape.size()-1], Vector2(0.001, 0.001))
