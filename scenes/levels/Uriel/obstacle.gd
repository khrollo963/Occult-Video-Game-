extends Area2D

@export var speed := 400.0

@onready var visual: ColorRect = get_node_or_null("ColorRect") as ColorRect
var _game: Node = null
var _speed_multiplier: float = 1.0


func set_game(game: Node) -> void:
	_game = game


func set_runner_speed(runner_speed: float) -> void:
	_speed_multiplier = runner_speed / 320.0
	speed = 400.0 * _speed_multiplier


func _ready() -> void:
	monitoring = true
	add_to_group("yuri_obstacles")
	if visual != null:
		visual.color = Color(0.92, 0.18, 0.1, 1.0)
		visual.modulate = Color.WHITE


func _process(delta: float) -> void:
	position.x -= speed * delta
	var player: Node2D = _game.get_node_or_null("Yuri") as Node2D if _game != null else null
	if player != null and player.global_position.x - 70.0 > global_position.x and not player.is_dead:
		if int(player.get("lane_index")) == int(get_meta("lane", 1)) or bool(get_meta("lane_block", false)):
			_mark_dodged(player)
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
