class_name MikePlatformArt
extends RefCounted

const BLACK_KEY: Shader = preload("res://assets/characters/mike_black_key.gdshader")
const GRASS_ROOT := "res://assets/platforms/Mike_Platforms/GrassTop_Variants/Platforms/PPlat_G1_GrassTop_ (%d).png"
const BASE_ROOT := "res://assets/platforms/Mike_Platforms/Base_Platforms/PPlat_G1_Base_ (%d).PNG"
const FLOOR_STRIPS: Array[int] = [1, 2, 3, 4, 5]
const LEDGE_PIECES: Array[int] = [6, 7, 8, 9, 10, 11]
const ISLANDS: Array[int] = [12, 14, 15]
const PILLARS: Array[int] = [13]
const BASE_PILLARS: Array[int] = [15, 16, 17]
const YESOD_TINT := Color(0.62, 0.42, 0.86, 1.0)
const MALKUTH_TINT := Color(1.0, 0.86, 0.64, 1.0)
const BRICK_PLAIN := "res://assets/platforms/Mike_Platforms/Brick_platforms/[64x64] Dungeon Bricks Plain.png"
const BRICK_SHADOW := "res://assets/platforms/Mike_Platforms/Brick_platforms/[64x64] Dungeon Bricks Shadow.png"
const STONE_TILE := "res://assets/platforms/Mike_Platforms/Brick_platforms/Stone_Tiles.png"
const GOLD_TILESET := "res://assets/platforms/Mike_Platforms/Brick_platforms/tileset.png"
const BRICK_TILE := 64.0
const NEW_BRICK_CELL := 96.0
const TOPPER_ROOT := "res://assets/platforms/Mike_Platforms/GrassTop_Variants/Toppers/PPlat_G1_Topper_ (%d).png"
const MALKUTH_BRICKS: Array[String] = [
	"res://assets/platforms/Mike_Platforms/BrickV2.png",
	"res://assets/platforms/Mike_Platforms/Brick.png",
	"res://assets/platforms/Mike_Platforms/Dark bricks.png",
]
const HOD_TINT := Color(1.0, 0.78, 0.42, 1.0)
const HOD_BLUE_TINT := Color(0.55, 0.78, 1.0, 1.0)
const HOD_BRICKS: Array[String] = [
	"res://assets/platforms/Mike_Platforms/Fire bricks.png",
	"res://assets/platforms/Mike_Platforms/Lava brick pattern.png",
	"res://assets/platforms/Mike_Platforms/Brick.png",
	"res://assets/platforms/Mike_Platforms/Bluey bricks.png",
]
const YESOD_BRICKS: Array[String] = [
	"res://assets/platforms/Mike_Platforms/Black bricks.png",
	"res://assets/platforms/Mike_Platforms/Dark bricks.png",
	"res://assets/platforms/Mike_Platforms/Shadow Bricks.png",
	"res://assets/platforms/Mike_Platforms/Grey bricks.png",
]
const NETZACH_TINT := Color(0.58, 0.94, 0.64, 1.0)
const NETZACH_SKY_TINT := Color(0.78, 1.0, 0.82, 1.0)
const NETZACH_BRICKS: Array[String] = [
	"res://assets/platforms/Mike_Platforms/Old bricks.png",
	"res://assets/platforms/Mike_Platforms/Cracked Bricks.png",
	"res://assets/platforms/Mike_Platforms/BrickV2.png",
	"res://assets/platforms/Mike_Platforms/Escaping water from bricks.png",
]
const LIME_KEY: Shader = preload("res://assets/platforms/mike_lime_key.gdshader")
const TIPHERETH_TINT := Color(1.0, 0.92, 0.48, 1.0)
const TIPHERETH_BRICKS: Array[String] = [
	"res://assets/platforms/Mike_Platforms/Yellow bricks.png",
	"res://assets/platforms/Mike_Platforms/Fire bricks.png",
	"res://assets/platforms/Mike_Platforms/Lava brick pattern.png",
	"res://assets/platforms/Mike_Platforms/Yellow bricks.png",
]
const GEBURAH_TINT := Color(1.0, 0.58, 0.50, 1.0)
const GEBURAH_SCARLET := Color(1.0, 0.42, 0.38, 1.0)
const GEBURAH_BRICKS: Array[String] = [
	"res://assets/platforms/Mike_Platforms/Fire bricks.png",
	"res://assets/platforms/Mike_Platforms/Lava brick pattern.png",
	"res://assets/platforms/Mike_Platforms/Fire layer.png",
	"res://assets/platforms/Mike_Platforms/Fire bricks.png",
	"res://assets/platforms/Mike_Platforms/Lava brick pattern.png",
]
const GOLD_REGIONS: Array[Rect2] = [
	Rect2(0, 0, 64, 64),
	Rect2(96, 0, 64, 48),
	Rect2(64, 32, 48, 64),
	Rect2(0, 96, 64, 64),
	Rect2(96, 96, 64, 64),
]


