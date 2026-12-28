extends Area2D

const APPLE_TEXTURES: Dictionary = {
	"green": preload("res://assets/obstacles/green_apple.png"),
	"red": preload("res://assets/obstacles/red_apple.png"),
	"yellow": preload("res://assets/obstacles/yellow_apple.png"),
}
const APPLE_VALUES: Dictionary = {"green": 10, "red": 20, "yellow": 30}

@export var speed: float = 200.0
var apple_type: String = "green"
var point_value: int = 10
var _resolved: bool = false
var is_attracting: bool = false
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
	# Gabe is on layers 1 and 2; watch both to keep pickup sensing aligned with the scene.
	collision_layer = 0
	collision_mask = 3
	monitoring = true
	monitorable = true
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if OS.has_feature("web"):
		var light: PointLight2D = get_node_or_null("PickupLight") as PointLight2D
		if light != null:
			light.visible = false


func _process(delta: float) -> void:
	var gabe: Node2D = _find_gabe()
	if gabe != null and float(gabe.get("attract_remaining")) > 0.0:
		is_attracting = true
		var to_gabe: Vector2 = gabe.global_position - global_position
		if to_gabe.length() > 1.0:
			global_position += to_gabe.normalized() * minf(520.0 * delta, to_gabe.length())
		if global_position.distance_squared_to(gabe.global_position) <= 42.0 * 42.0:
			_on_body_entered(gabe)
	else:
		is_attracting = false
		position.x -= speed * delta

	if gabe != null and _touches_gabe(gabe):
		_resolved = true
		gabe.eat_apple(point_value)
		queue_free()
	if position.x < -300.0 and not _resolved:
		_resolved = true
		var game: Node = get_tree().get_first_node_in_group("gabe_game")
		if game != null and game.has_method("record_apple_missed"):
			game.record_apple_missed()
		queue_free()


func _touches_gabe(gabe: Node2D) -> bool:
	var hitbox: CollisionShape2D = gabe.get_node_or_null("Hitbox") as CollisionShape2D
	var body_position: Vector2 = gabe.global_position + (hitbox.position if hitbox != null else Vector2.ZERO)
	var apple_shape: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	var apple_radius: float = 14.0
	if apple_shape != null and apple_shape.shape is CircleShape2D:
		apple_radius = (apple_shape.shape as CircleShape2D).radius
	if hitbox != null and hitbox.shape is RectangleShape2D:
		var half_size: Vector2 = (hitbox.shape as RectangleShape2D).size * 0.5 + Vector2(12.0, 12.0)
		var closest: Vector2 = Vector2(clampf(global_position.x, body_position.x - half_size.x, body_position.x + half_size.x), clampf(global_position.y, body_position.y - half_size.y, body_position.y + half_size.y))
		return closest.distance_squared_to(global_position) <= apple_radius * apple_radius
	return global_position.distance_squared_to(body_position) <= (apple_radius + 28.0) * (apple_radius + 28.0)


func _find_gabe() -> Node2D:
	var gabe: Node2D = get_tree().get_first_node_in_group("gabe_player") as Node2D
	if gabe != null:
		return gabe
	var game: Node = get_tree().get_first_node_in_group("gabe_game")
	return game.get_node_or_null("Gabe") as Node2D if game != null else null


func _on_body_entered(body: Node2D) -> void:
	if _resolved or not body.has_method("eat_apple"):
		return
	_resolved = true
	body.eat_apple(point_value)
	queue_free()
