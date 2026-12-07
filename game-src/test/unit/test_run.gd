extends GutTest
## Script for testing primary game funtionality

# Must use the scene itself
const Run := preload("res://scenes/run/run.tscn")
var run_test


func before_each() -> void:
	run_test = add_child_autofree(Run.instantiate())


## Runs the 'run' scene for about 25 frames and records the average
## time between frames. Checks that this is less than what would be
## expected for 20 frames per second. 
func test_run_fps() -> void:
	await wait_physics_frames(5)
	
	var frames_to_test: int = 20
	var start_time: int = Time.get_ticks_usec()
	
	await wait_physics_frames(frames_to_test)
	
	var elapsed_ms: float = (Time.get_ticks_usec() - start_time) / 1000.0
	var avg_frame_ms: float = elapsed_ms / frames_to_test
	var expected_threshold: float = 1000.0 / frames_to_test
	
	# 50 ms per frame = 20 FPS
	assert_lt(avg_frame_ms, expected_threshold)