static func dress_solid(body: Node, rect: Rect2, role: String, index: int, level: int) -> void:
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
	if level == 1:
		_dress_malkuth(art, rect, role, index)
		return
	if level == 2:
		_dress_yesod(art, rect, role, index)
		return
	if level == 3:
		_dress_hod(art, rect, role, index)
		return
	if level == 4:
		_dress_netzach(art, rect, role, index)
		return
	if level == 6:
		_dress_tiphereth(art, rect, role, index)
		return
	if level == 7:
		_dress_geburah(art, rect, role, index)
		return
	if role == "wall":
		_dress_wall(art, rect, level, index, tint)
		return
	if role == "floor":
		_tile_clipped(art, _floor_path(level, index), rect, 46.0, tint)
		return
	_dress_ledge(art, rect, index, level, tint)


static func add_support(body: Node, rect: Rect2, index: int) -> void:
	var art: Node2D = body.get_node_or_null("PlatformArt") as Node2D
	if art == null:
		return
	var sheet: String = YESOD_BRICKS[index % YESOD_BRICKS.size()]
	_tile_new_brick_column(art, sheet, Vector2(0.0, rect.size.y * 0.5), 44.0, 78.0 + float(index % 3) * 12.0, YESOD_TINT)


static func dress_stage(root: Node2D, course: Dictionary, level: int) -> void:
	var dressing := Node2D.new()
	dressing.name = "PlatformDressing"
	dressing.z_index = 1
	root.add_child(dressing)
	if level == 1:
		_dress_malkuth_stage(dressing, course)
		return
	if level == 2:
		_dress_yesod_stage(dressing, course)
		return
	if level == 3:
		_dress_hod_stage(dressing, course)
		return
	if level == 4:
		_dress_netzach_stage(dressing, course)
		return
	if level == 6:
		_dress_tiphereth_stage(dressing, course)
		return
	if level == 7:
		_dress_geburah_stage(dressing, course)
		return
	var tint: Color = Color(1, 1, 1, 0.88)
	for index: int in range(ISLANDS.size()):
		_add_landmark(dressing, GRASS_ROOT % ISLANDS[index], Vector2(420.0 + float(index) * 640.0, 118.0), 0.22, tint)
	for index: int in range(BASE_PILLARS.size()):
		_add_landmark(dressing, BASE_ROOT % BASE_PILLARS[index], Vector2(260.0 + float(index) * 520.0, 470.0), 0.24, tint)


static func _floor_path(level: int, index: int) -> String:
	if level == 1:
		return GRASS_ROOT % FLOOR_STRIPS[index % FLOOR_STRIPS.size()]
	return GRASS_ROOT % FLOOR_STRIPS[index % FLOOR_STRIPS.size()]


static func _ledge_path(level: int, index: int) -> String:
	var piece: int = LEDGE_PIECES[index % LEDGE_PIECES.size()]
	if level == 4:
		piece = LEDGE_PIECES[(index + 2) % LEDGE_PIECES.size()]
	return GRASS_ROOT % piece


static func _wall_path(level: int, index: int) -> String:
	if level == 2:
		return BASE_ROOT % BASE_PILLARS[index % BASE_PILLARS.size()]
	return GRASS_ROOT % PILLARS[0]


