extends Area2D

const POWERUP_TEXTURE: Texture2D = preload("res://assets/platforms/Mike_Collectibles/Mike_powerup.png")
const PICKUP_RADIUS: float = 22.0
const SPRITE_SCALE: Vector2 = Vector2(0.18, 0.18)

var _sprite: Sprite2D
var _collected: bool = false
var _bob_time: float = 0.0
var _rest_position: Vector2 = Vector2.ZERO
var _rest_ready: bool = false
var _launching: bool = false
var _launch_from: Vector2 = Vector2.ZERO
var _launch_time: float = 0.0
const LAUNCH_DURATION: float = 0.28
const FRAME_TOP: float = 46.0


func _ready() -> void:
	add_to_group("justice_powerup")
	collision_layer = 0
	collision_mask = 1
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
	_sprite.name = "JusticeSprite"
	_sprite.texture = POWERUP_TEXTURE
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = SPRITE_SCALE
	add_child(_sprite)
	body_entered.connect(_on_body_entered)


func launch_from_block(block_position: Vector2) -> void:
	_launch_from = block_position + Vector2(0.0, -8.0)
	_rest_position = global_position
	_rest_position.y = maxf(_rest_position.y, FRAME_TOP)
	_rest_ready = true
	_launching = true
	_launch_time = 0.0
	global_position = _launch_from


func _physics_process(delta: float) -> void:
	if not _rest_ready:
		_rest_position = global_position
		_rest_position.y = maxf(_rest_position.y, FRAME_TOP)
		_rest_ready = true
	if _launching:
		_launch_time += delta
		var t: float = clampf(_launch_time / LAUNCH_DURATION, 0.0, 1.0)
		var eased: float = 1.0 - pow(1.0 - t, 2.0)
		global_position = _launch_from.lerp(_rest_position, eased)
		if t >= 1.0:
			_launching = false
		return
	_bob_time += delta
	global_position = _rest_position + Vector2(0.0, sin(_bob_time * 4.0) * 3.0)
	global_position.y = maxf(global_position.y, FRAME_TOP)


func collect(body: Node2D) -> void:
	if _collected or body == null or not body.has_method("activate_justice_mode"):
		return
	_collected = true
	body.activate_justice_mode()
	var score_manager: Node = get_node_or_null("/root/ScoreManager")
	if score_manager != null and score_manager.has_method("add_mike_justice_powerup"):
		score_manager.add_mike_justice_powerup()
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	collect(body)
