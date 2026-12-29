extends Area2D

const SPEED: float = 620.0
const LIFETIME: float = 1.4
const PROJECTILE_TEXTURE: Texture2D = preload("res://assets/obstacles/Mike_projectile.png")
const FRAME_RECTS: Array[Rect2] = [
	Rect2(0, 96, 96, 96), Rect2(96, 96, 96, 96), Rect2(192, 96, 96, 96),
	Rect2(288, 96, 96, 96), Rect2(384, 96, 96, 96), Rect2(480, 96, 96, 96),
	Rect2(0, 192, 96, 96), Rect2(96, 192, 96, 96), Rect2(192, 192, 96, 96),
	Rect2(288, 192, 96, 96), Rect2(384, 192, 96, 96), Rect2(480, 192, 96, 96),
]

var direction: float = 1.0
var _age: float = 0.0
var _hit_targets: Array[int] = []
var _sprite: AnimatedSprite2D = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	add_to_group("mike_projectiles")
	var old_sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
	if old_sprite != null:
		old_sprite.visible = false
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "MikeShotSprite"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.sprite_frames = _build_frames()
	_sprite.scale = Vector2(0.78, 0.62)
	_sprite.flip_h = direction < 0.0
	_sprite.play(&"shot")
	add_child(_sprite)


func _build_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation(&"shot")
	frames.set_animation_speed(&"shot", 16.0)
	frames.set_animation_loop_mode(&"shot", SpriteFrames.LOOP_LINEAR)
	for frame_rect: Rect2 in FRAME_RECTS:
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = PROJECTILE_TEXTURE
		atlas.region = frame_rect
		frames.add_frame(&"shot", atlas)
	return frames


func _physics_process(delta: float) -> void:
	_age += delta
	position.x += direction * SPEED * delta
	if _sprite != null:
		_sprite.flip_h = direction < 0.0
	if _age >= LIFETIME:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("take_damage"):
		return
	var target_id: int = body.get_instance_id()
	if target_id in _hit_targets:
		return
	_hit_targets.append(target_id)
	body.take_damage(1)
	var score_manager: Node = get_node_or_null("/root/ScoreManager")
	if score_manager != null:
		score_manager.add_mike_ranged_hit()