static func _dress_malkuth(art: Node2D, rect: Rect2, role: String, index: int) -> void:
	var sheet: String = MALKUTH_BRICKS[index % MALKUTH_BRICKS.size()]
	var fill_height: float = 46.0 if role == "floor" else 34.0
	if role == "wall":
		fill_height = rect.size.y
	_tile_new_bricks(art, sheet, rect, 32.0, fill_height, MALKUTH_TINT)
	if role != "wall":
		_tile_topper(art, rect, index, Color(0.92, 0.78, 0.42, 1.0))


static func _dress_malkuth_stage(dressing: Node2D, course: Dictionary) -> void:
	var width: float = float(course.get("width", 2680.0))
	_add_landmark(dressing, GRASS_ROOT % 12, Vector2(360.0, 150.0), 0.22, Color(1.0, 0.90, 0.70, 0.88))
	_add_landmark(dressing, GRASS_ROOT % 14, Vector2(width * 0.48, 128.0), 0.18, Color(1.0, 0.90, 0.70, 0.88))
	_add_landmark(dressing, GRASS_ROOT % 15, Vector2(width * 0.78, 156.0), 0.20, Color(1.0, 0.90, 0.70, 0.88))
	_tile_new_brick_column(dressing, MALKUTH_BRICKS[0], Vector2(width * 0.22, 430.0), 48.0, 120.0, MALKUTH_TINT)
	_tile_new_brick_column(dressing, MALKUTH_BRICKS[2], Vector2(width * 0.70, 410.0), 48.0, 140.0, MALKUTH_TINT)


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


static func _dress_hod(art: Node2D, rect: Rect2, role: String, index: int) -> void:
	var use_blue: bool = index % 3 == 2
	var sheet: String = HOD_BRICKS[index % HOD_BRICKS.size()]
	var tint: Color = HOD_BLUE_TINT if use_blue else HOD_TINT
	var fill_height: float = 42.0 if role == "floor" else 32.0
	if role == "wall":
		fill_height = rect.size.y
		sheet = "res://assets/platforms/Mike_Platforms/Fire bricks.png"
		tint = HOD_TINT
	_tile_new_bricks(art, sheet, rect, 32.0, fill_height, tint)
	if sheet.ends_with("Fire bricks.png") or sheet.ends_with("Lava brick pattern.png") or sheet.ends_with("Bluey bricks.png"):
		_apply_black_key(art)


static func _dress_hod_stage(dressing: Node2D, course: Dictionary) -> void:
	var width: float = float(course.get("width", 2520.0))
	_tile_new_brick_column(dressing, HOD_BRICKS[0], Vector2(width * 0.20, 430.0), 48.0, 120.0, HOD_TINT)
	_tile_new_brick_column(dressing, HOD_BRICKS[3], Vector2(width * 0.62, 400.0), 48.0, 150.0, HOD_BLUE_TINT)
	_tile_new_brick_column(dressing, HOD_BRICKS[1], Vector2(width * 0.84, 420.0), 48.0, 130.0, HOD_TINT)


static func _dress_tiphereth(art: Node2D, rect: Rect2, role: String, index: int) -> void:
	var sheet: String = TIPHERETH_BRICKS[index % TIPHERETH_BRICKS.size()]
	var fill_height: float = 44.0 if role == "floor" else 32.0
	if role == "wall":
		fill_height = rect.size.y
	_tile_new_bricks(art, sheet, rect, 32.0, fill_height, TIPHERETH_TINT)
	if sheet.ends_with("Yellow bricks.png"):
		_apply_lime_key(art)
	elif sheet.ends_with("Fire bricks.png") or sheet.ends_with("Lava brick pattern.png"):
		_apply_black_key(art)


