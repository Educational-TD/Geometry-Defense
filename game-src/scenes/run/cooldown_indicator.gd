extends ProgressBar

@export var Cooldown: Timer

func _ready() -> void:
	Cooldown.stop()

func _process(delta: float) -> void:
	value = Cooldown.time_left / Cooldown.wait_time
