extends Node2D

const HUD_SCENE := preload("res://scenes/UI/hud.tscn")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const SceneNavigation := preload("res://scripts/scene_nav.gd")
const ParallaxSetupScript := preload("res://scripts/parallax_setup.gd")
const OBSTACLE_SCENE := preload("res://scenes/levels/Uriel/obstacle.tscn")
const OVERHEAD_SCENE := preload("res://scenes/levels/Uriel/obstacle_overhead.tscn")
const POWERUP_SCENE := preload("res://scenes/levels/Uriel/powerup_pickup.tscn")
const SALT_TOKEN_SCENE: PackedScene = preload("res://scenes/levels/Uriel/salt_token.tscn")
const LANE_X: Array[float] = [300.0, 640.0, 980.0]
const OVERHEAD_SPAWN_Y := 515.0
const GROUND_SPAWN_Y := 585.0

@export var base_scroll_speed := 320.0
@export var max_scroll_speed := 650.0

enum PowerUp { NONE, SHIELD, SLOW, MULTI }

@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var _settings: Node = get_node("/root/SettingsManager")
@onready var yuri: CharacterBody2D = $Yuri
@onready var hud_layer: CanvasLayer = $GameUI

var distance := 0.0
var scroll_speed := base_scroll_speed
var obstacle_timer := 1.5
var powerup_timer := 8.0
var _speed_multiplier := 1.0
var _obstacle_multiplier := 1.0
var combo_streak := 0
var score_multiplier := 1.0
var active_powerup := PowerUp.NONE
var powerup_time_left := 0.0
var shield_hits := 0
var run_time_seconds: float = 0.0
var near_miss_count: int = 0
var duck_chain_count: int = 0
var duck_chain_streak: int = 0
var _last_obstacle_type: String = ""
var _pattern_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var last_spawn_pattern: String = ""
var world_phase_timer: float = 0.0
var night_phase: bool = false
var salt_tokens: int = 0
var stage_index: int = 1
var stage_distance: float = 0.0
var token_timer: float = 2.2
var _combo_decay_timer: float = 0.0
var _hud_text: Label
var _lane_markers: Array[ColorRect] = []
var _visual_camera: Camera2D


func _ready() -> void:
	_pattern_rng.randomize()
	add_child(HUD_SCENE.instantiate())
	_add_mobile_controls()
	_add_parallax()
	_configure_background()
	_apply_background()
	_build_lane_environment()
	_build_hud()
	_apply_game_options()
	if not _settings.background_style_changed.is_connected(_on_background_style_changed):
		_settings.background_style_changed.connect(_on_background_style_changed)
	if not _settings.game_options_changed.is_connected(_on_game_options_changed):
		_settings.game_options_changed.connect(_on_game_options_changed)
	_game_manager.set_score(0)
	_game_manager.set_stat("Distance", 0)
	_game_manager.begin_run("yuri")


