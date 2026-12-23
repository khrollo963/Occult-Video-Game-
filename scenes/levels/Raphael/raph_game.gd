extends Node2D

const HUD_SCENE := preload("res://scenes/UI/hud.tscn")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const PLATFORM_SCENE := preload("res://scenes/levels/Raphael/raph_platform.tscn")
const SceneNavigation := preload("res://scripts/scene_nav.gd")
const ParallaxSetupScript := preload("res://scripts/parallax_setup.gd")

const HEIGHT_MILESTONES := {
	500: "Yesod",
	1500: "Hod",
	3000: "Netzach",
	5000: "Tiphereth",
}

@export var platform_count := 18
@export var min_platform_gap := 42.0
@export var max_platform_gap := 66.0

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


func _ready() -> void:
	rng.randomize()
	camera.make_current()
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
	_stars.z_index = -5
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
		star.position = Vector2(rng.randf_range(20.0, 1260.0), rng.randf_range(-2000.0, 680.0))
		star.color = [Color(0.78, 0.93, 1.0, 0.9), Color(1.0, 0.86, 0.55, 0.9), Color(0.8, 0.72, 1.0, 0.9)][index % 3]
		_stars.add_child(star)





func _add_mobile_controls() -> void:
	var controls: MobileControls = MOBILE_CONTROLS_SCENE.instantiate() as MobileControls
	controls.name = "MobileControls"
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
	_spawn_platform(Vector2(640.0, 620.0), "normal")
	for i in platform_count:
		_spawn_platform_above()


func _spawn_platform_above() -> void:
	var min_gap := min_platform_gap * gap_multiplier
	var max_gap := max_platform_gap * gap_multiplier
	spawn_cursor_y -= rng.randf_range(min_gap, max_gap)
	var x := rng.randf_range(120.0, 1160.0)
	var roll := rng.randf()
	var kind := "normal"
	if roll > 0.95:
		kind = "spring"
	elif roll > 0.94:
		kind = "golden"
	elif roll > 0.88:
		kind = "crumble"
	elif roll > 0.78:
		kind = "spike"
	elif roll > 0.65:
		kind = "moving"
	_spawn_platform(Vector2(x, spawn_cursor_y), kind)


func _spawn_platform(pos: Vector2, kind: String) -> void:
	var platform := PLATFORM_SCENE.instantiate()
	platform.position = pos
	platforms.add_child(platform)
	if platform.has_method("setup"):
		platform.setup(kind)


func _process(_delta: float) -> void:
	if player.is_dead:
		return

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
	var bg: ParallaxBackground = ParallaxSetupScript.new()
	bg.layer_colors = colors
	add_child(bg)
	move_child(bg, 1)
