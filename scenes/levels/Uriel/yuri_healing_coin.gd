class_name YuriHealingCoin
extends Area2D

const LANE_Y: Array[float] = [375.0, 445.0, 515.0, 585.0]

@export var speed: float = 320.0
@export var heal_amount: int = 1
var lane_index: int = 0
var _claimed: bool = false
var _frame_timer: float = 0.0


func _ready() -> void:
	add_to_group("yuri_healing_coins")
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	var face: Polygon2D = Polygon2D.new()
	face.name = "WhiteCoinFace"
	face.polygon = _circle_points(18.0, 24)
	face.color = Color(1.0, 0.98, 0.86, 1.0)
	add_child(face)
	var ring: Line2D = Line2D.new()
	ring.name = "CoinEngraving"
	var ring_points: PackedVector2Array = _circle_points(12.0, 24)
	ring_points.append(ring_points[0])
	ring.points = ring_points
	ring.width = 2.5
	ring.default_color = Color(0.35, 0.27, 0.16, 1.0)
	add_child(ring)
	var plus_vertical: ColorRect = ColorRect.new()
	plus_vertical.position = Vector2(-2.0, -8.0)
	plus_vertical.size = Vector2(4.0, 16.0)
	plus_vertical.color = Color(0.25, 0.62, 0.32, 1.0)
	add_child(plus_vertical)
	var plus_horizontal: ColorRect = ColorRect.new()
	plus_horizontal.position = Vector2(-8.0, -2.0)
	plus_horizontal.size = Vector2(16.0, 4.0)
	plus_horizontal.color = Color(0.25, 0.62, 0.32, 1.0)
	add_child(plus_horizontal)
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 22.0
	var hitbox: CollisionShape2D = CollisionShape2D.new()
	hitbox.shape = shape
	add_child(hitbox)
	body_entered.connect(_on_body_entered)


func _circle_points(radius: float, point_count: int) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in range(point_count):
		var angle: float = TAU * float(index) / float(point_count)
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points


func _process(delta: float) -> void:
	position.x -= speed * delta
	_frame_timer += delta
	var pulse: float = 1.0 + sin(_frame_timer * 5.0) * 0.08
	scale = Vector2(pulse, pulse)
	position.y = LANE_Y[clampi(lane_index, 0, 3)]
	if position.x < -100.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _claimed or not body.is_in_group("yuri_player"): 
		return
	var target_game: Node = get_meta("game") as Node
	if target_game == null or not target_game.has_method("heal_yuri"):
		return
	if int(body.get("health")) >= int(body.get("max_health")):
		return
	_claimed = true
	target_game.heal_yuri(heal_amount)
	queue_free()
