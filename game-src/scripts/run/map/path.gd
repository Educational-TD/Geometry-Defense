extends Path2D

@export var path_width : int = 40
@export var path_color : Color = Color(0.97, 0.65, 0.39, 0.4)

func _draw() -> void:
	draw_polyline(curve.get_baked_points(), path_color, path_width)


var enemy = preload("res://scenes/run/enemy.tscn")

## Spawns an enemy along the path with the specified number of polygon sides.
func spawn_enemy(initial_sides: int = 3) -> void:
	var new_enemy: PathFollow2D = enemy.instantiate()
	new_enemy.sides = initial_sides
	add_child(new_enemy)
	