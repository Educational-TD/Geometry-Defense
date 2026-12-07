extends Node

var player: AudioStreamPlayer

func _ready() -> void:
	player = AudioStreamPlayer.new()
	player.stream = preload("res://audio/mythica.mp3")
	player.bus = &"Music" # Optional: route to your Music bus
	player.process_mode = Node.PROCESS_MODE_ALWAYS # Optional: keep playing when paused
	add_child(player)
	player.play()
