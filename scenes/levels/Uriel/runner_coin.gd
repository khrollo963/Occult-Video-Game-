class_name YuriRunnerCoin
extends Area2D

const COIN_TEXTURE: Texture2D = preload("res://assets/obstacles/coins.png")
const COIN_VALUE: Array[int] = [10, 25, 50]
const FRAME_X: Array[int] = [0, 128, 256]
const LANE_Y: Array[float] = [375.0, 445.0, 515.0, 585.0]
const LANE_COUNT: int = 4

@export var tier: int = 0
@export var lane_index: int = 1
@export var speed: float = 320.0
var game: Node
var collected: bool = false
var _sprite: Sprite2D
var _frame_timer: float = 0.0
var _frame_index: int = 0


func setup(owner_game: Node, runner_speed: float, coin_tier: int, coin_lane: int = 1) -> void:
	game = owner_game
	speed = runner_speed
	tier = clampi(coin_tier, 0, 2)
	lane_index = clampi(coin_lane, 0, LANE_COUNT - 1)
	position.y = LANE_Y[lane_index]


func _ready() -> void:
	add_to_group("yuri_tokens")
	_sprite = Sprite2D.new()
	_sprite.texture = COIN_TEXTURE
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(FRAME_X[tier], 48.0, 16.0, 16.0)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2(3.0, 3.0)
	add_child(_sprite)
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = 20.0
	var hitbox: CollisionShape2D = CollisionShape2D.new()
	hitbox.shape = shape
	add_child(hitbox)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	position.x -= speed * delta
	_frame_timer += delta
	if _frame_timer >= 0.12:
		_frame_timer = 0.0
		_frame_index = (_frame_index + 1) % 8
		var visible_frame: int = _frame_index if _frame_index <= 4 else 8 - _frame_index
		_sprite.region_rect.position.x = float(FRAME_X[tier] + visible_frame * 16)
	if position.x < -100.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if collected or game == null or body != game.get("yuri"):
		return
	var player_lane: int = int(body.get("lane_index"))
	if player_lane != lane_index:
		return
	collected = true
	game.collect_coin(tier, COIN_VALUE[tier])
	queue_free()
