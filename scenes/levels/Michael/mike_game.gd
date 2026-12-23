extends Node2D

const HUD_SCENE := preload("res://scenes/UI/hud.tscn")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const SceneNavigator := preload("res://scripts/scene_nav.gd")
const ParallaxSetupScript := preload("res://scripts/parallax_setup.gd")
const ENEMY_SCENE := preload("res://scenes/levels/Michael/enemy.tscn")
const GOAL_SCENE := preload("res://scenes/levels/Michael/level_goal.tscn")

const LEVELS: Array[Dictionary] = [
	{"name": "Malkuth", "color": Color(0.20, 0.72, 0.30), "theme": "Grounding — learn to move, jump, and fight."},
	{"name": "Yesod", "color": Color(0.58, 0.30, 0.82), "theme": "Foundation — discover a hidden route."},
	{"name": "Hod", "color": Color(0.95, 0.48, 0.16), "theme": "Splendor — solve a simple switch puzzle."},
	{"name": "Netzach", "color": Color(0.18, 0.65, 0.34), "theme": "Endurance — cross a longer hazard course."},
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
var _level_completed: bool = false


func _ready() -> void:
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
	if not _settings.game_options_changed.is_connected(_on_game_options_changed):
		_settings.game_options_changed.connect(_on_game_options_changed)
	_game_manager.mike_level = clampi(_game_manager.mike_level, 1, LEVELS.size())
	_goal_x = 1180.0
	var level_data: Dictionary = LEVELS[_game_manager.mike_level - 1]
	_game_manager.set_stat("Level", _game_manager.mike_level)
	status_label.text = "%02d / 10  •  %s\n%s" % [_game_manager.mike_level, level_data.name, level_data.theme]
	status_label.add_theme_color_override("font_color", level_data.color)
	_score_mgr.set_mike_level(_game_manager.mike_level)
	_configure_background(level_data.color)
	_spawn_enemies()
	_spawn_goal()
	_game_manager.begin_run("mike")


func _spawn_enemies() -> void:
	_clear_enemies()
	var count := mini(_settings.mike_enemy_count + (_game_manager.mike_level - 1), 8)
	var spawn_points := [
		Vector2(520, 560), Vector2(820, 560), Vector2(980, 430),
		Vector2(680, 430), Vector2(1100, 560), Vector2(400, 560),
		Vector2(900, 430), Vector2(1050, 430),
	]
	for i in count:
		var enemy := ENEMY_SCENE.instantiate()
		enemy.global_position = spawn_points[i % spawn_points.size()]
		if i % 3 == 1:
			enemy.enemy_type = "runner"
		add_child(enemy)
		_enemies.append(enemy)


func _clear_enemies() -> void:
	for enemy in _enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	_enemies.clear()


func _spawn_goal() -> void:
	if is_instance_valid(level_goal):
		level_goal.queue_free()
	level_goal = GOAL_SCENE.instantiate()
	level_goal.global_position = Vector2(_goal_x, 560)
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


func _add_mobile_controls() -> void:
	var controls: MobileControls = MOBILE_CONTROLS_SCENE.instantiate() as MobileControls
	controls.name = "MobileControls"
	controls.add_to_group("mobile_game_controls")
	add_child(controls)


func _apply_background() -> void:
	_settings.apply_background(self, _settings.LEGACY_MIKE)


func _on_background_style_changed(_style: String) -> void:
	_apply_background()


func _on_game_options_changed() -> void:
	if not _level_completed:
		_spawn_enemies()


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


func _add_parallax() -> void:
	var colors: Array[Color] = [
		Color(0.05, 0.08, 0.22, 0.8),
		Color(0.08, 0.12, 0.28, 0.6),
	]
	var bg := ParallaxSetupScript.new()
	bg.layer_colors = colors
	add_child(bg)
	move_child(bg, 1)
