class_name YuriSaltToken
extends Area2D

@export var speed: float = 400.0
var game: Node
var collected: bool = false


func setup(owner_game: Node, runner_speed: float) -> void:
	game = owner_game
	speed = runner_speed


func _ready() -> void:
	add_to_group("yuri_tokens")
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	position.x -= speed * delta
	if position.x < -100.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if collected or game == null:
		return
	var player: Node2D = game.get_node_or_null("Yuri") as Node2D
	if body != player:
		return
	collected = true
	game.collect_salt_token()
	queue_free()
