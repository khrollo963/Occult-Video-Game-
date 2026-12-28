extends Area2D

@export var speed := 400.0
const LANE_BASELINE_Y: Array[float] = [340.0, 446.0, 552.0, 658.0]

@onready var visual: ColorRect = get_node_or_null("ColorRect") as ColorRect
var _game: Node = null
var _speed_multiplier: float = 1.0
var _assigned_lane: int = 1
var _lane_baseline_y: float = 453.0


func set_game(game: Node) -> void:
	_game = game


func set_runner_speed(runner_speed: float) -> void:
	_speed_multiplier = runner_speed / 320.0
	speed = 400.0 * _speed_multiplier


func _ready() -> void:
	monitoring = true
	_assigned_lane = clampi(int(get_meta("lane", 1)), 0, 3)
	_lane_baseline_y = LANE_BASELINE_Y[_assigned_lane]
	position.y = _lane_baseline_y
	add_to_group("yuri_obstacles")
	if visual != null:
		var obstacle_scale: float = [0.62, 0.76, 0.9, 1.0][_assigned_lane]
		visual.color = Color(0.92, 0.18, 0.1, 1.0)
		visual.modulate = Color.WHITE
		visual.position = Vector2(-8.0 * obstacle_scale, -10.0 * obstacle_scale)
		visual.size = Vector2(16.0 * obstacle_scale, 28.0 * obstacle_scale)
		visual.z_index = _assigned_lane
	var hitbox: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if hitbox != null and hitbox.shape is RectangleShape2D:
		var hitbox_scale: float = [0.62, 0.76, 0.9, 1.0][_assigned_lane]
		(hitbox.shape as RectangleShape2D).size = Vector2(18.0 * hitbox_scale, 30.0 * hitbox_scale)
		hitbox.position = Vector2(0.0, 5.0 * hitbox_scale)


func _process(delta: float) -> void:
	position.x -= speed * delta
	position.y = _lane_baseline_y
	var runner: Node2D = _game.get_node_or_null("Yuri") as Node2D if _game != null else null
	if runner != null and runner.global_position.x - 70.0 > global_position.x and not runner.is_dead:
		if int(runner.get("lane_index")) == int(get_meta("lane", 1)):
			_mark_dodged(runner)
	if position.x < -120.0:
		queue_free()


func _mark_dodged(_player: Node2D) -> void:
	if bool(get_meta("dodged", false)):
		return
	set_meta("dodged", true)
	if _game != null and _game.has_method("register_obstacle_dodged"):
		_game.register_obstacle_dodged(global_position)


func _on_body_entered(body: Node2D) -> void:
	if _game and _game.has_method("register_hit"):
		_game.register_hit()
	elif body.has_method("take_damage"):
		body.take_damage(1)
	queue_free()
