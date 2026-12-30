extends Node2D

const HUD_SCENE := preload("res://scenes/UI/hud.tscn")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const SceneNavigator := preload("res://scripts/scene_nav.gd")
const ParallaxSetupScript := preload("res://scripts/parallax_setup.gd")
const MIKE_ENEMY_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_enemy.tscn")
const MysteryBlockScript: Script = preload("res://scenes/levels/Michael/mystery_block.gd")
const MikeEnvironmentScript: Script = preload("res://scenes/levels/Michael/mike_environment.gd")
const GOAL_SCENE := preload("res://scenes/levels/Michael/level_goal.tscn")
const MikeStages := preload("res://scenes/levels/Michael/mike_stages.gd")
const MikePlatformArtScript := preload("res://scenes/levels/Michael/mike_platform_art.gd")
const MikeHeartScript: Script = preload("res://scenes/levels/Michael/mike_heart.gd")

const LEVELS: Array[Dictionary] = [
	{"name": "Malkuth", "color": Color(0.55, 0.31, 0.13), "theme": "Grounding — climb right, turn left across the ridge, then choose the canopy or the wide low road."},
	{"name": "Yesod", "color": Color(0.58, 0.30, 0.82), "theme": "Foundation — ice and shadow dragons circle the seal. Jump above it."},
	{"name": "Hod", "color": Color(0.95, 0.48, 0.16), "theme": "Splendor — fire and lightning dragons guard the seal."},
	{"name": "Netzach", "color": Color(0.18, 0.65, 0.34), "theme": "Endurance — poison dragons and a verdant wyrm hold the canopy."},
	{"name": "Tiphereth", "color": Color(0.95, 0.78, 0.20), "theme": "Beauty — balance combat and traversal."},
	{"name": "Gevurah", "color": Color(0.82, 0.20, 0.22), "theme": "Strength — face a tougher enemy trial."},
	{"name": "Chesed", "color": Color(0.20, 0.50, 0.90), "theme": "Mercy — use a safer alternate path."},
	{"name": "Binah", "color": Color(0.09, 0.08, 0.14), "theme": "Understanding — uncover a secret passage."},
	{"name": "Chokmah", "color": Color(0.92, 0.93, 0.98), "theme": "Wisdom — master the movement challenge."},
	{"name": "Keter", "color": Color(0.84, 0.55, 0.95), "theme": "Crown — final rainbow ascent (work in progress)."},
]
const RAINBOW: Array[Color] = [
	Color(0.95, 0.20, 0.25), Color(1.0, 0.55, 0.16), Color(0.98, 0.85, 0.20),
	Color(0.25, 0.78, 0.34), Color(0.18, 0.58, 0.95), Color(0.50, 0.30, 0.88),
]
const FINAL_GRADIENT_SHADER: Shader = preload("res://assets/ui/gradient_bg.gdshader")

@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var _settings: Node = get_node("/root/SettingsManager")
@onready var _score_mgr: Node = get_node("/root/ScoreManager")
@onready var mike: CharacterBody2D = $Mike
@onready var status_label: Label = $StatusLabel
@onready var next_level_button: Button = $GameUI/NextLevelButton

var level_goal: Area2D
var _enemies: Array[Node] = []
var _goal_x := 1180.0
var _goal_y := 525.0
var _death_y := -1.0
var _level_completed: bool = false
var _platform_root: Node2D = null
var _gate: StaticBody2D = null
var _route_beacons: Node2D
var _level_enemy_counts: Array[Dictionary] = [
	{"earth_dragon": 2, "sorcerer": 1},
	{"ice_dragon": 2, "shadow_dragon": 2, "sorcerer": 1},
	{"fire_dragon": 2, "lightning_dragon": 2, "sorcerer": 1},
	{"poison_dragon": 2, "verdant_dragon": 1, "sorcerer": 1},
	{"earth_dragon": 2, "fire_dragon": 1, "sorcerer": 1},
	{"ice_dragon": 2, "lightning_dragon": 1, "sorcerer": 1},
	{"poison_dragon": 2, "shadow_dragon": 1, "sorcerer": 1},
	{"verdant_dragon": 2, "earth_dragon": 1, "sorcerer": 1},
	{"fire_dragon": 2, "shadow_dragon": 1, "sorcerer": 2},
	{"verdant_dragon": 2, "lightning_dragon": 1, "sorcerer": 2},
]