static func _dress_geburah(art: Node2D, rect: Rect2, role: String, index: int) -> void:
	var sheet: String = GEBURAH_BRICKS[index % GEBURAH_BRICKS.size()]
	var tint: Color = GEBURAH_SCARLET if index % 2 == 1 else GEBURAH_TINT
	var fill_height: float = 48.0 if role == "floor" else 36.0
	if role == "wall":
		fill_height = rect.size.y
		sheet = GEBURAH_BRICKS[1]
	_tile_new_bricks(art, sheet, rect, 36.0, fill_height, tint)
	if sheet.ends_with("Fire bricks.png") or sheet.ends_with("Lava brick pattern.png") or sheet.ends_with("Fire layer.png"):
		_apply_black_key(art)
	if role != "wall":
		var lip := ColorRect.new()
		lip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lip.position = Vector2(-rect.size.x * 0.5, -rect.size.y * 0.5 - 4.0)
		lip.size = Vector2(rect.size.x, 6.0)
		lip.color = Color(0.98, 0.28, 0.22, 0.95)
		art.add_child(lip)


static func _dress_geburah_stage(dressing: Node2D, course: Dictionary) -> void:
	var width: float = float(course.get("width", 3840.0))
	_add_mars(dressing, Vector2(width * 0.22, 96.0), 62.0)
	_add_mars(dressing, Vector2(width * 0.58, 128.0), 44.0)
	_add_mars(dressing, Vector2(width * 0.84, 88.0), 52.0)
	_add_mars(dressing, Vector2(width * 0.42, 430.0), 78.0)
	_add_mars(dressing, Vector2(width * 0.74, 390.0), 56.0)
	_tile_new_brick_column(dressing, GEBURAH_BRICKS[0], Vector2(width * 0.18, 860.0), 48.0, 140.0, GEBURAH_TINT)
	_tile_new_brick_column(dressing, GEBURAH_BRICKS[1], Vector2(width * 0.52, 840.0), 48.0, 160.0, GEBURAH_SCARLET)
	_tile_new_brick_column(dressing, GEBURAH_BRICKS[3], Vector2(width * 0.86, 700.0), 48.0, 150.0, GEBURAH_TINT)


static func _add_mars(parent: Node2D, at: Vector2, radius: float) -> void:
	var glow := Polygon2D.new()
	var glow_points := PackedVector2Array()
	for index: int in range(22):
		var angle: float = TAU * float(index) / 22.0
		glow_points.append(Vector2(cos(angle), sin(angle)) * (radius + 18.0))
	glow.polygon = glow_points
	glow.position = at
	glow.color = Color(0.92, 0.18, 0.14, 0.28)
	parent.add_child(glow)
	var mars := Polygon2D.new()
	var points := PackedVector2Array()
	for index: int in range(20):
		var angle: float = TAU * float(index) / 20.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	mars.polygon = points
	mars.position = at
	mars.color = Color(0.86, 0.22, 0.16, 0.94)
	parent.add_child(mars)
	var shade := Polygon2D.new()
	var shade_points := PackedVector2Array()
	for index: int in range(18):
		var angle: float = TAU * float(index) / 18.0
		shade_points.append(Vector2(cos(angle), sin(angle)) * (radius * 0.72))
	shade.polygon = shade_points
	shade.position = at + Vector2(radius * 0.22, -radius * 0.08)
	shade.color = Color(0.42, 0.08, 0.08, 0.42)
	parent.add_child(shade)


static func _dress_tiphereth_stage(dressing: Node2D, course: Dictionary) -> void:
	var width: float = float(course.get("width", 1480.0))
	var height: float = float(course.get("height", 4320.0))
	_add_sun(dressing, Vector2(width * 0.72, 96.0))
	_add_sun(dressing, Vector2(width * 0.22, height * 0.38))
	_add_sun(dressing, Vector2(width * 0.78, height * 0.68))


static func _add_sun(parent: Node2D, at: Vector2) -> void:
	var glow := Polygon2D.new()
	var glow_points := PackedVector2Array()
	for index: int in range(20):
		var angle: float = TAU * float(index) / 20.0
		glow_points.append(Vector2(cos(angle), sin(angle)) * 78.0)
	glow.polygon = glow_points
	glow.position = at
	glow.color = Color(1.0, 0.86, 0.28, 0.28)
	parent.add_child(glow)
	var sun := Polygon2D.new()
	var points := PackedVector2Array()
	for index: int in range(16):
		var angle: float = TAU * float(index) / 16.0
		var radius: float = 46.0 if index % 2 == 0 else 34.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	sun.polygon = points
	sun.position = at
	sun.color = Color(1.0, 0.90, 0.28, 0.95)
	parent.add_child(sun)


