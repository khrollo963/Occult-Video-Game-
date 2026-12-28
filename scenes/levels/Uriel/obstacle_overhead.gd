extends Area2D

@export var speed := 400.0
const LANE_BASELINE_Y: Array[float] = [340.0, 446.0, 552.0, 658.0]

var _game: Node = null
var _speed_multiplier: float = 1.0


func set_game(game: Node) -> void:
	_game = game


func set_runner_speed(runner_speed: float) -> void:
	_speed_multiplier = runner_speed / 320.0
	speed = 400.0 * _speed_multiplier


func _ready() -> void:
	var lane_index: int = clampi(int(get_meta("lane", 1)), 0, 3)
	z_index = lane_index
	var visual: ColorRect = get_node_or_null("Visual") as ColorRect
	if visual != null:
		visual.color = Color(1.0, 0.55, 0.06, 1.0)
		visual.modulate = Color.WHITE
		visual.position = Vector2(-27.0, -7.0)
		visual.size = Vector2(54.0, 14.0)
	var hitbox: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if hitbox != null and hitbox.shape is RectangleShape2D:
		(hitbox.shape as RectangleShape2D).size = Vector2(54.0, 16.0)
	monitoring = true
	add_to_group("yuri_overhead_obstacles")


func _process(delta: float) -> void:
	position.x -= speed * delta
	var lane_index: int = clampi(int(get_meta("lane", 1)), 0, 3)
	position.y = [LANE_BASELINE_Y[0] - 16.0, LANE_BASELINE_Y[1] - 16.0, LANE_BASELINE_Y[2] - 16.0, LANE_BASELINE_Y[3] - 16.0][lane_index]
	if position.x < -120.0:
		queue_free()
		return
	if _game != null:
		var player: Node2D = _game.get_node_or_null("Yuri") as Node2D
		if player != null and player.global_position.x - 70.0 > global_position.x and not player.is_dead:
			_mark_dodged(player)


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