func _ready() -> void:
	_install_mike_tileset()
	var advancing: bool = _game_manager.mike_advance_level
	if not advancing:
		_game_manager.mike_level = 1
		_game_manager.set_score(0)
	else:
		_game_manager.mike_advance_level = false

	add_child(HUD_SCENE.instantiate())
	_add_mobile_controls()
	_add_parallax()
	_apply_background()
	if not _settings.background_style_changed.is_connected(_on_background_style_changed):
		_settings.background_style_changed.connect(_on_background_style_changed)
	_game_manager.mike_level = clampi(_game_manager.mike_level, 1, LEVELS.size())
	_goal_x = 1180.0
	_build_labyrinth(_game_manager.mike_level)
	_apply_level_platform_palette(_game_manager.mike_level)
	_paint_course_tiles(_game_manager.mike_level)
	var level_data: Dictionary = LEVELS[_game_manager.mike_level - 1]
	_game_manager.set_stat("Level", _game_manager.mike_level)
	status_label.text = "%02d / 10  •  %s" % [_game_manager.mike_level, level_data.name]
	status_label.add_theme_color_override("font_color", level_data.color)
	_score_mgr.set_mike_level(_game_manager.mike_level)
	_configure_background(level_data.color)
	_spawn_enemies()
	_spawn_mystery_blocks()
	_spawn_hearts()
	_spawn_goal()
	_game_manager.begin_run("mike")


func _install_mike_tileset() -> void:
	var terrain: TileMapLayer = TileMapLayer.new()
	terrain.name = "MikeTileTerrain"
	terrain.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	terrain.tile_set = MikeEnvironmentScript.create_tileset()
	terrain.z_index = 3
	terrain.collision_enabled = false
	add_child(terrain)
	var source_id: int = terrain.tile_set.get_source_id(0)
	var course: Dictionary = MikeStages.course_for(_game_manager.mike_level)
	if course.is_empty():
		for cell_x: int in range(80):
			for cell_y: int in range(41, 45):
				var ground_tile_x: int = 0 if cell_x == 0 else (15 if cell_x == 79 else 1 + cell_x % 14)
				terrain.set_cell(Vector2i(cell_x, cell_y), source_id, Vector2i(ground_tile_x, 3))
		for cell_x: int in [30, 31, 32, 48, 49, 50, 60, 61, 62]:
			for cell_y: int in range(38, 41):
				terrain.set_cell(Vector2i(cell_x, cell_y), source_id, Vector2i(cell_x % 16, 2))
		for cell_x: int in range(0, 80, 8):
			for cell_y: int in range(8, 38, 8):
				var crystal_x: int = cell_x + ((cell_y * 3) % 6)
				terrain.set_cell(Vector2i(crystal_x, cell_y), source_id, Vector2i((crystal_x + cell_y) % 16, 1))
	_retire_scene_blockers(not course.is_empty())


func _apply_level_platform_palette(level: int) -> void:
	var level_color: Color = LEVELS[clampi(level - 1, 0, LEVELS.size() - 1)].color
	for platform: Node in _platform_root.get_children() if _platform_root != null else []:
		var visual: ColorRect = platform.get_node_or_null("ColorRect") as ColorRect
		if visual == null:
			continue
		var role: String = str(platform.get_meta("role", "platform"))
		match role:
			"floor":
				visual.color = level_color.darkened(0.42)
			"wall":
				visual.color = level_color.darkened(0.62)
			_:
				visual.color = level_color.darkened(0.12)
		var lip: ColorRect = platform.get_node_or_null("Lip") as ColorRect
		if lip != null:
			lip.color = level_color.lightened(0.28)


func _retire_scene_blockers(use_custom_floor: bool) -> void:
	for node_name: String in ["Platform", "Platform 2", "StaticBody2D"]:
		var blocker: StaticBody2D = get_node_or_null(node_name) as StaticBody2D
		if blocker == null:
			continue
		blocker.visible = false
		blocker.collision_layer = 0
	var ground: StaticBody2D = get_node_or_null("Ground") as StaticBody2D
	if ground == null:
		return
	ground.visible = false
	if use_custom_floor:
		ground.collision_layer = 0


