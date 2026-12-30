extends StaticBody2D

const StarPowerupScript: Script = preload("res://scenes/levels/Michael/star_powerup.gd")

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
	var star: Area2D = StarPowerupScript.new() as Area2D
	star.name = "StarPowerup"
	return star
