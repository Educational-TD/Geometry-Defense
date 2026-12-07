extends Area2D

var velocity = Vector2(0, 0)
var damage

func _process(delta: float) -> void:
	position += velocity * delta
	# Check if the projectile is within the viewport, kill it if not
	if not get_viewport_rect().has_point(global_position):
		queue_free()
