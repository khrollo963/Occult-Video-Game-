extends Area2D

const HEART_TEXTURE: Texture2D = preload("res://assets/obstacles/heart.png")
const BLACK_KEY: Shader = preload("res://assets/characters/mike_black_key.gdshader")

var _claimed: bool = false
var _bob_time: float = 0.0
var _sprite: Sprite2D


func _ready() -> void:
	add_to_group("mike_hearts")
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	z_index = 5
	_sprite = Sprite2D.new()
	_sprite.name = "HeartSprite"
	_sprite.texture = HEART_TEXTURE
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2(0.48, 0.48)
	var material := ShaderMaterial.new()
	material.shader = BLACK_KEY
	_sprite.material = material
	add_child(_sprite)
	var shape := CircleShape2D.new()
	shape.radius = 16.0
	var hitbox := CollisionShape2D.new()
	hitbox.shape = shape
	add_child(hitbox)
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_bob_time += delta
	if _sprite != null:
		_sprite.position.y = sin(_bob_time * 4.0) * 4.0


func collect(body: Node2D) -> void:
	if _claimed or body == null or not body.has_method("heal"):
		return
	_claimed = true
	body.heal(1)
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	collect(body)
