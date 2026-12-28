extends Node2D

const HUD_SCENE := preload("res://scenes/UI/hud.tscn")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const PLATFORM_SCENE := preload("res://scenes/levels/Raphael/raph_platform.tscn")
const JUMP_PAD_SCENE: PackedScene = preload("res://scenes/levels/Raphael/jump_pad.tscn")
const CHALICE_SCENE: PackedScene = preload("res://scenes/levels/Raphael/chalice.tscn")
const SceneNavigation := preload("res://scripts/scene_nav.gd")
const ParallaxSetupScript := preload("res://scripts/parallax_setup.gd")

const HEIGHT_MILESTONES := {
	500: "Yesod",
	1500: "Hod",
	3000: "Netzach",
	5000: "Tiphereth",
}

@export var platform_count := 40
@export var min_platform_gap := 82.0
@export var max_platform_gap := 108.0
@export var hazard_platform_chance: float = 0.12
@export var platform_branch_chance: float = 1.0
@export var branch_min_offset: float = 150.0
@export var branch_max_offset: float = 230.0
@export_range(0.0, 1.0, 0.01) var jump_pad_chance: float = 0.09
@export var chalice_spawn_chance: float = 0.10
@export var chalice_min_distance: float = 360.0

@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var _settings: Node = get_node("/root/SettingsManager")
@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var platforms: Node2D = $Platforms

var highest_y := 0.0
var peak_height: int = 0
var spawn_cursor_y := 0.0
var gap_multiplier := 1.0
var rng := RandomNumberGenerator.new()
var _milestones_reached: Dictionary = {}
var _stars: Node2D
var last_platform_x: float = 640.0
var _last_chalice_y: float = -10000.0
var _route_spawn_history: Dictionary = {}


func _ready() -> void:
	add_to_group("raph_game")
	rng.randomize()
	camera.make_current()
	camera.limit_left = -10000
	camera.limit_right = 10000
	_add_cosmic_stars()
	add_child(HUD_SCENE.instantiate())
	_add_mobile_controls()
	_add_parallax()
	_configure_background()
	_apply_background()
	_apply_game_options()
	if not _settings.background_style_changed.is_connected(_on_background_style_changed):
		_settings.background_style_changed.connect(_on_background_style_changed)
	if not _settings.game_options_changed.is_connected(_on_game_options_changed):
		_settings.game_options_changed.connect(_on_game_options_changed)
	_game_manager.set_score(0)
	_game_manager.set_stat("Height", 0)
	_game_manager.begin_run("raph")
	_spawn_starting_platforms()


func _add_cosmic_stars() -> void:
	_stars = Node2D.new()
	_stars.name = "CosmicStars"
	_stars.z_index = -10
	add_child(_stars)
	for index: int in 150:
		var star: Polygon2D = Polygon2D.new()
		var radius: float = rng.randf_range(1.0, 3.0)
		if index % 12 == 0:
			radius = rng.randf_range(4.0, 7.0)
		star.polygon = PackedVector2Array([
			Vector2(0.0, -radius), Vector2(radius * 0.25, -radius * 0.25),
			Vector2(radius, 0.0), Vector2(radius * 0.25, radius * 0.25),
			Vector2(0.0, radius), Vector2(-radius * 0.25, radius * 0.25),
			Vector2(-radius, 0.0), Vector2(-radius * 0.25, -radius * 0.25),
		])
		star.position = Vector2(rng.randf_range(-5000.0, 5000.0), rng.randf_range(-2000.0, 680.0))
		star.color = [Color(0.78, 0.93, 1.0, 0.9), Color(1.0, 0.86, 0.55, 0.9), Color(0.8, 0.72, 1.0, 0.9)][index % 3]
		_stars.add_child(star)





func _add_mobile_controls() -> void:
	var controls: MobileControls = MOBILE_CONTROLS_SCENE.instantiate() as MobileControls
	controls.name = "MobileControls"
	controls.set_profile("raph")
	controls.add_to_group("mobile_game_controls")
	add_child(controls)


func _configure_background() -> void:
	var gradient: ColorRect = $SimpleGradientBg.get_node("Gradient")
	gradient.top_color = Color(0.98, 0.92, 0.72, 1.0)
	gradient.bottom_color = Color(0.92, 0.78, 0.55, 1.0)


func _apply_background() -> void:
	_settings.apply_background(self, _settings.LEGACY_RAPH)


func _apply_game_options() -> void:
	gap_multiplier = _settings.raph_platform_gap


func _spawn_starting_platforms() -> void:
	spawn_cursor_y = 620.0
	last_platform_x = 640.0
	_spawn_platform(Vector2(last_platform_x, spawn_cursor_y), "normal")
	for i: int in platform_count:
		_spawn_platform_above()


