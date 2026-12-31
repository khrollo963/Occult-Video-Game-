class_name MikeDragonArt
extends RefCounted

const SHEET_ROOT := "res://assets/enemies/mike_enemies/"
const VERDANT_SHEET := "res://assets/enemies/mike_enemies/Mike_Dragon_enemy.png"
const ANIMATIONS: Array[String] = ["idle", "walk", "hurt", "death", "bite", "breath", "fly"]
const SHEET_GRIDS: Dictionary = {
	"Mike_Dragon_enemy.png": Vector2i(4, 4),
	"earth_dragon_bite.png": Vector2i(2, 4),
	"earth_dragon_breath.png": Vector2i(3, 5),
	"earth_dragon_death.png": Vector2i(3, 4),
	"earth_dragon_fly.png": Vector2i(4, 4),
	"earth_dragon_hurt.png": Vector2i(2, 3),
	"earth_dragon_idle.png": Vector2i(3, 5),
	"earth_dragon_land.png": Vector2i(7, 8),
	"earth_dragon_roar.png": Vector2i(3, 4),
	"earth_dragon_tail_whip.png": Vector2i(2, 5),
	"earth_dragon_takeoff.png": Vector2i(5, 6),
	"earth_dragon_walk.png": Vector2i(3, 3),
	"fire_dragon_bite.png": Vector2i(2, 4),
	"fire_dragon_breath.png": Vector2i(3, 5),
	"fire_dragon_death.png": Vector2i(3, 4),
	"fire_dragon_fly.png": Vector2i(3, 3),
	"fire_dragon_hurt.png": Vector2i(2, 3),
	"fire_dragon_idle.png": Vector2i(4, 4),
	"fire_dragon_land.png": Vector2i(5, 5),
	"fire_dragon_roar.png": Vector2i(3, 4),
	"fire_dragon_tail_whip.png": Vector2i(2, 5),
	"fire_dragon_takeoff.png": Vector2i(5, 5),
	"fire_dragon_walk.png": Vector2i(4, 4),
	"ice_dragon_bite.png": Vector2i(2, 4),
	"ice_dragon_breath.png": Vector2i(3, 5),
	"ice_dragon_death.png": Vector2i(3, 4),
	"ice_dragon_fly.png": Vector2i(4, 4),
	"ice_dragon_hurt.png": Vector2i(2, 3),
	"ice_dragon_idle.png": Vector2i(3, 5),
	"ice_dragon_land.png": Vector2i(6, 8),
	"ice_dragon_roar.png": Vector2i(3, 4),
	"ice_dragon_tail_whip.png": Vector2i(2, 5),
	"ice_dragon_takeoff.png": Vector2i(6, 7),
	"ice_dragon_walk.png": Vector2i(3, 6),
	"lightning_dragon_bite.png": Vector2i(2, 4),
	"lightning_dragon_breath.png": Vector2i(3, 5),
	"lightning_dragon_death.png": Vector2i(3, 4),
	"lightning_dragon_fly.png": Vector2i(4, 4),
	"lightning_dragon_hurt.png": Vector2i(2, 3),
	"lightning_dragon_idle.png": Vector2i(3, 5),
	"lightning_dragon_land.png": Vector2i(7, 7),
	"lightning_dragon_roar.png": Vector2i(3, 4),
	"lightning_dragon_tail_whip.png": Vector2i(2, 5),
	"lightning_dragon_takeoff.png": Vector2i(5, 5),
	"lightning_dragon_walk.png": Vector2i(4, 4),
	"poison_dragon_bite.png": Vector2i(2, 4),
	"poison_dragon_breath.png": Vector2i(2, 7),
	"poison_dragon_death.png": Vector2i(3, 4),
	"poison_dragon_fly.png": Vector2i(3, 3),
	"poison_dragon_hurt.png": Vector2i(2, 3),
	"poison_dragon_idle.png": Vector2i(4, 4),
	"poison_dragon_land.png": Vector2i(5, 5),
	"poison_dragon_roar.png": Vector2i(3, 4),
	"poison_dragon_tail_whip.png": Vector2i(2, 5),
	"poison_dragon_takeoff.png": Vector2i(4, 4),
	"poison_dragon_walk.png": Vector2i(4, 4),
	"shadow_dragon_bite.png": Vector2i(2, 4),
	"shadow_dragon_breath.png": Vector2i(2, 7),
	"shadow_dragon_death.png": Vector2i(3, 4),
	"shadow_dragon_fly.png": Vector2i(4, 4),
	"shadow_dragon_hurt.png": Vector2i(2, 3),
	"shadow_dragon_idle.png": Vector2i(4, 4),
	"shadow_dragon_land.png": Vector2i(7, 6),
	"shadow_dragon_roar.png": Vector2i(3, 4),
	"shadow_dragon_tail_whip.png": Vector2i(2, 5),
	"shadow_dragon_takeoff.png": Vector2i(5, 5),
	"shadow_dragon_walk.png": Vector2i(3, 6),
}

static var _cache: Dictionary = {}
static var _keyed_cache: Dictionary = {}


static func is_dragon(enemy_type: String) -> bool:
	return enemy_type.ends_with("_dragon")


static func frames_for(enemy_type: String) -> SpriteFrames:
	if _cache.has(enemy_type):
		return _cache[enemy_type]
	var frames := SpriteFrames.new()
	if enemy_type == "verdant_dragon":
		_build_verdant_frames(frames)
	else:
		var prefix: String = enemy_type.replace("_dragon", "")
		for animation_name: String in ANIMATIONS:
			_add_sheet_animation(frames, animation_name, SHEET_ROOT + "%s_dragon_%s.png" % [prefix, animation_name], animation_name != "hurt" and animation_name != "death")
	_cache[enemy_type] = frames
	return frames


