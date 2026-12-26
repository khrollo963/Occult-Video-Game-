extends Node2D

const HUD_SCENE := preload("res://scenes/UI/hud.tscn")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const SceneNavigation := preload("res://scripts/scene_nav.gd")
const ParallaxSetupScript := preload("res://scripts/parallax_setup.gd")
const CameraShake := preload("res://scripts/camera_shake.gd")

@onready var _settings: Node = get_node("/root/SettingsManager")
@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var spawner: Node = $Spawner

var _camera: Camera2D
var apples_missed: int = 0
var shots_fired: int = 0
var shots_hit: int = 0
var demon_kill_bonus: int = 100


func _ready() -> void:
	add_to_group("gabe_game")
	add_child(HUD_SCENE.instantiate())
	_add_mobile_controls()
	_add_parallax()
	_configure_background()
	_apply_background()
	_add_back_button()
	_add_shake_camera()
	if not _settings.background_style_changed.is_connected(_on_background_style_changed):
		_settings.background_style_changed.connect(_on_background_style_changed)
	if spawner.has_method("apply_spawn_rate"):
		spawner.apply_spawn_rate(_settings.gabe_spawn_rate)
	if not _settings.game_options_changed.is_connected(_on_game_options_changed):
		_settings.game_options_changed.connect(_on_game_options_changed)
	_game_manager.set_score(0)
	_game_manager.set_stat("Wave", 1)
	_game_manager.begin_run("gabe")


func _process(delta: float) -> void:
	if spawner.has_method("handle_collectibles"):
		spawner.handle_collectibles(delta)
	if spawner.has_method("get_wave"): 
		_game_manager.set_stat("Wave", spawner.get_wave())


var demons_defeated: int = 0


func record_apple_missed() -> void:
	apples_missed += 1


func record_shot_fired() -> void:
	shots_fired += 1


func record_shot_hit() -> void:
	shots_hit += 1


func get_run_metadata() -> Dictionary:
	var gabe: Node = get_node_or_null("Gabe")
	var apples_collected: int = int(gabe.get("collectibles")) if gabe != null else 0
	return {"demons_defeated": demons_defeated, "demon_kill_bonus": demon_kill_bonus, "apples_collected": apples_collected, "apples_missed": apples_missed, "shots_fired": shots_fired, "shots_hit": shots_hit}


func award_demon_kill() -> void:
	demons_defeated += 1
	# Gabe owns the run score; adding it only to the HUD gets overwritten.
	var gabe: Node = get_node_or_null("Gabe")
	if gabe != null:
		gabe.add_score(demon_kill_bonus)
	_game_manager.set_stat("Demons", demons_defeated)
	if spawner.has_method("reset_demon_spawn_timer"):
		spawner.reset_demon_spawn_timer()


func _add_shake_camera() -> void:
	_camera = Camera2D.new()
	_camera.name = "ShakeCamera"
	_camera.position = get_viewport_rect().size * 0.5
	add_child(_camera)
	_camera.make_current()
	get_node("/root/EventBus").camera_shake_requested.connect(_on_camera_shake_requested)


func _on_camera_shake_requested(strength: float, duration: float) -> void:
	CameraShake.shake(_camera, strength, duration)


func _add_mobile_controls() -> void:
	var controls: MobileControls = MOBILE_CONTROLS_SCENE.instantiate() as MobileControls
	controls.name = "MobileControls"
	controls.set_profile("gabe")
	controls.add_to_group("mobile_game_controls")
	add_child(controls)


func _configure_background() -> void:
	var gradient: ColorRect = $SimpleGradientBg.get_node("Gradient")
	gradient.top_color = Color(0.45, 0.75, 0.98, 1.0)
	gradient.bottom_color = Color(0.05, 0.35, 0.85, 1.0)


func _apply_background() -> void:
	_settings.apply_background(self, _settings.LEGACY_GABE)


func _add_back_button() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 2
	var button := Button.new()
	button.text = "Back to Menu"
	button.position = Vector2(16, 56)
	button.theme = preload("res://assets/ui/arcade_theme.tres")
	button.pressed.connect(_on_back_to_menu_pressed)
	ui.add_child(button)
	add_child(ui)


func _on_game_options_changed() -> void:
	if spawner.has_method("apply_spawn_rate"):
		spawner.apply_spawn_rate(_settings.gabe_spawn_rate)


func _on_background_style_changed(_style: String) -> void:
	_apply_background()


func _on_back_to_menu_pressed() -> void:
	SceneNavigation.go("res://scenes/UI/main_menu.tscn")


func get_player_position() -> Vector2:
	var player := get_node_or_null("Gabe")
	if player:
		return player.global_position
	return Vector2.ZERO


func _add_parallax() -> void:
	var colors: Array[Color] = [
		Color(0.12, 0.18, 0.42, 0.55),
		Color(0.22, 0.32, 0.58, 0.4),
	]
	var bg: ParallaxSetup = ParallaxSetupScript.new() as ParallaxSetup
	bg.layer_colors = colors
	bg.cloud_sky_mode = "day"
	bg.layer = -10
	add_child(bg)
	move_child(bg, 1)