static func _apply_lime_key(art: Node) -> void:
	for child: Node in art.get_children():
		_apply_lime_key(child)
		var sprite: Sprite2D = child as Sprite2D
		if sprite == null or sprite.material != null:
			continue
		if sprite.texture == null:
			continue
		var path: String = str(sprite.texture.resource_path)
		if not path.ends_with("Yellow bricks.png"):
			continue
		var material := ShaderMaterial.new()
		material.shader = LIME_KEY
		sprite.material = material


static func _apply_black_key(art: Node) -> void:
	for child: Node in art.get_children():
		_apply_black_key(child)
		var sprite: Sprite2D = child as Sprite2D
		if sprite == null or sprite.material != null:
			continue
		var material := ShaderMaterial.new()
		material.shader = BLACK_KEY
		sprite.material = material


static func _dress_netzach(art: Node2D, rect: Rect2, role: String, index: int) -> void:
	var sheet: String = NETZACH_BRICKS[index % NETZACH_BRICKS.size()]
	var tint: Color = NETZACH_SKY_TINT if index >= 20 else NETZACH_TINT
	var fill_height: float = 44.0 if role == "floor" else 32.0
	if role == "wall":
		fill_height = rect.size.y
	_tile_new_bricks(art, sheet, rect, 32.0, fill_height, tint)
	if role != "wall":
		_tile_topper(art, rect, index, Color(0.42, 0.86, 0.38, 1.0))


static func _dress_netzach_stage(dressing: Node2D, course: Dictionary) -> void:
	var width: float = float(course.get("width", 2920.0))
	_add_venus_star(dressing, Vector2(width * 0.70, 78.0))
	_add_landmark(dressing, GRASS_ROOT % 12, Vector2(420.0, 68.0), 0.14, Color(0.82, 1.0, 0.86, 0.55))
	_add_landmark(dressing, GRASS_ROOT % 14, Vector2(width * 0.48, 58.0), 0.12, Color(0.82, 1.0, 0.86, 0.50))
	_add_landmark(dressing, GRASS_ROOT % 15, Vector2(width * 0.80, 72.0), 0.13, Color(0.82, 1.0, 0.86, 0.52))
	_tile_new_brick_column(dressing, NETZACH_BRICKS[0], Vector2(width * 0.18, 500.0), 42.0, 90.0, Color(0.58, 0.94, 0.64, 0.38))
	_tile_new_brick_column(dressing, NETZACH_BRICKS[1], Vector2(width * 0.52, 510.0), 42.0, 80.0, Color(0.78, 1.0, 0.82, 0.34))
	_tile_new_brick_column(dressing, NETZACH_BRICKS[2], Vector2(width * 0.86, 505.0), 42.0, 86.0, Color(0.58, 0.94, 0.64, 0.36))


static func _dress_yesod(art: Node2D, rect: Rect2, role: String, index: int) -> void:
	var sheet: String = YESOD_BRICKS[index % YESOD_BRICKS.size()]
	var fill_height: float = 40.0 if role == "floor" else 32.0
	if role == "wall":
		fill_height = rect.size.y
	_tile_new_bricks(art, sheet, rect, 32.0, fill_height, YESOD_TINT)
	if role == "wall":
		_add_gold_piece(art, GOLD_REGIONS[3], Vector2(0.0, -rect.size.y * 0.5 + 36.0), Vector2(64.0, 64.0))
	elif index % 4 == 1:
		_add_gold_piece(art, GOLD_REGIONS[1], Vector2(0.0, -rect.size.y * 0.5 - 10.0), Vector2(36.0, 27.0))


