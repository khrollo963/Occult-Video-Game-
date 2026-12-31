class_name MikePlatformArt
extends RefCounted

const BLACK_KEY: Shader = preload("res://assets/characters/mike_black_key.gdshader")
const GRASS_ROOT := "res://assets/platforms/Mike_Platforms/GrassTop_Variants/Platforms/PPlat_G1_GrassTop_ (%d).png"
const BASE_ROOT := "res://assets/platforms/Mike_Platforms/Base_Platforms/PPlat_G1_Base_ (%d).PNG"
const FLOOR_STRIPS: Array[int] = [1, 2, 3, 4, 5]
const LEDGE_PIECES: Array[int] = [6, 7, 8, 9, 10, 11]
const ISLANDS: Array[int] = [12, 14, 15]
const PILLARS: Array[int] = [13]
const BASE_FLOOR_STRIPS: Array[int] = [10, 11]
const YESOD_LEDGE_PIECES: Array[int] = [6, 8, 9]
const BASE_PILLARS: Array[int] = [15, 16, 17]
const YESOD_TINT := Color(0.78, 0.82, 1.0, 1.0)


static func dress_solid(body: StaticBody2D, rect: Rect2, role: String, index: int, level: int) -> void:
	var color_rect: ColorRect = body.get_node_or_null("ColorRect") as ColorRect
	if color_rect != null:
		color_rect.visible = false
	var lip: ColorRect = body.get_node_or_null("Lip") as ColorRect
	if lip != null:
		lip.visible = false
	var art := Node2D.new()
	art.name = "PlatformArt"
	body.add_child(art)
	var tint: Color = YESOD_TINT if level == 2 else Color.WHITE
	if role == "wall":
		_dress_wall(art, rect, level, index, tint)
		return
	if role == "floor":
		_tile_clipped(art, _floor_path(level, index), rect, 46.0 if role == "floor" else 40.0, tint)
		return
	_dress_ledge(art, rect, index, level, tint)


static func add_support(body: StaticBody2D, rect: Rect2, index: int) -> void:
	var art: Node2D = body.get_node_or_null("PlatformArt") as Node2D
	if art == null:
		return
	var path: String = BASE_ROOT % BASE_PILLARS[index % BASE_PILLARS.size()]
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.modulate = YESOD_TINT
	sprite.z_index = -1
	var scale: float = 28.0 / maxf(1.0, texture.get_size().x)
	sprite.scale = Vector2(scale, scale)
	sprite.position = Vector2(0.0, rect.size.y * 0.5 + texture.get_size().y * scale * 0.42)
	art.add_child(sprite)


static func dress_stage(root: Node2D, course: Dictionary, level: int) -> void:
	var dressing := Node2D.new()
	dressing.name = "PlatformDressing"
	dressing.z_index = 1
	root.add_child(dressing)
	if level == 1:
		_dress_malkuth_stage(dressing, course)
		return
	var width: float = float(course.get("width", 2400.0))
	var tint: Color = YESOD_TINT if level == 2 else Color(1, 1, 1, 0.88)
	for index: int in range(ISLANDS.size()):
		_add_landmark(dressing, GRASS_ROOT % ISLANDS[index], Vector2(420.0 + float(index) * 640.0, 118.0), 0.22, tint)
	if level == 2:
		_add_landmark(dressing, BASE_ROOT % 15, Vector2(width * 0.34, 430.0), 0.28, tint)
		_add_landmark(dressing, BASE_ROOT % 17, Vector2(width * 0.67, 390.0), 0.32, tint)
		_add_landmark(dressing, GRASS_ROOT % 14, Vector2(width * 0.52, 96.0), 0.18, tint)
	else:
		for index: int in range(BASE_PILLARS.size()):
			_add_landmark(dressing, BASE_ROOT % BASE_PILLARS[index], Vector2(260.0 + float(index) * 520.0, 470.0), 0.24, tint)


static func _floor_path(level: int, index: int) -> String:
	if level == 1:
		return GRASS_ROOT % FLOOR_STRIPS[index % FLOOR_STRIPS.size()]
	if level == 2:
		if index % 2 == 0:
			return BASE_ROOT % BASE_FLOOR_STRIPS[index % BASE_FLOOR_STRIPS.size()]
		return GRASS_ROOT % FLOOR_STRIPS[index % FLOOR_STRIPS.size()]
	return GRASS_ROOT % FLOOR_STRIPS[index % FLOOR_STRIPS.size()]


