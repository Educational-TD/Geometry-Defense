extends PathFollow2D

@export var velocity: float = 100
@export var sides: int = 3
@export var color: Color = Color.DARK_ORANGE
@export var radius: int = 30
@export var width: int = 5

@onready var collision_detection: CollisionPolygon2D = $Area2D/CollisionShape2D
@onready var enemy_area: Area2D = $Area2D
var health: int = 10
var _points: PackedVector2Array


func _ready() -> void:
	_points = get_regular_polygon(sides)
	_setup_enemy()

func get_regular_polygon(sides: int) -> PackedVector2Array:
	var vertices = PackedVector2Array()
	for v in sides + 1:
		vertices.append(Vector2(radius,0).rotated(v * 2 * PI / sides))
	return vertices

func _setup_enemy() -> void:
	collision_detection.polygon = _points
	enemy_area.area_entered.connect(_on_projectile_hit)
	queue_redraw()


func _on_projectile_hit(projectile: Area2D) -> void:
	print("Hit for %d" % projectile.damage)
	projectile.queue_free()
	queue_free()

func _draw() -> void:
	draw_polyline(_points, color, width)

func _process(delta: float) -> void:
	progress += velocity * delta
	if progress_ratio >= 1:
		queue_free()