static func _dress_yesod_stage(dressing: Node2D, course: Dictionary) -> void:
	var width: float = float(course.get("width", 2860.0))
	_add_moon(dressing, Vector2(width * 0.72, 92.0))
	_add_gold_landmark(dressing, GOLD_REGIONS[3], Vector2(420.0, 470.0), 1.15)
	_add_gold_landmark(dressing, GOLD_REGIONS[0], Vector2(width * 0.28, 150.0), 0.95)
	_tile_new_brick_column(dressing, YESOD_BRICKS[0], Vector2(width * 0.18, 430.0), 48.0, 120.0, YESOD_TINT)
	_tile_new_brick_column(dressing, YESOD_BRICKS[2], Vector2(width * 0.84, 410.0), 48.0, 140.0, YESOD_TINT)


static func _tile_brick_run(art: Node2D, sheet: String, rect: Rect2, row: int, tile_size: float) -> void:
	if not ResourceLoader.exists(sheet):
		return
	var texture: Texture2D = load(sheet) as Texture2D
	if texture == null:
		return
	var scale: float = tile_size / BRICK_TILE
	var cursor: float = -rect.size.x * 0.5
	var remaining: float = rect.size.x
	var column: int = 0
	while remaining > 0.5:
		var draw_width: float = minf(tile_size, remaining)
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = false
		sprite.region_enabled = true
		sprite.region_rect = Rect2(float(column % 8) * BRICK_TILE, float(row) * BRICK_TILE, draw_width / scale, BRICK_TILE)
		sprite.scale = Vector2(scale, scale)
		sprite.position = Vector2(cursor, -rect.size.y * 0.5)
		art.add_child(sprite)
		cursor += draw_width
		remaining -= draw_width
		column += 1


static func _tile_stone_run(art: Node2D, rect: Rect2) -> void:
	if not ResourceLoader.exists(STONE_TILE):
		return
	var texture: Texture2D = load(STONE_TILE) as Texture2D
	if texture == null:
		return
	var tile_size: float = 36.0
	var scale: float = tile_size / 64.0
	var cursor: float = -rect.size.x * 0.5
	var remaining: float = rect.size.x
	while remaining > 0.5:
		var draw_width: float = minf(tile_size, remaining)
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = false
		sprite.region_enabled = true
		sprite.region_rect = Rect2(0.0, 0.0, draw_width / scale, 48.0)
		sprite.scale = Vector2(scale, scale)
		sprite.position = Vector2(cursor, -rect.size.y * 0.5 - 4.0)
		art.add_child(sprite)
		cursor += draw_width
		remaining -= draw_width


static func _tile_brick_column(art: Node2D, sheet: String, top: Vector2, width: float, height: float) -> void:
	if not ResourceLoader.exists(sheet):
		return
	var texture: Texture2D = load(sheet) as Texture2D
	if texture == null:
		return
	var scale: float = width / BRICK_TILE
	var cursor: float = top.y
	var remaining: float = height
	var row: int = 1
	while remaining > 0.5:
		var draw_height: float = minf(width, remaining)
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = false
		sprite.z_index = -1
		sprite.region_enabled = true
		sprite.region_rect = Rect2(float(row % 8) * BRICK_TILE, float(1 + (row % 4)) * BRICK_TILE, BRICK_TILE, draw_height / scale)
		sprite.scale = Vector2(scale, scale)
		sprite.position = Vector2(top.x - width * 0.5, cursor)
		art.add_child(sprite)
		cursor += draw_height
		remaining -= draw_height
		row += 1


static func _add_gold_piece(art: Node2D, region: Rect2, at: Vector2, target_size: Vector2) -> void:
	if not ResourceLoader.exists(GOLD_TILESET):
		return
	var texture: Texture2D = load(GOLD_TILESET) as Texture2D
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.position = at
	sprite.scale = Vector2(target_size.x / maxf(1.0, region.size.x), target_size.y / maxf(1.0, region.size.y))
	var material := ShaderMaterial.new()
	material.shader = BLACK_KEY
	sprite.material = material
	art.add_child(sprite)