func _spawn_platform_above() -> void:
	var min_gap: float = min_platform_gap * gap_multiplier
	var max_gap: float = max_platform_gap * gap_multiplier
	var gap: float = minf(rng.randf_range(min_gap, max_gap), 110.0)
	spawn_cursor_y -= gap
	var horizontal_reach: float = 120.0
	var x_min: float = maxf(-4000.0, last_platform_x - horizontal_reach)
	var x_max: float = minf(4000.0, last_platform_x + horizontal_reach)
	var primary_x: float = clampf(last_platform_x + rng.randf_range(-horizontal_reach, horizontal_reach), x_min, x_max)
	var kind: String = _roll_platform_kind()
	if kind == "spike":
		kind = "normal"
	_spawn_platform(Vector2(primary_x, spawn_cursor_y), kind)
	var route_key: int = roundi(spawn_cursor_y / 80.0)
	var route_xs: Array[float] = [primary_x]
	var route_ys: Array[float] = [spawn_cursor_y]
	_route_spawn_history[route_key] = route_xs
	var branch_side: float = -1.0 if rng.randf() < 0.5 else 1.0
	var branch_offsets: Array[float] = [rng.randf_range(branch_min_offset, branch_max_offset), rng.randf_range(branch_min_offset, branch_max_offset)]
	for branch_index: int in range(2):
		var side: float = branch_side if branch_index == 0 else -branch_side
		var branch_x: float = clampf(primary_x + side * branch_offsets[branch_index], -3900.0, 3900.0)
		var branch_y: float = spawn_cursor_y + rng.randf_range(34.0, 58.0)
		var branch_kind: String = _roll_platform_kind()
		if branch_kind == "spike":
			branch_kind = "normal"
		_spawn_platform(Vector2(branch_x, branch_y), branch_kind)
		route_xs.append(branch_x)
		route_ys.append(branch_y)
	var route_choice: int = rng.randi_range(0, route_xs.size() - 1)
	last_platform_x = route_xs[route_choice]
	spawn_cursor_y = route_ys[route_choice]
	if rng.randf() < jump_pad_chance:
		_spawn_jump_pad(Vector2(primary_x, spawn_cursor_y - 22.0))
	if rng.randf() < chalice_spawn_chance and absf(spawn_cursor_y - _last_chalice_y) >= chalice_min_distance:
		_spawn_chalice(Vector2(clampf(primary_x + rng.randf_range(-110.0, 110.0), -3900.0, 3900.0), spawn_cursor_y - rng.randf_range(35.0, 90.0)))


func _roll_platform_kind() -> String:
	var roll: float = rng.randf()
	if roll < 0.035:
		return "spring"
	if roll < 0.075:
		return "golden"
	if roll < 0.15:
		return "crumble"
	if roll < 0.15 + hazard_platform_chance:
		return "spike"
	if roll < 0.52:
		return "moving"
	return "normal"


func _spawn_jump_pad(pos: Vector2) -> void:
	var pad: StaticBody2D = JUMP_PAD_SCENE.instantiate() as StaticBody2D
	pad.position = pos
	platforms.add_child(pad)


func _spawn_chalice(pos: Vector2) -> void:
	var chalice: Area2D = CHALICE_SCENE.instantiate() as Area2D
	chalice.position = pos
	add_child(chalice)
	chalice.z_index = 5
	_last_chalice_y = pos.y


func play_jump_pad_effect(_position: Vector2) -> void:
	get_node("/root/VfxManager").spawn("pickup_burst", player.global_position)


func _spawn_platform(pos: Vector2, kind: String) -> void:
	var platform := PLATFORM_SCENE.instantiate()
	platform.position = pos
	platforms.add_child(platform)
	if platform.has_method("setup"):
		platform.setup(kind)


func _process(_delta: float) -> void:
	if player.is_dead:
		return

	camera.global_position.x = player.global_position.x
	if player.global_position.y < camera.global_position.y:
		camera.global_position.y = player.global_position.y

	if player.global_position.y > camera.global_position.y + 420.0:
		player.die()
		return

	var player_height := int(maxf(0.0, 620.0 - player.global_position.y))
	peak_height = maxi(peak_height, player_height)
	_game_manager.set_score(peak_height)
	_game_manager.set_stat("Height", player_height)
	_check_milestone(player_height)

	if player.global_position.y < highest_y:
		highest_y = player.global_position.y

	while spawn_cursor_y > player.global_position.y - 720.0:
		_spawn_platform_above()

	_cleanup_platforms()


func _check_milestone(height: int) -> void:
	for threshold in [500, 1500, 3000, 5000]:
		if height < threshold or _milestones_reached.has(threshold):
			continue
		_milestones_reached[threshold] = true
		_game_manager.set_stat("Plane", threshold)
		var gradient: ColorRect = $SimpleGradientBg.get_node("Gradient")
		gradient.top_color = Color(0.98 - threshold * 0.0001, 0.92, 0.72, 1.0)


func _cleanup_platforms() -> void:
	var cutoff := player.global_position.y + 820.0
	for child in platforms.get_children():
		if child.global_position.y > cutoff:
			child.queue_free()


func _on_background_style_changed(_style: String) -> void:
	_apply_background()


func _on_game_options_changed() -> void:
	_apply_game_options()


func _on_back_to_menu_pressed() -> void:
	SceneNavigation.go("res://scenes/UI/main_menu.tscn")


func get_player_position() -> Vector2:
	return player.global_position


func get_run_metadata() -> Dictionary:
	return {"height": peak_height}


func _add_parallax() -> void:
	var colors: Array[Color] = [
		Color(0.98, 0.92, 0.72, 0.45),
		Color(0.92, 0.78, 0.55, 0.35),
	]
	var bg: ParallaxSetup = ParallaxSetupScript.new() as ParallaxSetup
	bg.layer_colors = colors
	bg.cloud_sky_mode = "day"
	add_child(bg)
	move_child(bg, 1)
