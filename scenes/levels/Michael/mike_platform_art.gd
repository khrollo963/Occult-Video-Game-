class_name MikePlatformArt
extends RefCounted

const BLACK_KEY: Shader = preload("res://assets/characters/mike_black_key.gdshader")
const GRASS_ROOT := "res://assets/platforms/Mike_Platforms/GrassTop_Variants/Platforms/PPlat_G1_GrassTop_ (%d).png"
const BASE_ROOT := "res://assets/platforms/Mike_Platforms/Base_Platforms/PPlat_G1_Base_ (%d).PNG"
const TOPPER_ROOT := "res://assets/platforms/Mike_Platforms/GrassTop_Variants/Toppers/PPlat_G1_Topper_ (%d).png"
const FLOOR_STRIPS: Array[int] = [1, 2, 3, 4, 5]
const LEDGE_PIECES: Array[int] = [6, 7, 8, 9, 10, 11]
const ISLANDS: Array[int] = [12, 14, 15]
const PILLARS: Array[int] = [13]
const BASE_LEDGES: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]
const BASE_PILLARS: Array[int] = [15, 16, 17]
const BASE_STEPS: Array[int] = [18, 19, 20]
const BASE_STONES: Array[int] = [21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32]
const EXTRA_STRIPS: Array[String] = [
	"res://assets/platforms/Mike_Platforms/sprites (5)/sprite-2-1.png",
	"res://assets/platforms/Mike_Platforms/sprites (5)/sprite-2-2.png",
	"res://assets/platforms/Mike_Platforms/sprites (5)/sprite-4-5.png",
	"res://assets/platforms/Mike_Platforms/sprites (5)/sprite-5-1.png",
	"res://assets/platforms/Mike_Platforms/sprites (5)/sprite-5-2.png",
]
const SHEETS: Array[String] = [
	"res://assets/platforms/Mike_Platforms/GrassTop_spritesheet.png",
	"res://assets/platforms/Mike_Platforms/BasePlatform_spritesheet.png",
]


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
	if level == 1:
		_dress_malkuth(art, rect, role, index)
		return
	if role == "wall":
		_add_fitted_sprite(art, _pillar_path(index), rect.size, Vector2(0.0, 0.0), true)
		return
	if role == "floor":
		_dress_floor(art, rect, index, level)
		return
	_dress_ledge(art, rect, index, level)


static func dress_stage(root: Node2D, course: Dictionary, level: int) -> void:
	var dressing := Node2D.new()
	dressing.name = "PlatformDressing"
	dressing.z_index = 1
	root.add_child(dressing)
	if level == 1:
		_dress_malkuth_stage(dressing, course)
		return
	var width: float = float(course.get("width", 2400.0))
	for index: int in range(SHEETS.size()):
		_add_landmark(dressing, SHEETS[index], Vector2(280.0 + float(index) * 720.0, 168.0 + float(level) * 8.0), Vector2(0.22, 0.22))
	for index: int in range(ISLANDS.size()):
		_add_landmark(dressing, GRASS_ROOT % ISLANDS[index], Vector2(420.0 + float(index) * 640.0, 118.0), Vector2(0.28, 0.28))
	for index: int in range(BASE_STEPS.size()):
		_add_landmark(dressing, BASE_ROOT % BASE_STEPS[index], Vector2(180.0 + float(index) * 780.0, 560.0), Vector2(0.34, 0.34))
	for index: int in range(EXTRA_STRIPS.size()):
		_add_landmark(dressing, EXTRA_STRIPS[index], Vector2(240.0 + float(index) * (width - 480.0) / 4.0, 86.0), Vector2(0.26, 0.26))
	for index: int in range(BASE_STONES.size()):
		var stone_x: float = 90.0 + float(index) * ((width - 180.0) / float(BASE_STONES.size()))
		_add_landmark(dressing, BASE_ROOT % BASE_STONES[index], Vector2(stone_x, 648.0), Vector2(0.42, 0.42))
	for topper_index: int in range(1, 6):
		_add_landmark(dressing, TOPPER_ROOT % topper_index, Vector2(160.0 + float(topper_index) * 380.0, 612.0), Vector2(0.22, 0.22))


static func _dress_malkuth(art: Node2D, rect: Rect2, role: String, index: int) -> void:
	if role == "wall":
		_add_uniform_sprite(art, GRASS_ROOT % 13, rect.size.x, Vector2(0.0, 0.0))
		return
	var piece: int = 1 if role == "floor" else 6
	if role != "floor" and index % 3 == 2:
		piece = 7
	_tile_uniform(art, GRASS_ROOT % piece, rect)


