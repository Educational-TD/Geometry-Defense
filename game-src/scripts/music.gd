extends Node

var player: AudioStreamPlayer

func _ready() -> void:
	player = AudioStreamPlayer.new()
	player.stream = preload("res://audio/mythica.mp3")
	player.stream.loop = true # Loop
	player.bus = &"Music" # Optional: route to your Music bus
	player.process_mode = Node.PROCESS_MODE_ALWAYS # Optional: keep playing when paused
	add_child(player)
