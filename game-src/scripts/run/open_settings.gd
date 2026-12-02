extends Button

const SETTINGS_MENU = preload("res://scenes/settings_menu/settings_menu.tscn")

var _settings: Control = null

func _pressed() -> void:
	_settings = SETTINGS_MENU.instantiate()
	owner.add_child(_settings)
	_settings.exit.connect(_on_close)
	

func _on_close() -> void:
	_settings.queue_free()
	grab_focus.call_deferred()
