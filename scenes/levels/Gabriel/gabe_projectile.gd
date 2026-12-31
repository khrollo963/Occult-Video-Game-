extends Area2D

@export var speed: float = 560.0
@export var homing_turn_rate: float = 8.0
const PHOENIX_TEXTURE: Texture2D = preload("res://assets/obstacles/Gabe_Phoenix_Projectiles.png")
const SHOT_TEXTURE: Texture2D = preload("res://assets/obstacles/Gabe_projectile.png")
const BLACK_KEY: Shader = preload("res://assets/characters/mike_black_key.gdshader")
const PHOENIX_FRAME_RECTS: Array[Rect2] = [
	Rect2(0, 96, 96, 96), Rect2(96, 96, 96, 96), Rect2(192, 96, 96, 96),
	Rect2(288, 96, 96, 96), Rect2(384, 96, 96, 96), Rect2(480, 96, 96, 96),
	Rect2(0, 192, 96, 96), Rect2(96, 192, 96, 96), Rect2(192, 192, 96, 96),
	Rect2(288, 192, 96, 96), Rect2(384, 192, 96, 96), Rect2(480, 192, 96, 96),
]
const SHOT_FRAME_RECTS: Array[Rect2] = [
	Rect2(0, 0, 96, 96), Rect2(96, 0, 96, 96), Rect2(192, 0, 96, 96),
	Rect2(288, 0, 96, 96), Rect2(384, 0, 96, 96), Rect2(480, 0, 96, 96),
	Rect2(0, 96, 96, 96),
]
var direction: float = 1.0
var homing: bool = false
var damage: int = 1
var phoenix_shot: bool = false
var _velocity: Vector2 = Vector2.ZERO
var _phoenix_sprite: AnimatedSprite2D = null
var _shot_sprite: AnimatedSprite2D = null


func set_phoenix_shot(enabled: bool) -> void:
	phoenix_shot = enabled
	if is_inside_tree():
		_apply_visual()


func _ready() -> void:
	add_to_group("gabe_projectiles")
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	_apply_visual()


func _apply_visual() -> void:
	var orb: CanvasItem = get_node_or_null("Orb") as CanvasItem
	var glow: CanvasItem = get_node_or_null("Glow") as CanvasItem
	if orb != null:
		orb.visible = false
	if glow != null:
		glow.visible = false
	if not phoenix_shot:
		if _phoenix_sprite != null:
			_phoenix_sprite.visible = false
		_ensure_shot_sprite()
		_shot_sprite.visible = true
		_shot_sprite.flip_h = direction < 0.0
		_shot_sprite.play(&"fire")
		return
	if _shot_sprite != null:
		_shot_sprite.visible = false
	if _phoenix_sprite == null:
		_phoenix_sprite = AnimatedSprite2D.new()
		_phoenix_sprite.name = "PhoenixSprite"
		_phoenix_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_phoenix_sprite.sprite_frames = _build_phoenix_frames()
		_phoenix_sprite.scale = Vector2(0.72, 0.72)
		add_child(_phoenix_sprite)
	_phoenix_sprite.visible = true
	_phoenix_sprite.flip_h = direction < 0.0
	_phoenix_sprite.play(&"fire")


func _ensure_shot_sprite() -> void:
	if _shot_sprite != null:
		return
	_shot_sprite = AnimatedSprite2D.new()
	_shot_sprite.name = "ShotSprite"
	_shot_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shot_sprite.sprite_frames = _build_shot_frames()
	_shot_sprite.scale = Vector2(0.78, 0.78)
	var key_material := ShaderMaterial.new()
	key_material.shader = BLACK_KEY
	_shot_sprite.material = key_material
	_shot_sprite.animation_finished.connect(_on_shot_animation_finished)
	add_child(_shot_sprite)


func _on_shot_animation_finished() -> void:
	if _shot_sprite != null and _shot_sprite.animation == &"fire":
		_shot_sprite.play(&"fly")


func _build_phoenix_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation(&"fire")
	frames.set_animation_speed(&"fire", 16.0)
	frames.set_animation_loop_mode(&"fire", SpriteFrames.LOOP_LINEAR)
	for frame_rect: Rect2 in PHOENIX_FRAME_RECTS:
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = PHOENIX_TEXTURE
		atlas.region = frame_rect
		frames.add_frame(&"fire", atlas)
	return frames


func _build_shot_frames() -> SpriteFrames:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation(&"fire")
	frames.set_animation_speed(&"fire", 22.0)
	frames.set_animation_loop_mode(&"fire", SpriteFrames.LOOP_NONE)
	for frame_rect: Rect2 in [SHOT_FRAME_RECTS[3], SHOT_FRAME_RECTS[4], SHOT_FRAME_RECTS[5], SHOT_FRAME_RECTS[6]]:
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = SHOT_TEXTURE
		atlas.region = frame_rect
		frames.add_frame(&"fire", atlas)
	frames.add_animation(&"fly")
	frames.set_animation_speed(&"fly", 10.0)
	frames.set_animation_loop_mode(&"fly", SpriteFrames.LOOP_LINEAR)
	for frame_rect: Rect2 in [SHOT_FRAME_RECTS[5], SHOT_FRAME_RECTS[6]]:
		var fly_atlas: AtlasTexture = AtlasTexture.new()
		fly_atlas.atlas = SHOT_TEXTURE
		fly_atlas.region = frame_rect
		frames.add_frame(&"fly", fly_atlas)
	return frames


func _process(delta: float) -> void:
	if _velocity == Vector2.ZERO:
		_velocity = Vector2(direction * speed, 0.0)
	if homing:
		var target: Node2D = _nearest_scorpion_or_demon()
		if target != null:
			var desired: Vector2 = (target.global_position - global_position).normalized() * speed
			_velocity = _velocity.lerp(desired, clampf(homing_turn_rate * delta, 0.0, 1.0)).normalized() * speed
	position += _velocity * delta
	if position.x < -80.0 or position.x > 1360.0 or position.y < -80.0 or position.y > 800.0:
		queue_free()


func _nearest_scorpion_or_demon() -> Node2D:
	if not is_inside_tree():
		return null
	var nearest: Node2D = null
	var nearest_distance: float = INF
	for group_name: String in ["gabe_scorpions", "gabe_demons"]:
		for target: Node in get_tree().get_nodes_in_group(group_name):
			if target is Node2D:
				var distance: float = global_position.distance_squared_to((target as Node2D).global_position)
				if distance < nearest_distance:
					nearest = target as Node2D
					nearest_distance = distance
	return nearest


func _on_body_entered(body: Node2D) -> void:
	_hit_target(body)


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("gabe_demons") or area.is_in_group("gabe_scorpions"):
		_hit_target(area)
	elif area.has_method("destroy_by_projectile"):
		area.destroy_by_projectile()
		queue_free()


func _hit_target(target: Node) -> void:
	if target.is_in_group("gabe_projectiles"):
		return
	var game: Node = get_tree().get_first_node_in_group("gabe_game")
	if (target.is_in_group("gabe_demons") or target.is_in_group("gabe_scorpions")) and target.has_method("take_projectile_hit"): 
		for hit_index: int in range(damage):
			target.take_projectile_hit()
		if game != null and game.has_method("record_shot_hit"):
			game.record_shot_hit()
		queue_free()
	elif target.has_method("destroy_by_projectile"):
		target.destroy_by_projectile()
		if game != null and game.has_method("record_shot_hit"):
			game.record_shot_hit()
		queue_free()
