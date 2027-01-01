extends Area2D

## Climbable solar ladder. `at` is the top of the shaft; the rungs hang downward.

const LADDER_SHEET: Texture2D = preload("res://assets/platforms/Mike_ladders.png")
const CELL := 24.0
const CLIMB_WIDTH := 40.0

var ladder_height := 180.0
var style := 0


func setup(spec: Dictionary) -> void:
	ladder_height = float(spec.get("height", 180.0))
	style = int(spec.get("style", 0))
	global_position = spec.get("at", Vector2.ZERO) as Vector2
	_build()


func _ready() -> void:
	add_to_group("mike_ladders")
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	z_index = 3
	if get_child_count() == 0:
		_build()


func climb_center_x() -> float:
	return global_position.x


func climb_top_y() -> float:
	return global_position.y - 8.0


func climb_bottom_y() -> float:
	return global_position.y + ladder_height


func _build() -> void:
	for child: Node in get_children():
		child.queue_free()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(CLIMB_WIDTH, ladder_height + 28.0)
	collision.shape = shape
	collision.position = Vector2(0.0, ladder_height * 0.5 - 8.0)
	add_child(collision)
	var column: int = clampi(style, 0, 7)
	var region := Rect2(float(column) * CELL, 0.0, CELL, 64.0)
	var cursor := -12.0
	var remaining := ladder_height + 16.0
	var tile_scale := 1.85
	while remaining > 1.0:
		var draw_height: float = minf(64.0 * tile_scale, remaining)
		var sprite := Sprite2D.new()
		var atlas := AtlasTexture.new()
		atlas.atlas = LADDER_SHEET
		atlas.region = Rect2(region.position.x, region.position.y, region.size.x, draw_height / tile_scale)
		sprite.texture = atlas
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = false
		sprite.scale = Vector2(tile_scale, tile_scale)
		sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
		sprite.position = Vector2(-22.0, cursor)
		add_child(sprite)
		cursor += draw_height
		remaining -= draw_height
