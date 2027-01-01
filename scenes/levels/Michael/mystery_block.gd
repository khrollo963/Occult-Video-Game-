extends StaticBody2D

const StarPowerupScript: Script = preload("res://scenes/levels/Michael/star_powerup.gd")
const JusticePowerupScript: Script = preload("res://scenes/levels/Michael/justice_powerup.gd")
const MikeCollectibleScript: Script = preload("res://scenes/levels/Michael/mike_collectible.gd")

var hit := false
var block_size := Vector2(48, 48)
var forced_drop := ""
var collectible_id := -1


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
	var pickup: Node2D = null
	if collectible_id >= 0:
		pickup = _make_collectible()
	else:
		var drop_justice: bool = randf() < 0.5
		if forced_drop == "justice":
			drop_justice = true
		elif forced_drop == "anointed" or forced_drop == "star":
			drop_justice = false
		pickup = _make_justice_powerup() if drop_justice else _make_star()
	if pickup != null:
		var rest_y: float = maxf(global_position.y - block_size.y * 0.5 - 30.0, 46.0)
		pickup.position = Vector2(global_position.x, rest_y)
		get_parent().add_child.call_deferred(pickup)
		if pickup.has_method("launch_from_block"):
			pickup.call_deferred("launch_from_block", global_position)
	var visual := get_node_or_null("Visual") as ColorRect
	if visual != null:
		visual.color = Color(0.55, 0.45, 0.18)


func _make_star() -> Node2D:
	var star: Area2D = StarPowerupScript.new() as Area2D
	star.name = "StarPowerup"
	return star


func _make_justice_powerup() -> Node2D:
	var powerup: Area2D = JusticePowerupScript.new() as Area2D
	powerup.name = "JusticePowerup"
	return powerup


func _make_collectible() -> Node2D:
	var pickup: Area2D = MikeCollectibleScript.new() as Area2D
	pickup.name = "MysteryCollectible_%d" % collectible_id
	if pickup.has_method("setup"):
		pickup.setup(collectible_id)
	return pickup
