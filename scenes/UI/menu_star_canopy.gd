extends Control

## Detailed starry canopy for the main menu purple sky.

var _stars: Array[Dictionary] = []
var _nebulae: Array[Dictionary] = []
var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rebuild()
	resized.connect(_rebuild)
	set_process(true)
	call_deferred("_rebuild")


func star_count() -> int:
	return _stars.size()


func _rebuild() -> void:
	_stars.clear()
	_nebulae.clear()
	var canvas: Vector2 = size
	if canvas.x < 8.0 or canvas.y < 8.0:
		var viewport_size: Vector2 = get_viewport_rect().size
		canvas = viewport_size if viewport_size.x >= 8.0 and viewport_size.y >= 8.0 else Vector2(1280, 720)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41721
	_nebulae = [
		{"at": Vector2(canvas.x * 0.22, canvas.y * 0.18), "radius": 150.0, "color": Color(0.62, 0.42, 0.92, 0.10)},
		{"at": Vector2(canvas.x * 0.58, canvas.y * 0.12), "radius": 190.0, "color": Color(0.38, 0.28, 0.78, 0.09)},
		{"at": Vector2(canvas.x * 0.84, canvas.y * 0.24), "radius": 130.0, "color": Color(0.78, 0.52, 0.96, 0.08)},
	]
	for index: int in range(110):
		var travel: float = float(index) / 109.0
		var band_x: float = travel * canvas.x + rng.randf_range(-18.0, 18.0)
		var band_y: float = canvas.y * 0.10 + travel * canvas.y * 0.28 + rng.randf_range(-54.0, 54.0)
		_stars.append(_make_star(rng, Vector2(band_x, band_y), false, true))
	for _index: int in range(170):
		var point := Vector2(rng.randf() * canvas.x, rng.randf() * canvas.y * 0.78)
		_stars.append(_make_star(rng, point, false, false))
	for _index: int in range(22):
		var bright := Vector2(rng.randf_range(24.0, canvas.x - 24.0), rng.randf_range(18.0, canvas.y * 0.62))
		_stars.append(_make_star(rng, bright, true, false))
	queue_redraw()


func _make_star(rng: RandomNumberGenerator, at: Vector2, bright: bool, milky: bool) -> Dictionary:
	var warmth: float = rng.randf()
	var color := Color(0.86, 0.90, 1.0) if warmth < 0.55 else Color(1.0, 0.94, 0.78)
	if warmth > 0.86:
		color = Color(0.78, 0.84, 1.0)
	var radius: float = rng.randf_range(2.1, 3.4) if bright else rng.randf_range(0.7, 1.7 if milky else 1.45)
	return {
		"at": at,
		"radius": radius,
		"color": color,
		"base": rng.randf_range(0.55, 0.95) if bright else rng.randf_range(0.28, 0.78),
		"twinkle": rng.randf_range(1.1, 2.8),
		"phase": rng.randf() * TAU,
		"bright": bright,
	}


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for nebula: Dictionary in _nebulae:
		draw_circle(nebula.at as Vector2, float(nebula.radius), nebula.color as Color)
	for star: Dictionary in _stars:
		var pulse: float = 0.62 + 0.38 * sin(_time * float(star.twinkle) + float(star.phase))
		var color: Color = star.color as Color
		color.a = float(star.base) * pulse
		var at: Vector2 = star.at as Vector2
		var radius: float = float(star.radius)
		if bool(star.bright):
			var glow := color
			glow.a *= 0.28
			draw_circle(at, radius * 2.6, glow)
			draw_line(at + Vector2(-radius * 3.4, 0.0), at + Vector2(radius * 3.4, 0.0), color, 1.2)
			draw_line(at + Vector2(0.0, -radius * 3.4), at + Vector2(0.0, radius * 3.4), color, 1.2)
		draw_circle(at, radius, color)
