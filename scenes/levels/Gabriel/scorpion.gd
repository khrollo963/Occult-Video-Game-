extends Area2D

const SCORPION_TEXTURE: Texture2D = preload("res://assets/enemies/scorpion1.png")
const STINGER_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/scorpion_projectile.tscn")
@export var health: int = 5
@export var move_speed: float = 182.28
@export var fire_interval: float = 2.0
@export var projectile_speed: float = 700.0
@onready var sprite: Sprite2D = $Sprite2D

var _frame_time: float = 0.0
var _frame: int = 0
var _game: Node = null
var is_dead: bool = false
var fire_timer: float = 0.25


func _ready() -> void:
	add_to_group("gabe_scorpions")
	body_entered.connect(_on_body_entered)
	_game = get_tree().get_first_node_in_group("gabe_game")
	sprite.texture = SCORPION_TEXTURE
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0.0, 0.0, 96.0, 64.0)
	sprite.scale = Vector2(1.15, 1.15)


func _process(delta: float) -> void:
	if is_dead:
		return
	position.x -= move_speed * delta
	fire_timer -= delta
	if fire_timer <= 0.0:
		shoot_at_gabe()
		fire_timer = fire_interval
	_frame_time += delta
	if _frame_time >= 0.12:
		_frame_time = 0.0
		_frame = (_frame + 1) % 3
		sprite.region_rect = Rect2(float(_frame) * 96.0, 0.0, 96.0, 64.0)
	if position.x < -100.0:
		queue_free()


func shoot_at_gabe() -> void:
	if _game == null:
		return
	var projectile: Area2D = STINGER_SCENE.instantiate() as Area2D
	projectile.global_position = global_position + Vector2(-22.0, -20.0)
	projectile.set("direction", Vector2.LEFT)
	projectile.speed = projectile_speed
	_game.add_child(projectile)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("gabe_player") and body.has_method("take_damage"):
		body.take_damage(1)


func take_projectile_hit() -> void:
	if is_dead:
		return
	health -= 1
	if health <= 0:
		die()


func die() -> void:
	is_dead = true
	set_process(false)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	var shape: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape != null:
		shape.set_deferred("disabled", true)
	if _game != null and _game.has_method("award_scorpion_kill"):
		_game.award_scorpion_kill()
	if _game != null and _game.has_method("spawn_phoenix_pickup"):
		_game.spawn_phoenix_pickup(global_position)
	queue_free()
