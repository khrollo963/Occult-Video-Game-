extends Area2D

@export var speed := 400.0
const LANE_BASELINE_Y: Array[float] = [372.0, 478.0, 584.0, 690.0]
const LANE_FLOOR_Y: Array[float] = [384.0, 490.0, 596.0, 702.0]
const GROUND_TEXTURE: Texture2D = preload("res://assets/obstacles/Yuri_ground_obstacle.png")
const DODGE_POINTS: int = 150

@onready var visual: ColorRect = get_node_or_null("ColorRect") as ColorRect
var _game: Node = null
var _speed_multiplier: float = 1.0
var _assigned_lane: int = 1
var _lane_baseline_y: float = 478.0
var _sprite: Sprite2D = null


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
	set_meta("dodge_points", DODGE_POINTS)
	var obstacle_scale: float = [0.62, 0.76, 0.9, 1.0][_assigned_lane]
	if visual != null:
		visual.visible = false
	_sprite = Sprite2D.new()
	_sprite.name = "GroundSprite"
	_sprite.texture = GROUND_TEXTURE
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2(0.30 * obstacle_scale, 0.20 * obstacle_scale)
	var sprite_height: float = 142.0 * _sprite.scale.y
	_sprite.position = Vector2(0.0, LANE_FLOOR_Y[_assigned_lane] - _lane_baseline_y - sprite_height * 0.5)
	_sprite.z_index = _assigned_lane
	add_child(_sprite)
	var hitbox: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if hitbox != null and hitbox.shape is RectangleShape2D:
		var unique_shape: RectangleShape2D = (hitbox.shape as RectangleShape2D).duplicate() as RectangleShape2D
		unique_shape.size = Vector2(86.0 * obstacle_scale, 16.0 * obstacle_scale)
		hitbox.shape = unique_shape
		hitbox.position = Vector2(0.0, 2.0)


func _process(delta: float) -> void:
	position.x -= speed * delta
	position.y = _lane_baseline_y
	var runner: Node2D = _game.get_node_or_null("Yuri") as Node2D if _game != null else null
	if runner != null and runner.global_position.x - 70.0 > global_position.x and not runner.is_dead:
		if int(runner.get("lane_index")) == int(get_meta("lane", 1)) and float(runner.get("_jump_offset")) > 0.0:
			_mark_dodged(runner)
	if position.x < -120.0:
		queue_free()


func _mark_dodged(_player: Node2D) -> void:
	if bool(get_meta("dodged", false)):
		return
	set_meta("dodged", true)
	if _game != null and _game.has_method("register_obstacle_dodged"):
		_game.register_obstacle_dodged(global_position, DODGE_POINTS)


func _on_body_entered(body: Node2D) -> void:
	if bool(get_meta("dodged", false)):
		return
	if _game and _game.has_method("register_hit"):
		_game.register_hit()
	elif body.has_method("take_damage"):
		body.take_damage(1)
	queue_free()