static func _add_gold_landmark(parent: Node2D, region: Rect2, at: Vector2, scale: float) -> void:
	if not ResourceLoader.exists(GOLD_TILESET):
		return
	var texture: Texture2D = load(GOLD_TILESET) as Texture2D
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.position = at
	sprite.scale = Vector2(scale, scale)
	sprite.modulate = Color(1, 1, 1, 0.9)
	var material := ShaderMaterial.new()
	material.shader = BLACK_KEY
	sprite.material = material
	parent.add_child(sprite)


static func _add_venus_star(parent: Node2D, at: Vector2) -> void:
	var star := Polygon2D.new()
	var points := PackedVector2Array()
	for index: int in range(10):
		var angle: float = -PI * 0.5 + TAU * float(index) / 10.0
		var radius: float = 22.0 if index % 2 == 0 else 9.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	star.polygon = points
	star.position = at
	star.color = Color(0.98, 0.90, 0.42, 0.88)
	parent.add_child(star)


static func _add_moon(parent: Node2D, at: Vector2) -> void:
	var moon := Polygon2D.new()
	var points := PackedVector2Array()
	for index: int in range(20):
		var angle: float = TAU * float(index) / 20.0
		points.append(Vector2(cos(angle), sin(angle)) * 34.0)
	moon.polygon = points
	moon.position = at
	moon.color = Color(0.86, 0.78, 1.0, 0.88)
	parent.add_child(moon)
	var shade := Polygon2D.new()
	var shade_points := PackedVector2Array()
	for index: int in range(20):
		var angle: float = TAU * float(index) / 20.0
		shade_points.append(Vector2(cos(angle), sin(angle)) * 28.0)
	shade.polygon = shade_points
	shade.position = at + Vector2(12.0, -4.0)
	shade.color = Color(0.22, 0.08, 0.40, 0.92)
	parent.add_child(shade)


static func _tile_new_bricks(art: Node2D, path: String, rect: Rect2, tile_size: float, fill_height: float, tint: Color) -> void:
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var scale: float = tile_size / NEW_BRICK_CELL
	var cursor_y: float = -rect.size.y * 0.5
	var remaining_y: float = fill_height
	var row: int = 0
	while remaining_y > 0.5:
		var draw_height: float = minf(tile_size, remaining_y)
		var cursor_x: float = -rect.size.x * 0.5
		var remaining_x: float = rect.size.x
		var column: int = row
		while remaining_x > 0.5:
			var draw_width: float = minf(tile_size, remaining_x)
			var sprite := Sprite2D.new()
			sprite.texture = texture
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sprite.centered = false
			sprite.modulate = tint
			sprite.region_enabled = true
			sprite.region_rect = Rect2(
				float(column % 4) * NEW_BRICK_CELL,
				float(row % 4) * NEW_BRICK_CELL,
				draw_width / scale,
				draw_height / scale
			)
			sprite.scale = Vector2(scale, scale)
			sprite.position = Vector2(cursor_x, cursor_y)
			art.add_child(sprite)
			cursor_x += draw_width
			remaining_x -= draw_width
			column += 1
		cursor_y += draw_height
		remaining_y -= draw_height
		row += 1


static func _tile_new_brick_column(art: Node2D, path: String, top: Vector2, width: float, height: float, tint: Color) -> void:
	var rect := Rect2(top.x - width * 0.5, top.y, width, height)
	var holder := Node2D.new()
	holder.position = Vector2(top.x, top.y + height * 0.5)
	art.add_child(holder)
	_tile_new_bricks(holder, path, Rect2(Vector2.ZERO, Vector2(width, height)), 32.0, height, tint)


static func _tile_topper(art: Node2D, rect: Rect2, index: int, tint: Color) -> void:
	var path: String = TOPPER_ROOT % (1 + (index % 5))
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var tex_size: Vector2 = texture.get_size()
	var scale: float = 18.0 / maxf(1.0, tex_size.y)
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
		sprite.position = Vector2(cursor, -rect.size.y * 0.5 - 10.0)
		art.add_child(sprite)
		cursor += draw_width
		remaining -= draw_width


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
