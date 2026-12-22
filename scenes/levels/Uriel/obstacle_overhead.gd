extends Area2D

@export var speed := 400.0

var _game: Node = null
var _speed_multiplier: float = 1.0


func set_game(game: Node) -> void:
	_game = game


func set_runner_speed(runner_speed: float) -> void:
	_speed_multiplier = runner_speed / 320.0
	speed = 400.0 * _speed_multiplier


func _ready() -> void:
	monitoring = true
	add_to_group("yuri_overhead_obstacles")


func _process(delta: float) -> void:
	position.x -= speed * delta
	if position.x < -120.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _game and _game.has_method("register_hit"):
		_game.register_hit()
	elif body.has_method("take_damage"):
		body.take_damage(1)
	queue_free()