static func _dress_malkuth_stage(dressing: Node2D, course: Dictionary) -> void:
	var width: float = float(course.get("width", 2680.0))
	_add_landmark(dressing, GRASS_ROOT % 12, Vector2(360.0, 150.0), Vector2(0.22, 0.22))
	_add_landmark(dressing, GRASS_ROOT % 14, Vector2(width * 0.48, 128.0), Vector2(0.18, 0.18))
	_add_landmark(dressing, GRASS_ROOT % 15, Vector2(width * 0.78, 156.0), Vector2(0.20, 0.20))
	_add_landmark(dressing, "res://assets/platforms/Mike_Platforms/sprites (5)/sprite-5-2.png", Vector2(width * 0.62, 92.0), Vector2(0.24, 0.24))


static func _tile_uniform(art: Node2D, path: String, rect: Rect2) -> void:
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var tex_size: Vector2 = texture.get_size()
	var tile_width: float = 148.0 if rect.size.x > 170.0 else rect.size.x
	var scale: float = tile_width / maxf(1.0, tex_size.x)
	var drawn_height: float = tex_size.y * scale
	var tiles: int = maxi(1, int(ceil(rect.size.x / tile_width)))
	var start_x: float = -rect.size.x * 0.5 + tile_width * 0.5
	for tile_index: int in range(tiles):
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = true
		sprite.scale = Vector2(scale, scale)
		sprite.position = Vector2(start_x + float(tile_index) * tile_width, -rect.size.y * 0.5 + drawn_height * 0.5)
		art.add_child(sprite)


static func _add_uniform_sprite(art: Node2D, path: String, target_width: float, offset: Vector2) -> void:
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.position = offset
	var scale: float = target_width / maxf(1.0, texture.get_size().x)
	sprite.scale = Vector2(scale, scale)
	art.add_child(sprite)


static func _dress_floor(art: Node2D, rect: Rect2, index: int, level: int) -> void:
	var strip_path: String = GRASS_ROOT % FLOOR_STRIPS[index % FLOOR_STRIPS.size()]
	if level == 2:
		strip_path = BASE_ROOT % BASE_LEDGES[index % BASE_LEDGES.size()]
	elif level >= 3 and index % 2 == 1:
		strip_path = EXTRA_STRIPS[index % EXTRA_STRIPS.size()]
	_add_fitted_sprite(art, strip_path, Vector2(rect.size.x, maxf(rect.size.y + 28.0, 52.0)), Vector2(0.0, 10.0), false)
	_add_fitted_sprite(art, TOPPER_ROOT % (1 + index % 5), Vector2(rect.size.x, 18.0), Vector2(0.0, -rect.size.y * 0.5 - 6.0), false)
	if index % 2 == 0:
		_add_fitted_sprite(art, _pillar_path(index), Vector2(36.0, 78.0), Vector2(-rect.size.x * 0.28, 48.0), false)


static func _dress_ledge(art: Node2D, rect: Rect2, index: int, level: int) -> void:
	var ledge_path: String = GRASS_ROOT % LEDGE_PIECES[index % LEDGE_PIECES.size()]
	if level == 2:
		ledge_path = BASE_ROOT % BASE_LEDGES[(index + 3) % BASE_LEDGES.size()]
	elif level == 4:
		ledge_path = GRASS_ROOT % LEDGE_PIECES[(index + 2) % LEDGE_PIECES.size()]
	_add_fitted_sprite(art, ledge_path, Vector2(rect.size.x + 18.0, maxf(46.0, rect.size.y + 28.0)), Vector2(0.0, 12.0), false)
	_add_fitted_sprite(art, TOPPER_ROOT % (1 + (index + level) % 5), Vector2(rect.size.x, 16.0), Vector2(0.0, -rect.size.y * 0.5 - 5.0), false)


static func _pillar_path(index: int) -> String:
	if index % 2 == 0:
		return GRASS_ROOT % PILLARS[0]
	return BASE_ROOT % BASE_PILLARS[index % BASE_PILLARS.size()]


static func _add_fitted_sprite(parent: Node2D, path: String, target_size: Vector2, offset: Vector2, key_black: bool) -> void:
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.position = offset
	var tex_size: Vector2 = texture.get_size()
	sprite.scale = Vector2(target_size.x / maxf(1.0, tex_size.x), target_size.y / maxf(1.0, tex_size.y))
	if key_black:
		var material := ShaderMaterial.new()
		material.shader = BLACK_KEY
		sprite.material = material
	parent.add_child(sprite)


static func _add_landmark(parent: Node2D, path: String, at: Vector2, scale: Vector2) -> void:
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = at
	sprite.scale = scale
	sprite.modulate = Color(1, 1, 1, 0.88)
	var material := ShaderMaterial.new()
	material.shader = BLACK_KEY
	sprite.material = material
	parent.add_child(sprite)
