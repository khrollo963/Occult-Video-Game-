extends Area2D

@export var speed := 400.0
const LANE_BASELINE_Y: Array[float] = [340.0, 446.0, 552.0, 658.0]
const BEAM_LIFT: float = 38.0
const BEAM_HEIGHT: float = 30.0
const BLACK_KEY: Shader = preload("res://assets/characters/mike_black_key.gdshader")
const LANE_TOP_Y: Array[float] = [296.0, 402.0, 508.0, 614.0]
const LANE_BOTTOM_Y: Array[float] = [402.0, 508.0, 614.0, 720.0]
const DUCK_TEXTURE: Texture2D = preload("res://assets/obstacles/Yuri_duck_obstacle.png")
const DODGE_POINTS: int = 200
const DUCK_FRAME_RECTS: Array[Rect2] = [
	Rect2(0, 96, 96, 96), Rect2(96, 96, 96, 96), Rect2(192, 96, 96, 96),
	Rect2(288, 96, 96, 96), Rect2(384, 96, 96, 96), Rect2(480, 96, 96, 96),
	Rect2(0, 192, 96, 96), Rect2(96, 192, 96, 96), Rect2(192, 192, 96, 96),
	Rect2(288, 192, 96, 96), Rect2(384, 192, 96, 96), Rect2(480, 192, 96, 96),
]

var _game: Node = null
var _speed_multiplier: float = 1.0
var _sprite: AnimatedSprite2D = null


func set_game(game: Node) -> void:
	_game = game


func set_runner_speed(runner_speed: float) -> void:
	_speed_multiplier = runner_speed / 320.0
	speed = 400.0 * _speed_multiplier


func _ready() -> void:
	var lane_index: int = clampi(int(get_meta("lane", 1)), 0, 3)
	z_index = lane_index + 2
	position.y = _beam_y_for_lane(lane_index)
	set_meta("dodge_points", DODGE_POINTS)
	var visual: ColorRect = get_node_or_null("Visual") as ColorRect
	if visual != null:
		visual.visible = false
	var backing := ColorRect.new()
	backing.name = "BeamBacking"
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backing.position = Vector2(-62.0, -BEAM_HEIGHT * 0.5 - 3.0)
	backing.size = Vector2(124.0, BEAM_HEIGHT + 6.0)
	backing.color = Color(0.05, 0.08, 0.18, 0.94)
	add_child(backing)
	var rim := ColorRect.new()
	rim.name = "BeamRim"
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rim.position = Vector2(-58.0, -BEAM_HEIGHT * 0.5)
	rim.size = Vector2(116.0, BEAM_HEIGHT)
	rim.color = Color(0.35, 0.95, 1.0, 0.88)
	add_child(rim)
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "DuckSprite"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.sprite_frames = _build_duck_frames()
	_sprite.scale = Vector2(1.42, 0.78)
	_sprite.position = Vector2(0.0, 0.0)
	_sprite.modulate = Color(1.25, 1.18, 0.72, 1.0)
	var key_material := ShaderMaterial.new()
	key_material.shader = BLACK_KEY
	_sprite.material = key_material
	_sprite.play(&"beam")
	add_child(_sprite)
	var hitbox: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if hitbox != null and hitbox.shape is RectangleShape2D:
		var unique_shape: RectangleShape2D = (hitbox.shape as RectangleShape2D).duplicate() as RectangleShape2D
		unique_shape.size = Vector2(96.0, BEAM_HEIGHT)
		hitbox.shape = unique_shape
	monitoring = true
	add_to_group("yuri_overhead_obstacles")


func _build_duck_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation(&"beam")
	frames.set_animation_speed(&"beam", 12.0)
	frames.set_animation_loop_mode(&"beam", SpriteFrames.LOOP_LINEAR)
	for frame_rect: Rect2 in DUCK_FRAME_RECTS:
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = DUCK_TEXTURE
		atlas.region = frame_rect
		frames.add_frame(&"beam", atlas)
	return frames


func _beam_y_for_lane(lane_index: int) -> float:
	var raw_y: float = LANE_BASELINE_Y[lane_index] - BEAM_LIFT
	return clampf(raw_y, LANE_TOP_Y[lane_index] + 6.0, LANE_BOTTOM_Y[lane_index] - 36.0)


func _process(delta: float) -> void:
	position.x -= speed * delta
	var lane_index: int = clampi(int(get_meta("lane", 1)), 0, 3)
	position.y = _beam_y_for_lane(lane_index)
	if position.x < -120.0:
		queue_free()
		return
	if _game != null:
		var player: Node2D = _game.get_node_or_null("Yuri") as Node2D
		if player != null and player.global_position.x - 70.0 > global_position.x and not player.is_dead:
			if int(player.get("lane_index")) == lane_index and bool(player.get("is_ducking")):
				_mark_dodged(player)


func _mark_dodged(_player: Node2D) -> void:
	if bool(get_meta("dodged", false)):
		return
	set_meta("dodged", true)
	if _game != null and _game.has_method("register_obstacle_dodged"):
		_game.register_obstacle_dodged(global_position, DODGE_POINTS)


func _on_body_entered(body: Node2D) -> void:
	if bool(get_meta("dodged", false)):
		return
	if int(body.get("lane_index")) != clampi(int(get_meta("lane", 1)), 0, 3):
		return
	if _game and _game.has_method("register_hit"):
		_game.register_hit()
	elif body.has_method("take_damage"):
		body.take_damage(1)
	queue_free()
