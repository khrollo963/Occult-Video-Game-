extends Node2D

const HUD_SCENE := preload("res://scenes/UI/hud.tscn")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const SceneNavigation := preload("res://scripts/scene_nav.gd")
const ParallaxSetupScript := preload("res://scripts/parallax_setup.gd")
const OBSTACLE_SCENE := preload("res://scenes/levels/Uriel/obstacle.tscn")
const OVERHEAD_SCENE := preload("res://scenes/levels/Uriel/obstacle_overhead.tscn")
const POWERUP_SCENE := preload("res://scenes/levels/Uriel/powerup_pickup.tscn")
const OVERHEAD_SPAWN_Y := 515.0
const GROUND_SPAWN_Y := 585.0

@export var base_scroll_speed := 320.0
@export var max_scroll_speed := 650.0

enum PowerUp { NONE, SHIELD, SLOW, MULTI }

@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var _settings: Node = get_node("/root/SettingsManager")
@onready var yuri: CharacterBody2D = $Yuri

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


func _ready() -> void:
	_pattern_rng.randomize()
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
	_game_manager.set_stat("Distance", 0)
	_game_manager.begin_run("yuri")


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
	world_phase_timer += delta
	if world_phase_timer >= 22.0:
		world_phase_timer = 0.0
		night_phase = not night_phase
		_apply_yuri_world_phase()
	var gained := scroll_speed * delta * score_multiplier
	distance += gained
	combo_streak += 1
	var display_score := int(distance)
	_game_manager.set_score(display_score)
	_game_manager.set_stat("Combo", combo_streak)
	handle_spawns(delta)
	handle_powerups(delta)
	_update_obstacle_speeds()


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
	pickup.position = Vector2(1350.0, randf_range(420.0, 560.0))
	pickup.speed = scroll_speed
	if pickup.has_method("set_game"):
		pickup.set_game(self)
	add_child(pickup)


func collect_powerup() -> void:
	_apply_random_powerup()


func _apply_random_powerup() -> void:
	var roll := randi() % 3
	match roll:
		0:
			active_powerup = PowerUp.SHIELD
			shield_hits = 1
			powerup_time_left = 12.0
		1:
			active_powerup = PowerUp.SLOW
			powerup_time_left = 5.0
		2:
			active_powerup = PowerUp.MULTI
			score_multiplier = 2.0
			powerup_time_left = 8.0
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
	var bonus: int = 25 * combo_streak
	distance += bonus
	_game_manager.set_score(int(distance))
	_game_manager.set_stat("Combo", combo_streak)


func register_obstacle_dodged(obstacle_position: Vector2) -> void:
	const DODGE_BONUS: int = 100
	distance += DODGE_BONUS
	combo_streak += 1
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
	obstacle_timer -= delta * _obstacle_multiplier
	if obstacle_timer > 0.0:
		return
	spawn_obstacle()
	var interval: float = _pattern_rng.randf_range(1.55, 2.45) - minf(distance / 10000.0, 0.45)
	obstacle_timer = maxf(interval / _obstacle_multiplier, 1.45)


func choose_spawn_pattern() -> String:
	var roll: float = _pattern_rng.randf()
	var chosen: String = "ground"
	if roll < 0.38:
		chosen = "ground"
	elif roll < 0.70:
		chosen = "overhead"
	elif roll < 0.88:
		chosen = "double_ground"
	else:
		chosen = "ground_overhead"
	if chosen == _last_obstacle_type:
		if chosen == "ground":
			chosen = "overhead"
		elif chosen == "overhead":
			chosen = "ground"
		else:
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
		_:
			spawn_ground_obstacle()


func spawn_ground_obstacle(spawn_x: float = 1350.0) -> void:
	var obstacle: Area2D = OBSTACLE_SCENE.instantiate() as Area2D
	obstacle.position = Vector2(spawn_x, GROUND_SPAWN_Y)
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