func _build_lane_environment() -> void:
	_visual_camera = Camera2D.new()
	_visual_camera.name = "StableRunnerCamera"
	_visual_camera.position = Vector2(640.0, 360.0)
	_visual_camera.position_smoothing_enabled = false
	add_child(_visual_camera)
	_visual_camera.make_current()
	var lane_background: Node2D = Node2D.new()
	lane_background.name = "TempleLaneWorld"
	lane_background.z_index = -2
	add_child(lane_background)
	for lane_index: int in range(3):
		var lane: ColorRect = ColorRect.new()
		lane.name = "Lane_%d" % lane_index
		lane.position = Vector2(LANE_X[lane_index] - 156.0, 210.0)
		lane.size = Vector2(312.0, 390.0)
		lane.color = Color(0.44, 0.29, 0.15, 0.25) if lane_index != 1 else Color(0.66, 0.45, 0.23, 0.30)
		lane_background.add_child(lane)
	for marker_x: float in [470.0, 810.0]:
		var marker: ColorRect = ColorRect.new()
		marker.position = Vector2(marker_x, 205.0)
		marker.size = Vector2(5.0, 395.0)
		marker.color = Color(0.91, 0.76, 0.52, 0.28)
		lane_background.add_child(marker)
		_lane_markers.append(marker)
	var ruins: Node2D = Node2D.new()
	ruins.name = "SaltRuins"
	ruins.z_index = -3
	add_child(ruins)
	for index: int in range(5):
		var pillar: ColorRect = ColorRect.new()
		pillar.position = Vector2(float(index) * 360.0 - 150.0, 170.0)
		pillar.size = Vector2(48.0, 265.0)
		pillar.color = Color(0.76, 0.58, 0.32, 0.72)
		ruins.add_child(pillar)
		var capital: ColorRect = ColorRect.new()
		capital.position = pillar.position + Vector2(-14.0, -22.0)
		capital.size = Vector2(76.0, 28.0)
		capital.color = Color(0.91, 0.72, 0.43, 0.8)
		ruins.add_child(capital)
	var salt_crystals: Node2D = Node2D.new()
	salt_crystals.name = "SaltCrystals"
	salt_crystals.z_index = -1
	add_child(salt_crystals)
	for index: int in range(16):
		var crystal: Polygon2D = Polygon2D.new()
		var x: float = float(index) * 180.0 + float((index * 83) % 100)
		var y: float = 565.0 + float((index * 47) % 28)
		crystal.polygon = PackedVector2Array([Vector2(0.0, 0.0), Vector2(11.0, -36.0), Vector2(22.0, 0.0)])
		crystal.position = Vector2(x, y)
		crystal.color = Color(0.95, 0.9, 0.74, 0.75)
		salt_crystals.add_child(crystal)
	var runner_ground: ColorRect = ColorRect.new()
	runner_ground.name = "SaltRoad"
	runner_ground.position = Vector2(0.0, 602.0)
	runner_ground.size = Vector2(1280.0, 38.0)
	runner_ground.color = Color(0.63, 0.44, 0.24, 1.0)
	runner_ground.z_index = -1
	add_child(runner_ground)


func _build_hud() -> void:
	_hud_text = Label.new()
	_hud_text.name = "RunnerHUD"
	_hud_text.position = Vector2(240.0, 12.0)
	_hud_text.size = Vector2(800.0, 44.0)
	_hud_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_text.add_theme_font_size_override("font_size", 30)
	_hud_text.add_theme_color_override("font_color", Color(1.0, 0.91, 0.69))
	hud_layer.add_child(_hud_text)
	_update_runner_hud()


func _update_runner_hud() -> void:
	if _hud_text == null:
		return
	var power_name: String = "SALT SHIELD" if active_powerup == PowerUp.SHIELD else ("SALT TIME" if active_powerup == PowerUp.SLOW else ("BULL RUSH x2" if active_powerup == PowerUp.MULTI else ""))
	var best_score: int = get_node("/root/ScoreManager").get_best("yuri")
	_hud_text.text = "DIST %06d   BEST %06d   COMBO x%d   SALT %d   TEMPLE %d   %s" % [int(distance), best_score, maxi(1, combo_streak), salt_tokens, stage_index, power_name]


func _add_mobile_controls() -> void:
	var controls: MobileControls = MOBILE_CONTROLS_SCENE.instantiate() as MobileControls
	controls.name = "MobileControls"
	controls.add_to_group("mobile_game_controls")
	add_child(controls)


func _configure_background() -> void:
	var gradient: ColorRect = $SimpleGradientBg.get_node("Gradient")
	gradient.top_color = Color(0.18, 0.42, 0.22, 1.0)
	gradient.bottom_color = Color(0.05, 0.18, 0.1, 1.0)


func _apply_background() -> void:
	_settings.apply_background(self, _settings.LEGACY_YURI)


func _apply_game_options() -> void:
	_speed_multiplier = _settings.yuri_scroll_speed
	_obstacle_multiplier = _settings.yuri_obstacle_rate


func _apply_yuri_world_phase() -> void:
	var gradient: ColorRect = $SimpleGradientBg.get_node("Gradient") as ColorRect
	if night_phase:
		gradient.top_color = Color(0.04, 0.05, 0.2, 1.0)
		gradient.bottom_color = Color(0.16, 0.05, 0.26, 1.0)
	else:
		gradient.top_color = Color(0.18, 0.42, 0.22, 1.0)
		gradient.bottom_color = Color(0.05, 0.18, 0.1, 1.0)
	var tree_a: ColorRect = $SkyOverlay/TreeA
	var tree_b: ColorRect = $SkyOverlay/TreeB
	tree_a.color = Color(0.06, 0.08, 0.16, 1.0) if night_phase else Color(0.12, 0.28, 0.1, 1.0)
	tree_b.color = Color(0.08, 0.06, 0.17, 1.0) if night_phase else Color(0.1, 0.24, 0.08, 1.0)


