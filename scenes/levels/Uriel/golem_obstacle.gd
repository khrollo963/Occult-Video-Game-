extends Area2D

@export var speed := 280.0
const LANE_BASELINE_Y: Array[float] = [340.0, 446.0, 552.0, 658.0]
const GOLEM_TEXTURE: Texture2D = preload("res://assets/obstacles/Yuri_Golem_Obstacle.png")
const BREAK_POINTS: int = 441
const WALK_RECTS: Array[Rect2] = [
	Rect2(84, 105, 353, 340), Rect2(493, 88, 355, 362),
	Rect2(927, 88, 341, 357), Rect2(1354, 88, 356, 358),
]
const BREAK_RECTS: Array[Rect2] = [
	Rect2(19, 547, 230, 252), Rect2(263, 566, 209, 238),
	Rect2(486, 588, 225, 212), Rect2(716, 629, 219, 181),
	Rect2(943, 615, 213, 198), Rect2(1156, 625, 215, 194),
	Rect2(1371, 676, 221, 145), Rect2(1602, 722, 166, 98),
]

var _game: Node = null
var _speed_multiplier: float = 1.0
var _assigned_lane: int = 1
var _lane_baseline_y: float = 453.0
var _sprite: AnimatedSprite2D = null
var _broken: bool = false


func set_game(game: Node) -> void:
	_game = game


func set_runner_speed(runner_speed: float) -> void:
	_speed_multiplier = runner_speed / 320.0
	speed = 280.0 * _speed_multiplier


func _ready() -> void:
	monitoring = true
	_assigned_lane = clampi(int(get_meta("lane", 1)), 0, 3)
	_lane_baseline_y = LANE_BASELINE_Y[_assigned_lane]
	position.y = _lane_baseline_y
	z_index = _assigned_lane + 1
	add_to_group("yuri_golems")
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "GolemSprite"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.sprite_frames = _build_frames()
	var lane_scale: float = [0.20, 0.23, 0.26, 0.29][_assigned_lane]
	_sprite.scale = Vector2(lane_scale, lane_scale)
	_sprite.position = Vector2(0.0, -42.0 * lane_scale / 0.23)
	_sprite.play(&"walk")
	add_child(_sprite)
	var hitbox: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(74.0 * lane_scale / 0.23, 118.0 * lane_scale / 0.23)
	hitbox.shape = shape
	hitbox.position = Vector2(0.0, -48.0)
	add_child(hitbox)
	body_entered.connect(_on_body_entered)


func _build_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation(&"walk")
	frames.set_animation_speed(&"walk", 8.0)
	frames.set_animation_loop_mode(&"walk", SpriteFrames.LOOP_LINEAR)
	for frame_rect: Rect2 in WALK_RECTS:
		frames.add_frame(&"walk", _atlas(frame_rect))
	frames.add_animation(&"break")
	frames.set_animation_speed(&"break", 14.0)
	frames.set_animation_loop_mode(&"break", SpriteFrames.LOOP_NONE)
	for frame_rect: Rect2 in BREAK_RECTS:
		frames.add_frame(&"break", _atlas(frame_rect))
	return frames


func _atlas(frame_rect: Rect2) -> AtlasTexture:
	var atlas: AtlasTexture = AtlasTexture.new()
	atlas.atlas = GOLEM_TEXTURE
	atlas.region = frame_rect
	return atlas


func _process(delta: float) -> void:
	if _broken:
		return
	position.x -= speed * delta
	position.y = _lane_baseline_y
	if position.x < -160.0:
		queue_free()


func break_apart() -> void:
	if _broken:
		return
	_broken = true
	monitoring = false
	set_meta("dodged", true)
	if _sprite != null:
		_sprite.play(&"break")
	if _game != null and _game.has_method("register_golem_broken"):
		_game.register_golem_broken(global_position)
	await get_tree().create_timer(0.62).timeout
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _broken:
		return
	if body.get("is_dead") == true:
		return
	var charging: bool = float(body.get("_charge_speed_time")) > 0.0
	if charging:
		break_apart()
		return
	if _game and _game.has_method("register_hit"):
		_game.register_hit()
	elif body.has_method("take_damage"):
		body.take_damage(1)
