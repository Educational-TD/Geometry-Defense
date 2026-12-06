extends Area2D

var velocity = Vector2(0, 0)
var damage

func _process(delta: float) -> void:
	position += velocity * delta
