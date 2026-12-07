extends ProgressBar

@export var Cooldown: Timer

func _ready() -> void:
	Cooldown.stop()

func _process(delta: float) -> void:
	value = 1 - Cooldown.time_left / Cooldown.wait_time
	if value == 1:
		value = 0