func _process(delta: float) -> void:
	if yuri.is_dead:
		return

	var slow_factor := 0.65 if active_powerup == PowerUp.SLOW else 1.0
	var effective_base := base_scroll_speed * _speed_multiplier * slow_factor
	scroll_speed = minf(effective_base + distance * 0.02, max_scroll_speed * _speed_multiplier)
	run_time_seconds += delta
	stage_distance += scroll_speed * delta
	_combo_decay_timer += delta
	if _combo_decay_timer >= 5.0 and combo_streak > 0:
		_combo_decay_timer = 0.0
		combo_streak = maxi(0, combo_streak - 1)
	world_phase_timer += delta
	if world_phase_timer >= 22.0:
		world_phase_timer = 0.0
		night_phase = not night_phase
		_apply_yuri_world_phase()
	var next_stage: int = 1 + floori(distance / 5000.0)
	if next_stage != stage_index:
		stage_index = next_stage
		_transition_stage()
	var gained := scroll_speed * delta * score_multiplier
	distance += gained
	if combo_streak > 0:
		combo_streak += 1
	var display_score := int(distance)
	_game_manager.set_score(display_score)
	_game_manager.set_stat("Combo", combo_streak)
	handle_spawns(delta)
	handle_powerups(delta)
	_update_obstacle_speeds()
	_update_lane_visuals(delta)
	_update_runner_hud()


func _update_lane_visuals(delta: float) -> void:
	for marker: ColorRect in _lane_markers:
		marker.position.x -= scroll_speed * delta * 0.18
		if marker.position.x < -100.0:
			marker.position.x += 1080.0


func _transition_stage() -> void:
	var stage_colors: Array[Color] = [Color(0.18, 0.42, 0.22, 1.0), Color(0.55, 0.32, 0.14, 1.0), Color(0.28, 0.22, 0.52, 1.0)]
	var selected: Color = stage_colors[(stage_index - 1) % stage_colors.size()]
	var gradient: ColorRect = $SimpleGradientBg.get_node("Gradient") as ColorRect
	gradient.top_color = selected.lightened(0.18)
	gradient.bottom_color = selected.darkened(0.48)
	get_node("/root/AudioManager").play_sfx("level_complete")
	var camera: Camera2D = _visual_camera
	if camera != null:
		var tween: Tween = create_tween()
		tween.tween_property(camera, "zoom", Vector2(1.06, 1.06), 0.18)
		tween.tween_property(camera, "zoom", Vector2.ONE, 0.35)
	_update_runner_hud()


func _update_obstacle_speeds() -> void:
	for obstacle: Node in get_tree().get_nodes_in_group("yuri_obstacles"):
		if obstacle.has_method("set_runner_speed"):
			obstacle.set_runner_speed(scroll_speed)
	for obstacle: Node in get_tree().get_nodes_in_group("yuri_overhead_obstacles"):
		if obstacle.has_method("set_runner_speed"):
			obstacle.set_runner_speed(scroll_speed)


func handle_powerups(delta: float) -> void:
	if active_powerup != PowerUp.NONE:
		powerup_time_left -= delta
		if powerup_time_left <= 0.0:
			active_powerup = PowerUp.NONE
			score_multiplier = 1.0
			shield_hits = 0
	powerup_timer -= delta
	if powerup_timer <= 0.0:
		_spawn_powerup_pickup()
		powerup_timer = randf_range(10.0, 16.0)


func _spawn_powerup_pickup() -> void:
	var pickup := POWERUP_SCENE.instantiate()
	var lane_heights: Array[float] = [GROUND_SPAWN_Y, GROUND_SPAWN_Y, GROUND_SPAWN_Y]
	pickup.position = Vector2(1350.0, lane_heights[_pattern_rng.randi_range(0, 2)])
	pickup.speed = scroll_speed
	if pickup.has_method("set_game"):
		pickup.set_game(self)
	add_child(pickup)


func collect_powerup() -> void:
	_apply_random_powerup()


func collect_salt_token() -> void:
	salt_tokens += 1
	distance += 50.0
	_game_manager.set_score(int(distance))
	get_node("/root/AudioManager").play_sfx("pickup")
	if salt_tokens % 5 == 0:
		active_powerup = PowerUp.SHIELD
		shield_hits = 1
		powerup_time_left = 8.0
		yuri.salt_boost_time = 8.0
	_update_runner_hud()


