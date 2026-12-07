extends PathFollow2D

@export var velocity: float = 100
@export var sides: int = 3
@export var color: Color = Color.DARK_ORANGE
@export var radius: int = 30
@export var width: int = 5

@onready var collision_detection: CollisionPolygon2D = $Area2D/CollisionShape2D
@onready var enemy_area: Area2D = $Area2D
var _points: PackedVector2Array


func _ready() -> void:
	_draw_enemy()
	enemy_area.area_entered.connect(_on_projectile_hit)


func get_regular_polygon(sides: int) -> PackedVector2Array:
	var vertices = PackedVector2Array()
	for v in sides + 1:
		vertices.append(Vector2(radius,0).rotated(v * 2 * PI / sides))
	return vertices


func _draw_enemy() -> void:
	_points = get_regular_polygon(sides)
	collision_detection.set_deferred("polygon", _points)
	queue_redraw()


func _on_projectile_hit(projectile: Area2D) -> void:
	sides -= projectile.damage
	projectile.queue_free()
	if (sides < 3): # enemy dies at triangle state
		queue_free()
	else:
		_draw_enemy() # visually update enemy health


func _draw() -> void:
	draw_polyline(_points, color, width)


func _process(delta: float) -> void:
	progress += velocity * delta
	if progress_ratio >= 1:
		queue_free()
