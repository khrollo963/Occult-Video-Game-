extends Area2D

const TOKEN_TEXTURE: Texture2D = preload("res://assets/obstacles/Paroketh_tokens.png")
const CELL := 32
## Surprise values in steps of 90: the plain shard is cheap, the dark crystal is the prize.
const TOKEN_VALUES: Array[int] = [180, 450, 270, 630, 360, 90, 540, 720]
const TOKEN_NAMES: Array[String] = [
	"Cyan Shard",
	"Ruby Relic",
	"Teal Relic",
	"Magenta Crystal",
	"Rose Shard",
	"Pale Shard",
	"Viridian Needle",
	"Umbral Crystal",
]

var token_index := 0
var coin_value := 90
var _collected := false
var _bob := 0.0
var _rest := Vector2.ZERO


func setup(index: int) -> void:
	token_index = clampi(index, 0, TOKEN_VALUES.size() - 1)
	coin_value = TOKEN_VALUES[token_index]
	if is_inside_tree():
		_apply_sprite()


func place_at(at: Vector2) -> void:
	global_position = at
	_rest = at


func _ready() -> void:
	add_to_group("paroketh_tokens")
	collision_layer = 0
	collision_mask = 2
	monitoring = false
	z_index = 6
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 22.0
	collision.shape = shape
	collision.disabled = true
	add_child(collision)
	collision.set_deferred("disabled", false)
	set_deferred("monitoring", true)
	_apply_sprite()
	_rest = global_position
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_bob += delta
	global_position = _rest + Vector2(0.0, sin(_bob * 4.0) * 4.0)


func collect(body: Node2D) -> void:
	if _collected or body == null or not body.is_in_group("mike_player"):
		return
	_collected = true
	var host: Node = _collector_host()
	if host != null:
		host.on_token_collected(coin_value, token_index)
	var audio_manager: Node = get_node_or_null("/root/AudioManager")
	if audio_manager != null:
		audio_manager.play_sfx("pickup")
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	collect(body)


func _collector_host() -> Node:
	var node: Node = self
	while node != null:
		if node.has_method("on_token_collected"):
			return node
		node = node.get_parent()
	return null


func _apply_sprite() -> void:
	var sprite: Sprite2D = get_node_or_null("TokenSprite") as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "TokenSprite"
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.scale = Vector2(1.6, 1.6)
		add_child(sprite)
	var atlas := AtlasTexture.new()
	atlas.atlas = TOKEN_TEXTURE
	var column: int = token_index % 4
	var row: int = int(token_index / 4)
	atlas.region = Rect2(column * CELL, row * CELL, CELL, CELL)
	sprite.texture = atlas
