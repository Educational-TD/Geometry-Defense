extends Control

@export var MenuDarken: Control
@export var OnPauseFocus: Control
@export var OnUnpauseFocus: Control

func _on_pause() -> void:
	MenuDarken.show()
	show()
	get_tree().paused = true
	Music.player.volume_db = -5
	OnPauseFocus.grab_focus.call_deferred()

func _on_unpause() -> void:
	MenuDarken.hide()
	hide()
	get_tree().paused = false
	Music.player.volume_db = 0
	OnUnpauseFocus.grab_focus.call_deferred()


func _input(_event: InputEvent) -> void:
	if $"../GameOverMenu".visible:
		return

	if Input.is_action_just_pressed("ui_cancel"):
		accept_event()
		if visible:
			_on_unpause()
		else:
			_on_pause()
