extends Area2D

const HEART_TEXTURE: Texture2D = preload("res://assets/obstacles/heart.png")

@export var speed: float = 200.0
@onready var sprite: Sprite2D = $Sprite2D
var _keyed_heart_texture: ImageTexture


func _ready() -> void:
	add_to_group("gabe_heart_pickups")
	_keyed_heart_texture = _make_black_transparent(HEART_TEXTURE)
	if sprite != null:
		sprite.texture = _keyed_heart_texture


func _process(delta: float) -> void:
	position.x -= speed * delta
	if position.x < -300.0:
		queue_free()


func _make_black_transparent(source: Texture2D) -> Texture2D:
	var image: Image = source.get_image()
	if image == null or image.is_empty():
		return source
	image.convert(Image.FORMAT_RGBA8)
	for y: int in range(image.get_height()):
		for x: int in range(image.get_width()):
			var color: Color = image.get_pixel(x, y)
			if color.r < 0.08 and color.g < 0.08 and color.b < 0.08:
				color.a = 0.0
				image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("heal"):
		var game: Node = get_tree().get_first_node_in_group("gabe_game")
		if game != null and game.has_method("record_heart_collected"):
			game.record_heart_collected()
		body.heal(1)
		queue_free()