static func _ledge_path(level: int, index: int) -> String:
	if level == 2:
		return GRASS_ROOT % YESOD_LEDGE_PIECES[index % YESOD_LEDGE_PIECES.size()]
	var piece: int = LEDGE_PIECES[index % LEDGE_PIECES.size()]
	if level == 4:
		piece = LEDGE_PIECES[(index + 2) % LEDGE_PIECES.size()]
	return GRASS_ROOT % piece


static func _wall_path(level: int, index: int) -> String:
	if level == 2:
		return BASE_ROOT % BASE_PILLARS[index % BASE_PILLARS.size()]
	return GRASS_ROOT % PILLARS[0]


static func _dress_malkuth_stage(dressing: Node2D, course: Dictionary) -> void:
	var width: float = float(course.get("width", 2680.0))
	_add_landmark(dressing, GRASS_ROOT % 12, Vector2(360.0, 150.0), 0.22, Color(1, 1, 1, 0.88))
	_add_landmark(dressing, GRASS_ROOT % 14, Vector2(width * 0.48, 128.0), 0.18, Color(1, 1, 1, 0.88))
	_add_landmark(dressing, GRASS_ROOT % 15, Vector2(width * 0.78, 156.0), 0.20, Color(1, 1, 1, 0.88))
	_add_landmark(dressing, "res://assets/platforms/Mike_Platforms/sprites (5)/sprite-5-2.png", Vector2(width * 0.62, 92.0), 0.24, Color(1, 1, 1, 0.88))


static func _dress_ledge(art: Node2D, rect: Rect2, index: int, level: int, tint: Color) -> void:
	var path: String = _ledge_path(level, index)
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var tex_size: Vector2 = texture.get_size()
	if rect.size.x <= tex_size.x:
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = true
		sprite.modulate = tint
		var scale: float = rect.size.x / maxf(1.0, tex_size.x)
		sprite.scale = Vector2(scale, scale)
		var drawn_height: float = tex_size.y * scale
		sprite.position = Vector2(0.0, -rect.size.y * 0.5 + drawn_height * 0.5)
		art.add_child(sprite)
		return
	_tile_clipped(art, path, rect, 42.0, tint)


static func _tile_clipped(art: Node2D, path: String, rect: Rect2, target_height: float, tint: Color) -> void:
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var tex_size: Vector2 = texture.get_size()
	var scale: float = target_height / maxf(1.0, tex_size.y)
	var tile_width: float = tex_size.x * scale
	var cursor: float = -rect.size.x * 0.5
	var remaining: float = rect.size.x
	while remaining > 0.5:
		var draw_width: float = minf(tile_width, remaining)
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = false
		sprite.modulate = tint
		sprite.region_enabled = true
		sprite.region_rect = Rect2(0.0, 0.0, draw_width / maxf(scale, 0.001), tex_size.y)
		sprite.scale = Vector2(scale, scale)
		sprite.position = Vector2(cursor, -rect.size.y * 0.5)
		art.add_child(sprite)
		cursor += draw_width
		remaining -= draw_width


static func _dress_wall(art: Node2D, rect: Rect2, level: int, index: int, tint: Color) -> void:
	var backing := ColorRect.new()
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backing.position = -rect.size * 0.5
	backing.size = rect.size
	backing.color = Color(0.28, 0.18, 0.42, 1.0) if level == 2 else Color(0.32, 0.20, 0.10, 1.0)
	art.add_child(backing)
	_tile_wall(art, _wall_path(level, index), rect, tint)


static func _tile_wall(art: Node2D, path: String, rect: Rect2, tint: Color) -> void:
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var tex_size: Vector2 = texture.get_size()
	var scale: float = rect.size.x / maxf(1.0, tex_size.x)
	var tile_height: float = tex_size.y * scale
	var cursor: float = -rect.size.y * 0.5
	var remaining: float = rect.size.y
	while remaining > 0.5:
		var draw_height: float = minf(tile_height, remaining)
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = false
		sprite.modulate = tint
		sprite.region_enabled = true
		sprite.region_rect = Rect2(0.0, 0.0, tex_size.x, draw_height / maxf(scale, 0.001))
		sprite.scale = Vector2(scale, scale)
		sprite.position = Vector2(-rect.size.x * 0.5, cursor)
		art.add_child(sprite)
		cursor += draw_height
		remaining -= draw_height


static func _add_landmark(parent: Node2D, path: String, at: Vector2, scale: float, tint: Color) -> void:
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = at
	sprite.scale = Vector2(scale, scale)
	sprite.modulate = tint
	var material := ShaderMaterial.new()
	material.shader = BLACK_KEY
	sprite.material = material
	parent.add_child(sprite)