func _add_maze_wall(wall: StaticBody2D, wall_size: Vector2) -> void:
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = wall_size
	collision.shape = shape
	wall.add_child(collision)
	var visual: ColorRect = ColorRect.new()
	visual.position = -wall_size * 0.5
	visual.size = wall_size
	visual.color = Color(0.55, 0.31, 0.13, 1.0)
	wall.add_child(visual)
	add_child(wall)


func _build_labyrinth(level: int) -> void:
	var old_root: Node = get_node_or_null("LabyrinthPlatforms")
	if old_root != null:
		old_root.queue_free()
	_platform_root = Node2D.new()
	_platform_root.name = "LabyrinthPlatforms"
	add_child(_platform_root)
	var course: Dictionary = MikeStages.course_for(level)
	var layout: Array[Rect2] = _labyrinth_layout_for_level(level)
	for index: int in layout.size():
		var platform: StaticBody2D = _add_solid(layout[index], "platform")
		platform.name = "MalkuthPlatform_%d" % index
		MikePlatformArtScript.dress_solid(platform, layout[index], "platform", index, level)
	if course.is_empty():
		_goal_x = 1180.0
		_goal_y = 525.0
		_death_y = -1.0
		return
	var floor_index: int = 0
	for entry: Variant in course.get("floors", []):
		var floor_rect: Rect2 = entry as Rect2
		var floor_body: StaticBody2D = _add_solid(floor_rect, "floor")
		MikePlatformArtScript.dress_solid(floor_body, floor_rect, "floor", floor_index, level)
		floor_index += 1
	var wall_index: int = 0
	for entry: Variant in course.get("walls", []):
		var wall_rect: Rect2 = entry as Rect2
		var seal: StaticBody2D = _add_solid(wall_rect, "wall")
		seal.name = "SealWall"
		MikePlatformArtScript.dress_solid(seal, wall_rect, "wall", wall_index, level)
		wall_index += 1
	_goal_x = course.goal.x
	_goal_y = course.goal.y
	_death_y = float(course.death_y)
	_fit_stage(float(course.width))
	if course.has("gate"):
		_gate = _add_solid(course.gate as Rect2, "wall")
		_gate.name = "HodGate"
		MikePlatformArtScript.dress_solid(_gate, course.gate as Rect2, "wall", 3, level)
		_build_seal(course.switch_at as Vector2)
	for entry: Variant in course.get("marks", []):
		var mark: Dictionary = entry
		_add_mark(mark.at as Vector2, str(mark.text))
	_build_route_beacons(course)
	_build_distant_landmarks(course, level)
	MikePlatformArtScript.dress_stage(_platform_root, course, level)


func _build_route_beacons(course: Dictionary) -> void:
	_route_beacons = Node2D.new()
	_route_beacons.name = "RouteBeacons"
	_route_beacons.z_index = 4
	_platform_root.add_child(_route_beacons)
	for entry: Variant in course.get("beacons", []):
		var beacon: Dictionary = entry
		var marker: Node2D = _make_beacon(str(beacon.get("label", "")), str(beacon.get("kind", "")))
		marker.position = beacon.at as Vector2
		_route_beacons.add_child(marker)


func _build_distant_landmarks(course: Dictionary, level: int) -> void:
	var landmarks: Node2D = Node2D.new()
	landmarks.name = "DistantLandmarks"
	landmarks.z_index = -1
	_platform_root.add_child(landmarks)
	var width: float = float(course.width)
	var base_y: float = 535.0
	var landmark_color: Color = Color(0.28, 0.16, 0.08, 0.28)
	if level == 2:
		landmark_color = Color(0.22, 0.12, 0.38, 0.30)
	elif level == 3:
		landmark_color = Color(0.32, 0.16, 0.06, 0.26)
	for index: int in range(8):
		var x: float = 220.0 + float(index) * (width - 440.0) / 7.0
		var radius: float = 60.0 + float((index * 29) % 55)
		var peak: Polygon2D = Polygon2D.new()
		if level == 2:
			peak.polygon = PackedVector2Array([
				Vector2(-radius * 0.28, base_y), Vector2(-radius * 0.22, base_y - radius * 1.15),
				Vector2(radius * 0.22, base_y - radius * 1.15), Vector2(radius * 0.28, base_y),
			])
		else:
			peak.polygon = PackedVector2Array([
				Vector2(-radius, base_y), Vector2(-radius * 0.25, base_y - radius * 0.82),
				Vector2(0, base_y - radius * 0.52), Vector2(radius * 0.42, base_y - radius),
				Vector2(radius, base_y),
			])
		peak.position = Vector2(x, 0)
		peak.color = landmark_color
		landmarks.add_child(peak)