func spawn_salt_token() -> Node2D:
	var token: Node2D = SALT_TOKEN_SCENE.instantiate() as Node2D
	token.position = Vector2(1350.0, GROUND_SPAWN_Y - 50.0)
	token.setup(self, scroll_speed)
	add_child(token)
	return token


func _apply_random_powerup() -> void:
	var roll := randi() % 3
	match roll:
		0:
			active_powerup = PowerUp.SHIELD
			shield_hits = 1
			powerup_time_left = 12.0
			yuri.salt_boost_time = 8.0
		1:
			active_powerup = PowerUp.SLOW
			powerup_time_left = 5.0
			yuri.salt_boost_time = 8.0
		2:
			active_powerup = PowerUp.MULTI
			score_multiplier = 2.0
			powerup_time_left = 8.0
			yuri.salt_boost_time = 8.0
	get_node("/root/AudioManager").play_sfx("pickup")


func register_duck_chain() -> void:
	duck_chain_count += 1
	duck_chain_streak += 1
	if duck_chain_streak >= 3:
		duck_chain_streak = 0
		distance += 50.0
		_game_manager.set_score(int(distance))
		_game_manager.set_stat("Duck Chain x%d" % duck_chain_count, combo_streak)
		get_node("/root/AudioManager").play_sfx("pickup")


func register_near_miss() -> void:
	near_miss_count += 1
	combo_streak += 1
	_combo_decay_timer = 0.0
	var bonus: int = 25 * mini(combo_streak, 12)
	distance += bonus
	_game_manager.set_score(int(distance))
	_game_manager.set_stat("Combo", combo_streak)
	get_node("/root/AudioManager").play_sfx("pickup")


func register_obstacle_dodged(obstacle_position: Vector2) -> void:
	const DODGE_BONUS: int = 100
	distance += DODGE_BONUS * mini(maxi(combo_streak, 1), 5)
	combo_streak += 1
	_combo_decay_timer = 0.0
	_game_manager.set_score(int(distance))
	_game_manager.set_stat("Combo", combo_streak)
	_show_dodge_popup(obstacle_position, DODGE_BONUS)


func _show_dodge_popup(world_position: Vector2, points: int) -> void:
	var popup: Label = Label.new()
	popup.text = "+%d" % points
	popup.add_theme_color_override("font_color", Color(1.0, 0.88, 0.24, 1.0))
	popup.add_theme_color_override("font_shadow_color", Color(0.1, 0.05, 0.0, 1.0))
	popup.add_theme_constant_override("shadow_offset_x", 2)
	popup.add_theme_constant_override("shadow_offset_y", 2)
	popup.add_theme_font_size_override("font_size", 30)
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.position = world_position + Vector2(-36.0, -45.0)
	popup.top_level = true
	popup.modulate.a = 0.0
	popup.z_index = 20
	add_child(popup)
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(popup, "position:y", popup.position.y - 60.0, 0.65)
	tween.tween_property(popup, "modulate:a", 1.0, 0.08)
	tween.chain().tween_property(popup, "modulate:a", 0.0, 0.55).set_delay(0.22)
	tween.chain().tween_callback(popup.queue_free)


func register_hit() -> void:
	combo_streak = 0
	near_miss_count = 0
	duck_chain_streak = 0
	if active_powerup == PowerUp.SHIELD and shield_hits > 0:
		shield_hits -= 1
		if shield_hits <= 0:
			active_powerup = PowerUp.NONE
		return
	yuri.take_damage(1)


func handle_spawns(delta: float) -> void:
	token_timer -= delta
	if token_timer <= 0.0:
		_spawn_token_formation()
		token_timer = _pattern_rng.randf_range(4.2, 6.5)
	obstacle_timer -= delta * _obstacle_multiplier
	if obstacle_timer > 0.0:
		return
	spawn_obstacle()
	obstacle_timer = next_obstacle_interval() / _obstacle_multiplier


func _spawn_token_formation() -> void:
	var lane_y: float = GROUND_SPAWN_Y
	for index: int in range(4):
		var token: Node2D = SALT_TOKEN_SCENE.instantiate() as Node2D
		token.position = Vector2(1350.0 + float(index) * 72.0, lane_y)
		token.setup(self, scroll_speed)
		add_child(token)


