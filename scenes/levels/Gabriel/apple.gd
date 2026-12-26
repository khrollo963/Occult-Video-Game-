extends Area2D

const APPLE_TEXTURES: Dictionary = {
	"green": preload("res://assets/obstacles/green_apple.png"),
	"red": preload("res://assets/obstacles/red_apple.png"),
	"yellow": preload("res://assets/obstacles/yellow_apple.png"),
}
const APPLE_VALUES: Dictionary = {"green": 10, "red": 20, "yellow": 30}

@export var speed := 200.0
var apple_type: String = "green"
var point_value: int = 10
var _resolved: bool = false
@onready var sprite: Sprite2D = $Sprite2D


func setup(type_name: String) -> void:
	apple_type = type_name
	point_value = int(APPLE_VALUES.get(type_name, 10))
	var texture: Texture2D = APPLE_TEXTURES.get(type_name, APPLE_TEXTURES["green"])
	if sprite != null:
		sprite.texture = texture
	var light: PointLight2D = get_node_or_null("PickupLight") as PointLight2D
	if light != null:
		light.color = Color(0.4, 1.0, 0.35) if type_name == "green" else (Color(1.0, 0.25, 0.2) if type_name == "red" else Color(1.0, 0.85, 0.2))


func _ready() -> void:
	if OS.has_feature("web"):
		var light := get_node_or_null("PickupLight") as PointLight2D
		if light:
			light.visible = false


func _process(delta: float) -> void:
	position.x -= speed * delta

	if position.x < -300 and not _resolved:
		_resolved = true
		var game: Node = get_tree().get_first_node_in_group("gabe_game")
		if game != null and game.has_method("record_apple_missed"):
			game.record_apple_missed()
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("eat_apple") and not _resolved:
		_resolved = true
		body.eat_apple(point_value)
		queue_free()
