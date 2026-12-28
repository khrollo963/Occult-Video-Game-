extends StaticBody2D

const STAR_SCENE: PackedScene = null

var hit := false
var block_size := Vector2(48, 48)

func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = block_size
	collision.shape = shape
	add_child(collision)
	var visual := ColorRect.new()
	visual.name = "Visual"
	visual.position = -block_size * 0.5
	visual.size = block_size
	visual.color = Color(0.95, 0.82, 0.28)
	add_child(visual)
	var label := Label.new()
	label.text = "?"
	label.position = Vector2(-8, -14)
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color(0.2, 0.12, 0.05))
	add_child(label)

func bump() -> void:
	if hit:
		return
	hit = true
	var star := _make_star()
	if star != null:
		get_parent().add_child(star)
		star.global_position = global_position + Vector2(0, -block_size.y - 20)
	var visual := get_node_or_null("Visual") as ColorRect
	if visual != null:
		visual.color = Color(0.55, 0.45, 0.18)

func _make_star() -> Node2D:
	var star := Area2D.new()
	star.name = "StarPowerup"
	star.add_to_group("star_powerup")
	star.collision_layer = 0
	star.collision_mask = 1
	star.monitoring = true
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 14.0
	collision.shape = shape
	star.add_child(collision)
	var visual := ColorRect.new()
	visual.position = Vector2(-14, -14)
	visual.size = Vector2(28, 28)
	visual.color = Color(1.0, 0.95, 0.3)
	star.add_child(visual)
	star.body_entered.connect(_on_star_body_entered.bind(star))
	return star

func _on_star_body_entered(body: Node2D, star: Node2D) -> void:
	if body.has_method("activate_star_power"):
		body.activate_star_power()
		star.queue_free()
