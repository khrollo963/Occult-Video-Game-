extends Area2D

const STAR_TEXTURE: Texture2D = preload("res://assets/obstacles/Star.png")
const FRAME_SIZE: int = 32
const FRAME_COUNT: int = 13
const LANE_Y: Array[float] = [340.0, 446.0, 552.0, 658.0]
const LANE_COUNT: int = 4

@export var speed: float = 320.0
var lane_index: int = 1
var game: Node
var _claimed: bool = false
var _sprite: AnimatedSprite2D


func setup(owner_game: Node, runner_speed: float, star_lane: int) -> void:
	game = owner_game
	speed = runner_speed
	lane_index = clampi(star_lane, 0, LANE_COUNT - 1)
	position.y = LANE_Y[lane_index]


func _ready() -> void:
	add_to_group("yuri_gold_rush_stars")
	collision_layer = 4
	collision_mask = 2
	monitoring = true
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "StarSprite"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.sprite_frames = _build_frames()
	_sprite.scale = Vector2(1.7, 1.7)
	_sprite.play(&"spin")
	add_child(_sprite)
	var shape := CircleShape2D.new()
	shape.radius = 24.0
	var hitbox := CollisionShape2D.new()
	hitbox.shape = shape
	add_child(hitbox)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	position.x -= speed * delta
	position.y = LANE_Y[clampi(lane_index, 0, LANE_COUNT - 1)]
	if position.x < -100.0:
		queue_free()


func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.add_animation(&"spin")
	frames.set_animation_speed(&"spin", 14.0)
	frames.set_animation_loop(&"spin", true)
	for frame_index: int in range(FRAME_COUNT):
		var atlas := AtlasTexture.new()
		atlas.atlas = STAR_TEXTURE
		atlas.region = Rect2(frame_index * FRAME_SIZE, 0, FRAME_SIZE, FRAME_SIZE)
		frames.add_frame(&"spin", atlas)
	return frames


func _on_body_entered(body: Node2D) -> void:
	if _claimed or game == null or body != game.get("yuri"):
		return
	if int(body.get("lane_index")) != lane_index:
		return
	_claimed = true
	if game.has_method("activate_gold_rush"):
		game.activate_gold_rush()
	queue_free()