func _make_beacon(label_text: String, kind: String) -> Node2D:
	var beacon: Node2D = Node2D.new()
	beacon.name = "RouteBeacon_%s" % kind
	beacon.set_meta("beacon_kind", kind)
	var halo: Polygon2D = Polygon2D.new()
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in range(12):
		var angle: float = TAU * float(index) / 12.0
		points.append(Vector2(cos(angle), sin(angle)) * (14.0 if index % 2 == 0 else 8.0))
	halo.polygon = points
	halo.color = Color(0.98, 0.79, 0.30, 0.92) if kind == "secret" else Color(0.42, 0.92, 0.74, 0.92)
	beacon.add_child(halo)
	var label: Label = Label.new()
	label.text = label_text
	label.position = Vector2(-70, -42)
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.75))
	beacon.add_child(label)
	return beacon


func course_for_level(level: int) -> Dictionary:
	return MikeStages.course_for(level)


func _add_solid(rect: Rect2, role: String) -> StaticBody2D:
	var body: StaticBody2D = StaticBody2D.new()
	body.position = rect.get_center()
	body.collision_layer = 1
	body.collision_mask = 0
	body.z_index = 3 if role == "wall" else 2
	body.set_meta("role", role)
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = rect.size
	collision.shape = shape
	body.add_child(collision)
	var visual: ColorRect = ColorRect.new()
	visual.name = "ColorRect"
	visual.position = -rect.size * 0.5
	visual.size = rect.size
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body.add_child(visual)
	if role != "wall":
		var lip: ColorRect = ColorRect.new()
		lip.name = "Lip"
		lip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lip.position = visual.position
		lip.size = Vector2(rect.size.x, 5)
		body.add_child(lip)
	_platform_root.add_child(body)
	return body


func _fit_stage(width: float) -> void:
	var camera: Camera2D = mike.get_node("Camera2D") as Camera2D
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(width)
	camera.limit_bottom = 720
	var edge: StaticBody2D = get_node_or_null("Invisi Wall") as StaticBody2D
	if edge != null:
		edge.position.x = width - 16.0


func _build_seal(at: Vector2) -> void:
	var seal: Area2D = Area2D.new()
	seal.name = "HodSeal"
	seal.position = at
	seal.collision_layer = 0
	seal.collision_mask = 2
	seal.z_index = 4
	var collision: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(64, 36)
	collision.shape = shape
	collision.position = Vector2(0, -18)
	seal.add_child(collision)
	var pad: ColorRect = ColorRect.new()
	pad.name = "SealPad"
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.position = Vector2(-32, -14)
	pad.size = Vector2(64, 14)
	pad.color = Color(0.96, 0.82, 0.28)
	seal.add_child(pad)
	seal.body_entered.connect(_on_seal_entered.bind(pad))
	_platform_root.add_child(seal)


func _on_seal_entered(body: Node2D, pad: ColorRect) -> void:
	if body.name != "Mike" or _level_completed:
		return
	pad.color = Color(0.45, 0.9, 0.48)
	if is_instance_valid(_gate):
		_gate.queue_free()
		_gate = null
		status_label.text = "The seal breaks. Both routes are open."
	else:
		status_label.text = "Seal touched — the upper balcony is yours."
	get_node("/root/AudioManager").play_sfx("pickup")


func _add_mark(at: Vector2, text: String) -> void:
	var mark: Label = Label.new()
	mark.text = text
	mark.position = at
	mark.z_index = 6
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.add_theme_font_size_override("font_size", 18)
	mark.add_theme_color_override("font_color", Color(1.0, 0.97, 0.84))
	mark.add_theme_color_override("font_shadow_color", Color(0.04, 0.06, 0.12, 0.95))
	mark.add_theme_constant_override("shadow_offset_x", 2)
	mark.add_theme_constant_override("shadow_offset_y", 2)
	_platform_root.add_child(mark)


