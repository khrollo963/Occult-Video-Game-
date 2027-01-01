extends Area2D

const COLLECTION_TEXTURE: Texture2D = preload("res://assets/platforms/Mike_Collectibles/Mike_Collection.png")
const CELL_SIZE: int = 32
const COLUMNS: int = 6
const SWORD_COUNT: int = 30
const PICKUP_RADIUS: float = 20.0
const SPRITE_SCALE: Vector2 = Vector2(1.35, 1.35)

var sword_index: int = 0
var _sprite: Sprite2D
var _collected: bool = false
var _bob_time: float = 0.0
var _rest_position: Vector2 = Vector2.ZERO
var _rest_ready: bool = false
var _launching: bool = false
var _launch_from: Vector2 = Vector2.ZERO
var _launch_time: float = 0.0


func _ready() -> void:
	add_to_group("mike_collectibles")
	collision_layer = 0
	collision_mask = 2
	monitoring = false
	z_index = 6
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = PICKUP_RADIUS
	collision.shape = shape
	collision.disabled = true
	add_child(collision)
	collision.set_deferred("disabled", false)
	set_deferred("monitoring", true)
	_sprite = Sprite2D.new()
	_sprite.name = "CollectibleSprite"
	_sprite.texture = _atlas_for_sword(sword_index)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = SPRITE_SCALE
	add_child(_sprite)
	body_entered.connect(_on_body_entered)


func setup(index: int) -> void:
	sword_index = clampi(index, 0, SWORD_COUNT - 1)
	if _sprite != null:
		_sprite.texture = _atlas_for_sword(sword_index)


func launch_from_block(block_position: Vector2) -> void:
	_launch_from = block_position + Vector2(0.0, -8.0)
	_rest_position = global_position
	_rest_position.y = maxf(_rest_position.y, 46.0)
	_rest_ready = true
	_launching = true
	_launch_time = 0.0
	global_position = _launch_from


func _physics_process(delta: float) -> void:
	if not _rest_ready:
		_rest_position = global_position
		_rest_position.y = maxf(_rest_position.y, 46.0)
		_rest_ready = true
	if _launching:
		_launch_time += delta
		var t: float = clampf(_launch_time / 0.28, 0.0, 1.0)
		var eased: float = 1.0 - pow(1.0 - t, 2.0)
		global_position = _launch_from.lerp(_rest_position, eased)
		if t >= 1.0:
			_launching = false
		return
	_bob_time += delta
	global_position = _rest_position + Vector2(0.0, sin(_bob_time * 4.2) * 3.0)
	global_position.y = maxf(global_position.y, 46.0)


func collect(body: Node2D) -> void:
	if _collected or body == null or not body.is_in_group("mike_player"):
		return
	_collected = true
	var game_manager: Node = get_node_or_null("/root/GameManager")
	if game_manager != null and game_manager.has_method("mark_mike_sword"):
		game_manager.mark_mike_sword(sword_index)
	var score_manager: Node = get_node_or_null("/root/ScoreManager")
	if score_manager != null and score_manager.has_method("add_mike_collectible"):
		score_manager.add_mike_collectible()
	var audio_manager: Node = get_node_or_null("/root/AudioManager")
	if audio_manager != null:
		audio_manager.play_sfx("pickup")
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	collect(body)


func _atlas_for_sword(index: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = COLLECTION_TEXTURE
	var clamped: int = clampi(index, 0, SWORD_COUNT - 1)
	var column: int = clamped % COLUMNS
	var row: int = int(clamped / COLUMNS)
	atlas.region = Rect2(column * CELL_SIZE, row * CELL_SIZE, CELL_SIZE, CELL_SIZE)
	return atlas
