extends Area2D

#var velocity = Vector2(0, 0)
var damage
var speed: float = 500
var turn_rate: float = 10.0
var target: Node2D = null

func _process(delta: float) -> void:
	if is_instance_valid(target):
		var desired_angle: float = (target.global_position - global_position).angle()
		rotation = rotate_toward(rotation, desired_angle, turn_rate * delta)

	position += Vector2.RIGHT.rotated(rotation) * speed * delta
	#position += velocity * delta
	# Check if the projectile is within the viewport, kill it if not
	if not get_viewport_rect().has_point(global_position):
		queue_free()