func next_obstacle_interval() -> float:
	var difficulty: float = clampf(distance / 12000.0, 0.0, 1.0)
	var slowest: float = lerpf(3.2, 2.45, difficulty)
	var fastest: float = lerpf(4.2, 3.1, difficulty)
	return _pattern_rng.randf_range(slowest, fastest)


func choose_spawn_pattern() -> String:
	var roll: float = _pattern_rng.randf()
	var chosen: String = "ground"
	if roll < 0.30:
		chosen = "ground"
	elif roll < 0.57:
		chosen = "overhead"
	elif roll < 0.73:
		chosen = "double_ground"
	elif roll < 0.89:
		chosen = "ground_overhead"
	else:
		chosen = "lane_block"
	if chosen == _last_obstacle_type and chosen not in ["ground_overhead", "lane_block"]:
		if chosen == "ground":
			chosen = "overhead"
		elif chosen == "overhead":
			chosen = "ground"
		else:
			chosen = "ground"
	if _last_obstacle_type == "overhead":
		chosen = "ground"
	_last_obstacle_type = chosen
	last_spawn_pattern = chosen
	return chosen


func spawn_obstacle() -> void:
	var pattern: String = choose_spawn_pattern()
	match pattern:
		"overhead":
			spawn_overhead_obstacle()
		"double_ground":
			spawn_ground_obstacle()
			spawn_ground_obstacle(1680.0)
		"ground_overhead":
			spawn_ground_obstacle()
			spawn_overhead_obstacle(1780.0)
		"lane_block":
			_spawn_lane_formation()
		_:
			spawn_ground_obstacle()


func _spawn_lane_formation() -> void:
	var safe_lane: int = _pattern_rng.randi_range(0, 2)
	for lane_index: int in range(3):
		if lane_index == safe_lane:
			continue
		var lane_y: float = GROUND_SPAWN_Y
		var obstacle: Area2D = OBSTACLE_SCENE.instantiate() as Area2D
		obstacle.position = Vector2(1350.0, lane_y)
		obstacle.set_meta("lane", lane_index)
		obstacle.set_meta("lane_block", true)
		obstacle.scale = Vector2(1.25, 1.25)
		obstacle.speed = scroll_speed
		obstacle.set_game(self)
		add_child(obstacle)


func _lane_from_y(spawn_y: float) -> int:
	if spawn_y < 490.0:
		return 0
	if spawn_y > 545.0:
		return 2
	return 1


func spawn_ground_obstacle(spawn_x: float = 1350.0, spawn_y: float = GROUND_SPAWN_Y) -> void:
	var obstacle: Area2D = OBSTACLE_SCENE.instantiate() as Area2D
	obstacle.position = Vector2(spawn_x, spawn_y)
	obstacle.set_meta("lane", _lane_from_y(spawn_y))
	obstacle.set_meta("lane_block", false)
	obstacle.scale = Vector2(1.25, 1.25)
	obstacle.speed = scroll_speed
	if obstacle.has_method("set_game"):
		obstacle.set_game(self)
	add_child(obstacle)


func spawn_overhead_obstacle(spawn_x: float = 1350.0) -> void:
	var obstacle: Area2D = OVERHEAD_SCENE.instantiate() as Area2D
	obstacle.position = Vector2(spawn_x, OVERHEAD_SPAWN_Y)
	obstacle.scale = Vector2(1.5, 1.5)
	obstacle.speed = scroll_speed
	if obstacle.has_method("set_game"):
		obstacle.set_game(self)
	add_child(obstacle)


func _on_background_style_changed(_style: String) -> void:
	_apply_background()


func _on_game_options_changed() -> void:
	_apply_game_options()


func _on_back_to_menu_pressed() -> void:
	SceneNavigation.go("res://scenes/UI/main_menu.tscn")


func get_player_position() -> Vector2:
	return yuri.global_position


func get_run_metadata() -> Dictionary:
	return {
		"distance": int(distance),
		"duration_seconds": int(run_time_seconds),
		"near_misses": near_miss_count,
		"duck_chains": duck_chain_count,
		"duck_chain_streak": duck_chain_streak,
	}


func _add_parallax() -> void:
	var colors: Array[Color] = [
		Color(0.35, 0.12, 0.35, 0.5),
		Color(0.2, 0.45, 0.22, 0.45),
	]
	var bg: ParallaxBackground = ParallaxSetupScript.new()
	bg.layer_colors = colors
	add_child(bg)
	move_child(bg, 1)