func _labyrinth_layout_for_level(level: int) -> Array[Rect2]:
	var course: Dictionary = MikeStages.course_for(level)
	if not course.is_empty():
		var authored: Array[Rect2] = []
		for entry: Variant in course.platforms:
			authored.append(entry as Rect2)
		return authored
	var layouts: Array[Array] = [
		[Rect2(250, 500, 190, 26), Rect2(490, 430, 190, 26), Rect2(730, 360, 190, 26), Rect2(970, 290, 190, 26), Rect2(120, 425, 120, 20), Rect2(610, 300, 140, 20), Rect2(1060, 160, 120, 20)],
		[Rect2(250, 500, 190, 26), Rect2(490, 420, 190, 26), Rect2(730, 340, 190, 26), Rect2(970, 270, 190, 26), Rect2(120, 420, 130, 20), Rect2(620, 290, 150, 20), Rect2(1080, 145, 130, 20)],
		[Rect2(250, 500, 190, 26), Rect2(490, 410, 190, 26), Rect2(730, 320, 190, 26), Rect2(970, 250, 190, 26), Rect2(120, 410, 140, 20), Rect2(610, 275, 160, 20), Rect2(1080, 130, 140, 20)],
		[Rect2(250, 500, 190, 26), Rect2(490, 400, 190, 26), Rect2(730, 300, 190, 26), Rect2(970, 230, 190, 26), Rect2(120, 400, 150, 20), Rect2(630, 260, 170, 20), Rect2(1080, 110, 150, 20)],
		[Rect2(250, 500, 190, 26), Rect2(490, 390, 190, 26), Rect2(730, 280, 190, 26), Rect2(970, 210, 190, 26)],
		[Rect2(250, 500, 190, 26), Rect2(490, 380, 190, 26), Rect2(730, 260, 190, 26), Rect2(970, 190, 190, 26)],
		[Rect2(250, 500, 190, 26), Rect2(490, 370, 190, 26), Rect2(730, 240, 190, 26), Rect2(970, 170, 190, 26)],
		[Rect2(250, 500, 190, 26), Rect2(490, 360, 190, 26), Rect2(730, 220, 190, 26), Rect2(970, 150, 190, 26)],
		[Rect2(250, 500, 190, 26), Rect2(490, 350, 190, 26), Rect2(730, 200, 190, 26), Rect2(970, 130, 190, 26)],
		[Rect2(250, 500, 190, 26), Rect2(490, 340, 190, 26), Rect2(730, 180, 190, 26), Rect2(970, 110, 190, 26)],
	]
	var selected_layout: Array[Rect2] = []
	for entry: Variant in layouts[clampi(level - 1, 0, layouts.size() - 1)]:
		selected_layout.append(entry as Rect2)
	return selected_layout


func _spawn_enemies() -> void:
	_clear_enemies()
	var course: Dictionary = MikeStages.course_for(_game_manager.mike_level)
	if not course.is_empty():
		for entry: Variant in course.enemies:
			var spec: Dictionary = entry
			var enemy: CharacterBody2D = MIKE_ENEMY_SCENE.instantiate() as CharacterBody2D
			enemy.enemy_type = str(spec.type)
			enemy.global_position = spec.at as Vector2
			if spec.has("health"):
				enemy.set_meta("stage_health", int(spec.health))
			if spec.has("speed"):
				enemy.set_meta("stage_speed", float(spec.speed))
			if spec.has("behavior"):
				enemy.set_meta("stage_behavior", str(spec.behavior))
			if spec.has("patrol"):
				enemy.set_meta("patrol_lock", float(spec.patrol))
			enemy.z_index = 4
			add_child(enemy)
			_enemies.append(enemy)
		return
	var counts: Dictionary = _level_enemy_counts[clampi(_game_manager.mike_level - 1, 0, _level_enemy_counts.size() - 1)]
	var placements: Dictionary = {
		"earth_dragon": [Vector2(520, 460), Vector2(760, 330), Vector2(1010, 240), Vector2(400, 500)],
		"fire_dragon": [Vector2(520, 460), Vector2(760, 330)],
		"ice_dragon": [Vector2(520, 420), Vector2(760, 300)],
		"lightning_dragon": [Vector2(760, 330), Vector2(1010, 240)],
		"poison_dragon": [Vector2(520, 460), Vector2(900, 330)],
		"shadow_dragon": [Vector2(640, 300), Vector2(980, 240)],
		"verdant_dragon": [Vector2(700, 260), Vector2(1040, 220)],
		"sorcerer": [Vector2(900, 230)],
	}
	for type_name: String in ["earth_dragon", "fire_dragon", "ice_dragon", "lightning_dragon", "poison_dragon", "shadow_dragon", "verdant_dragon", "sorcerer"]:
		var count: int = int(counts.get(type_name, 0))
		var points: Array = placements[type_name]
		for index: int in count:
			var enemy: CharacterBody2D = MIKE_ENEMY_SCENE.instantiate() as CharacterBody2D
			enemy.enemy_type = type_name
			enemy.global_position = points[index % points.size()]
			add_child(enemy)
			_enemies.append(enemy)