static func shot_color(enemy_type: String) -> Color:
	match enemy_type:
		"fire_dragon":
			return Color(1.0, 0.45, 0.12)
		"ice_dragon":
			return Color(0.55, 0.86, 1.0)
		"lightning_dragon":
			return Color(0.72, 0.62, 1.0)
		"poison_dragon":
			return Color(0.55, 0.92, 0.28)
		"shadow_dragon":
			return Color(0.62, 0.38, 0.92)
		"earth_dragon":
			return Color(0.78, 0.58, 0.28)
		"verdant_dragon":
			return Color(0.42, 0.92, 0.38)
		_:
			return Color(1.0, 0.82, 0.28)


static func _build_verdant_frames(frames: SpriteFrames) -> void:
	var texture: Texture2D = _keyed_texture(VERDANT_SHEET)
	var rects: Array[Rect2] = _slice_texture(texture, VERDANT_SHEET.get_file())
	_add_rects(frames, &"idle", texture, rects.slice(0, 4), true, 8.0)
	_add_rects(frames, &"walk", texture, rects.slice(4, 8), true, 11.0)
	_add_rects(frames, &"fly", texture, rects.slice(0, 8), true, 11.0)
	_add_rects(frames, &"breath", texture, rects.slice(8, 12), false, 12.0)
	_add_rects(frames, &"bite", texture, rects.slice(8, 12), false, 12.0)
	_add_rects(frames, &"hurt", texture, rects.slice(12, 14), false, 9.0)
	_add_rects(frames, &"death", texture, rects.slice(12, 16), false, 9.0)


static func _add_sheet_animation(frames: SpriteFrames, animation_name: String, path: String, loop: bool) -> void:
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = _keyed_texture(path)
	if texture == null:
		return
	var speed: float = 9.0 if animation_name == "idle" else (12.0 if animation_name == "walk" or animation_name == "fly" else 13.0)
	_add_rects(frames, StringName(animation_name), texture, _slice_texture(texture, path.get_file()), loop, speed)


static func _add_rects(frames: SpriteFrames, animation_name: StringName, texture: Texture2D, rects: Array, loop: bool, speed: float) -> void:
	if rects.is_empty():
		return
	if frames.has_animation(animation_name):
		frames.remove_animation(animation_name)
	frames.add_animation(animation_name)
	frames.set_animation_loop(animation_name, loop)
	frames.set_animation_speed(animation_name, speed)
	for rect: Variant in rects:
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = rect as Rect2
		atlas.filter_clip = true
		frames.add_frame(animation_name, atlas)


static func _keyed_texture(path: String) -> Texture2D:
	if _keyed_cache.has(path):
		return _keyed_cache[path]
	var source: Texture2D = load(path) as Texture2D
	if source == null:
		return null
	var image: Image = source.get_image()
	if image == null:
		_keyed_cache[path] = source
		return source
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	_flood_key_background(image)
	var keyed: ImageTexture = ImageTexture.create_from_image(image)
	_keyed_cache[path] = keyed
	return keyed


static func _flood_key_background(image: Image) -> void:
	var width: int = image.get_width()
	var height: int = image.get_height()
	var data: PackedByteArray = image.get_data()
	var visited := PackedByteArray()
	visited.resize(width * height)
	var queue := PackedInt32Array()
	for index: int in range(width * height):
		if data[index * 4 + 3] < 20:
			visited[index] = 1
			queue.append(index)
	var head: int = 0
	while head < queue.size():
		var index: int = queue[head]
		head += 1
		var x: int = index % width
		var y: int = floori(float(index) / float(width))
		for offset: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
			var nx: int = x + offset.x
			var ny: int = y + offset.y
			if nx < 0 or ny < 0 or nx >= width or ny >= height:
				continue
			var neighbor: int = ny * width + nx
			if visited[neighbor] == 1:
				continue
			var pixel: int = neighbor * 4
			var alpha: int = data[pixel + 3]
			var peak: int = maxi(data[pixel], maxi(data[pixel + 1], data[pixel + 2]))
			if alpha < 20 or peak <= 20:
				visited[neighbor] = 1
				queue.append(neighbor)
				if alpha >= 20:
					data[pixel + 3] = 0
	image.set_data(width, height, false, Image.FORMAT_RGBA8, data)


static func _slice_texture(texture: Texture2D, sheet_name: String) -> Array[Rect2]:
	var image: Image = texture.get_image()
	if image == null:
		return []
	if image.is_compressed():
		image.decompress()
	var grid: Vector2i = SHEET_GRIDS.get(sheet_name, Vector2i(4, 4))
	var rects: Array[Rect2] = []
	var width: int = image.get_width()
	var height: int = image.get_height()
	for row: int in range(grid.y):
		for col: int in range(grid.x):
			var x0: int = int(col * width / grid.x)
			var y0: int = int(row * height / grid.y)
			var x1: int = int((col + 1) * width / grid.x)
			var y1: int = int((row + 1) * height / grid.y)
			var rect := Rect2(x0, y0, x1 - x0, y1 - y0)
			if _cell_has_pixels(image, rect):
				rects.append(rect)
	return rects


static func _cell_has_pixels(image: Image, rect: Rect2) -> bool:
	var x0: int = int(rect.position.x)
	var y0: int = int(rect.position.y)
	var x1: int = mini(image.get_width(), int(rect.end.x))
	var y1: int = mini(image.get_height(), int(rect.end.y))
	for y: int in range(y0, y1, 2):
		for x: int in range(x0, x1, 2):
			var color: Color = image.get_pixel(x, y)
			if color.a > 0.08 and (color.r > 0.07 or color.g > 0.07 or color.b > 0.07):
				return true
	return false