func _clear_enemies() -> void:
	for enemy in _enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	_enemies.clear()


func _spawn_hearts() -> void:
	var course: Dictionary = MikeStages.course_for(_game_manager.mike_level)
	if course.is_empty() or not course.has("hearts"):
		return
	for entry: Variant in course.hearts:
		var heart: Area2D = MikeHeartScript.new() as Area2D
		heart.global_position = entry as Vector2
		add_child(heart)


func _spawn_mystery_blocks() -> void:
	var course: Dictionary = MikeStages.course_for(_game_manager.mike_level)
	if course.is_empty() or not course.has("mystery_blocks"):
		return
	for index: int in range(course.mystery_blocks.size()):
		var block: StaticBody2D = MysteryBlockScript.new() as StaticBody2D
		var pos: Vector2 = course.mystery_blocks[index]
		block.global_position = pos
		block.z_index = 4
		add_child(block)


func _mystery_block_height(level: int, index: int) -> float:
	var course: Dictionary = MikeStages.course_for(level)
	if course.is_empty() or not course.has("mystery_blocks"):
		return 120.0
	var blocks: Array = course.mystery_blocks
	var block_position: Vector2 = blocks[clampi(index, 0, blocks.size() - 1)]
	return block_position.y

func _spawn_goal() -> void:
	if is_instance_valid(level_goal):
		level_goal.queue_free()
	level_goal = GOAL_SCENE.instantiate()
	level_goal.z_index = 4
	level_goal.global_position = Vector2(_goal_x, _goal_y)
	add_child(level_goal)
	level_goal.level_completed.connect(_on_level_completed)


func _configure_background(level_color: Color) -> void:
	var gradient: ColorRect = $SimpleGradientBg.get_node("Gradient")
	if not gradient.material is ShaderMaterial:
		gradient.material = ShaderMaterial.new()
	var background_material: ShaderMaterial = gradient.material
	background_material.shader = FINAL_GRADIENT_SHADER
	background_material.set_shader_parameter("rainbow_mode", _game_manager.mike_level == LEVELS.size())
	if _game_manager.mike_level != LEVELS.size():
		background_material.set_shader_parameter("top_color", level_color.lightened(0.16))
		background_material.set_shader_parameter("bottom_color", level_color.darkened(0.68))
	gradient.material = background_material
	_tint_sky_overlay(level_color)


func _add_mobile_controls() -> void:
	var controls: MobileControls = MOBILE_CONTROLS_SCENE.instantiate() as MobileControls
	controls.name = "MobileControls"
	controls.set_profile("mike")
	controls.add_to_group("mobile_game_controls")
	add_child(controls)


func _apply_background() -> void:
	_settings.apply_background(self, _settings.LEGACY_MIKE)


func _on_background_style_changed(_style: String) -> void:
	_apply_background()


func _on_level_completed() -> void:
	if _level_completed:
		return
	_level_completed = true
	if is_instance_valid(level_goal):
		level_goal.set_deferred("monitoring", false)
	var completed_level: int = _game_manager.mike_level
	status_label.text = "Level Complete!  •  %s" % str(LEVELS[completed_level - 1].name)
	var bonus: int = 1000 * completed_level
	_game_manager.set_score(_game_manager.get_score() + bonus)
	mike.set_physics_process(false)
	mike.velocity = Vector2.ZERO
	next_level_button.text = "Complete Mike's Quest" if completed_level == LEVELS.size() else "Next Level  →"
	next_level_button.visible = true
	get_node("/root/AudioManager").play_sfx("level_complete")


func _on_next_level_pressed() -> void:
	if _game_manager.mike_level >= LEVELS.size():
		_game_manager.mike_level = 1
		_game_manager.mike_advance_level = false
		_game_manager.end_run("mike", _game_manager.get_score())
		_game_manager.show_game_over()
		get_tree().current_scene.add_child(preload("res://scenes/UI/gameover.tscn").instantiate())
		return
	_game_manager.mike_level += 1
	_game_manager.mike_advance_level = true
	get_tree().reload_current_scene()


func _on_back_to_menu_pressed() -> void:
	_game_manager.mike_level = 1
	_game_manager.mike_advance_level = false
	_game_manager.set_score(0)
	SceneNavigator.go("res://scenes/UI/main_menu.tscn")


func get_player_position() -> Vector2:
	return mike.global_position


func _physics_process(_delta: float) -> void:
	if _death_y < 0.0 or _level_completed or mike.is_dead:
		return
	if mike.global_position.y > _death_y:
		mike.die()


func _paint_course_tiles(level: int) -> void:
	var terrain: TileMapLayer = get_node_or_null("MikeTileTerrain") as TileMapLayer
	if terrain == null or terrain.tile_set == null:
		return
	var course: Dictionary = MikeStages.course_for(level)
	if course.is_empty():
		return
	terrain.clear()
	return
	var source_id: int = terrain.tile_set.get_source_id(0)
	for entry: Variant in course.get("floors", []):
		_paint_rect_tiles(terrain, source_id, entry as Rect2, 3)
	for entry: Variant in course.get("platforms", []):
		_paint_rect_tiles(terrain, source_id, entry as Rect2, 2)
	for entry: Variant in course.get("walls", []):
		_paint_rect_tiles(terrain, source_id, entry as Rect2, 1)
	if course.has("gate"):
		_paint_rect_tiles(terrain, source_id, course.gate as Rect2, 1)
	var level_color: Color = LEVELS[clampi(level - 1, 0, LEVELS.size() - 1)].color
	terrain.modulate = level_color.lightened(0.35)


func _paint_rect_tiles(terrain: TileMapLayer, source_id: int, rect: Rect2, atlas_row: int) -> void:
	var start_x: int = int(floor(rect.position.x / 16.0))
	var start_y: int = int(floor(rect.position.y / 16.0))
	var columns: int = maxi(1, int(ceil(rect.size.x / 16.0)))
	var rows: int = maxi(1, int(ceil(rect.size.y / 16.0)))
	for column: int in range(columns):
		for row: int in range(rows):
			var atlas_x: int = 0 if column == 0 else (15 if column == columns - 1 else 1 + (column % 14))
			terrain.set_cell(Vector2i(start_x + column, start_y + row), source_id, Vector2i(atlas_x, atlas_row))


func _tint_sky_overlay(level_color: Color) -> void:
	var far_hill: ColorRect = get_node_or_null("SkyOverlay/HillFar") as ColorRect
	var near_hill: ColorRect = get_node_or_null("SkyOverlay/HillNear") as ColorRect
	if far_hill != null:
		far_hill.color = level_color.darkened(0.55)
	if near_hill != null:
		near_hill.color = level_color.darkened(0.38)


func _add_parallax() -> void:
	var colors: Array[Color] = [
		Color(0.05, 0.08, 0.22, 0.8),
		Color(0.08, 0.12, 0.28, 0.6),
	]
	var bg: ParallaxSetup = ParallaxSetupScript.new() as ParallaxSetup
	bg.layer_colors = colors
	bg.cloud_sky_mode = "night" if _game_manager.mike_level in [2, 6, 8] else "day"
	bg.layer = -10
	add_child(bg)
	move_child(bg, 1)
