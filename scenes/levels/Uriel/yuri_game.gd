extends Node2D

const HUD_SCENE := preload("res://scenes/UI/hud.tscn")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const SceneNavigation := preload("res://scripts/scene_nav.gd")
const ParallaxSetupScript := preload("res://scripts/parallax_setup.gd")
const OBSTACLE_SCENE := preload("res://scenes/levels/Uriel/obstacle.tscn")
const OVERHEAD_SCENE := preload("res://scenes/levels/Uriel/obstacle_overhead.tscn")
const GOLEM_SCENE := preload("res://scenes/levels/Uriel/golem_obstacle.tscn")
const POWERUP_SCENE := preload("res://scenes/levels/Uriel/powerup_pickup.tscn")
const RUNNER_COIN_SCENE: PackedScene = preload("res://scenes/levels/Uriel/runner_coin.tscn")
const GOLD_RUSH_STAR_SCRIPT: Script = preload("res://scenes/levels/Uriel/gold_rush_star.gd")
const GOLD_RUSH_DURATION: float = 9.0
const AREA_HEALING_COIN_SCENE: PackedScene = preload("res://scenes/levels/Uriel/yuri_healing_coin.tscn")
const LANE_FLOOR_Y: Array[float] = [384.0, 490.0, 596.0, 702.0]
const LANE_PLAYER_Y: Array[float] = [340.0, 446.0, 552.0, 658.0]
const PLAYER_START_X: float = 220.0
const PLAYER_LEFT_LIMIT: float = 100.0
const PLAYER_RIGHT_LIMIT: float = 1130.0
const LANE_COIN_Y: Array[float] = [340.0, 446.0, 552.0, 658.0]
const LANE_OBSTACLE_Y: Array[float] = [372.0, 478.0, 584.0, 690.0]
const LANE_COUNT: int = 4
const PLAY_LANE: int = 1
const PLAYER_RUN_X: float = PLAYER_START_X
const OVERHEAD_SPAWN_Y: float = 416.0
const GROUND_SPAWN_Y: float = 478.0
const BEAM_LIFT: float = 38.0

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
var coin_count: int = 0
var coin_score: int = 0
var healing_coin_count: int = 0
var coins_collected: Dictionary = {"bronze": 0, "silver": 0, "gold": 0}
var stage_index: int = 1
var stage_distance: float = 0.0
var token_timer: float = 2.2
var gold_rush_time_left: float = 0.0
var gold_rush_star_timer: float = 9.0
var _combo_decay_timer: float = 0.0
var _hud_text: Label
var _streak_hud: Label
var _road_marks: Array[ColorRect] = []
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
	_speed_multiplier = 1.0
	_obstacle_multiplier = 1.0
	if not _settings.background_style_changed.is_connected(_on_background_style_changed):
		_settings.background_style_changed.connect(_on_background_style_changed)
	_game_manager.set_score(0)
	_game_manager.set_stat("Distance", 0)
	_game_manager.begin_run("yuri")


func _build_lane_environment() -> void:
	get_node("Ground").visible = false
	_visual_camera = Camera2D.new()
	_visual_camera.name = "StableRunnerCamera"
	_visual_camera.position = Vector2(640.0, 360.0)
	_visual_camera.position_smoothing_enabled = false
	add_child(_visual_camera)
	_visual_camera.make_current()
	var ruins: Node2D = Node2D.new()
	ruins.name = "SaltRuins"
	ruins.z_index = -4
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
	var track: Node2D = Node2D.new()
	track.name = "FourLaneRoad"
	track.z_index = -2
	add_child(track)
	var far_rail: ColorRect = ColorRect.new()
	far_rail.position = Vector2(90.0, 286.0)
	far_rail.size = Vector2(1100.0, 14.0)
	far_rail.color = Color(0.28, 0.14, 0.08, 0.9)
	track.add_child(far_rail)
	var near_rail: ColorRect = ColorRect.new()
	near_rail.position = Vector2(0.0, 726.0)
	near_rail.size = Vector2(1280.0, 18.0)
	near_rail.color = Color(0.22, 0.11, 0.06, 1.0)
	track.add_child(near_rail)
	for lane_index: int in range(LANE_COUNT):
		var top_y: float = 296.0 + float(lane_index) * 106.0
		var bottom_y: float = top_y + 106.0
		var lane: ColorRect = ColorRect.new()
		lane.name = "RoadLane_%d" % lane_index
		lane.position = Vector2(0.0, top_y)
		lane.size = Vector2(1280.0, 106.0)
		lane.color = [Color(0.67, 0.49, 0.3), Color(0.61, 0.43, 0.27), Color(0.54, 0.36, 0.22), Color(0.48, 0.31, 0.18)][lane_index]
		lane.z_index = -1 + lane_index
		track.add_child(lane)
		var lane_edge: Line2D = Line2D.new()
		lane_edge.width = 3.0
		lane_edge.default_color = Color(0.94, 0.78, 0.53, 0.65)
		lane_edge.points = PackedVector2Array([Vector2(0.0, bottom_y), Vector2(1280.0, bottom_y)])
		lane_edge.z_index = lane_index
		track.add_child(lane_edge)
		var lane_label: Label = Label.new()
		lane_label.text = ["FAR", "INNER", "OUTER", "NEAR"][lane_index]
		lane_label.position = Vector2(22.0, LANE_PLAYER_Y[lane_index] - 16.0)
		lane_label.add_theme_font_size_override("font_size", 16)
		lane_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.7, 0.85))
		lane_label.z_index = 10
		track.add_child(lane_label)
	for lane_index: int in range(LANE_COUNT):
		for mark_index: int in range(3):
			var mark: ColorRect = ColorRect.new()
			mark.name = "RoadMark_%d_%d" % [lane_index, mark_index]
			mark.size = Vector2(54.0, 4.0)
			mark.color = Color(1.0, 0.86, 0.62, 0.42)
			mark.position = Vector2(230.0 + float(mark_index) * 460.0, LANE_FLOOR_Y[lane_index] - 8.0)
			track.add_child(mark)
			_road_marks.append(mark)
	for seam_x: float in [430.0, 850.0]:
		var seam: Line2D = Line2D.new()
		seam.width = 2.0
		seam.default_color = Color(0.25, 0.13, 0.08, 0.55)
		seam.points = PackedVector2Array([Vector2(seam_x, 296.0), Vector2(seam_x, 720.0)])
		track.add_child(seam)
	var player: Node2D = get_node("Yuri") as Node2D
	player.z_index = 12
	player.position = Vector2(PLAYER_RUN_X, LANE_PLAYER_Y[PLAY_LANE])
	player.set_lane(PLAY_LANE)
	for lane_index: int in range(LANE_COUNT):
		player.draw_lane_shadow(lane_index)
	var crystal_layer: Node2D = Node2D.new()
	crystal_layer.name = "RoadSaltCrystals"
	crystal_layer.z_index = -1
	add_child(crystal_layer)
	for index: int in range(16):
		var crystal: Polygon2D = Polygon2D.new()
		var x: float = float(index) * 180.0 + float((index * 83) % 100)
		crystal.polygon = PackedVector2Array([Vector2(0.0, 0.0), Vector2(11.0, -36.0), Vector2(22.0, 0.0)])
		crystal.position = Vector2(x, 706.0 + float((index * 47) % 24))
		crystal.color = Color(0.95, 0.9, 0.74, 0.75)
		crystal_layer.add_child(crystal)


func _build_hud() -> void:
	_hud_text = Label.new()
	_hud_text.name = "RunnerHUD"
	_hud_text.position = Vector2(240.0, 12.0)
	_hud_text.size = Vector2(800.0, 44.0)
	_hud_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hud_text.add_theme_font_size_override("font_size", 26)
	_hud_text.add_theme_color_override("font_color", Color(1.0, 0.91, 0.69))
	hud_layer.add_child(_hud_text)
	_streak_hud = Label.new()
	_streak_hud.name = "StreakHUD"
	_streak_hud.position = Vector2(480.0, 60.0)
	_streak_hud.size = Vector2(320.0, 46.0)
	_streak_hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_streak_hud.add_theme_font_size_override("font_size", 30)
	_streak_hud.add_theme_color_override("font_color", Color(1.0, 0.78, 0.24))
	hud_layer.add_child(_streak_hud)
	var match_hint: Label = Label.new()
	match_hint.name = "MatchHint"
	match_hint.text = "UP / DOWN  CHANGE LANES     SPACE  JUMP SPIKES     SHIFT  DUCK BEAMS     ENTER  CHARGE GOLEMS"
	match_hint.position = Vector2(180.0, 104.0)
	match_hint.size = Vector2(920.0, 28.0)
	match_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	match_hint.add_theme_font_size_override("font_size", 18)
	match_hint.add_theme_color_override("font_color", Color(1.0, 0.93, 0.72, 0.92))
	hud_layer.add_child(match_hint)
	_update_runner_hud()


func _update_runner_hud() -> void:
	if _hud_text == null:
		return
	var power_name: String = "SALT SHIELD" if active_powerup == PowerUp.SHIELD else ("SALT TIME" if active_powerup == PowerUp.SLOW else ("BULL RUSH x2" if active_powerup == PowerUp.MULTI else ""))
	if gold_rush_time_left > 0.0:
		power_name = "GOLD RUSH" if power_name.is_empty() else "%s  GOLD RUSH" % power_name
	var best_score: int = get_node("/root/ScoreManager").get_best("yuri")
	_hud_text.text = "SCORE %06d  BEST %06d  COINS %d (+%d)  HEALS %d  TEMPLE %d  %s" % [_current_score(), best_score, coin_count, coin_score, healing_coin_count, stage_index, power_name]
	if _streak_hud != null:
		_streak_hud.text = "STREAK  x%d" % combo_streak if combo_streak > 0 else "STREAK  —"


func _add_mobile_controls() -> void:
	var controls: MobileControls = MOBILE_CONTROLS_SCENE.instantiate() as MobileControls
	controls.name = "MobileControls"
	controls.set_profile("yuri")
	controls.add_to_group("mobile_game_controls")
	add_child(controls)


func _configure_background() -> void:
	var gradient: ColorRect = $SimpleGradientBg.get_node("Gradient")
	gradient.top_color = Color(0.18, 0.42, 0.22, 1.0)
	gradient.bottom_color = Color(0.05, 0.18, 0.1, 1.0)


func _apply_background() -> void:
	_settings.apply_background(self, _settings.LEGACY_YURI)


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

	if get_tree().get_nodes_in_group("yuri_healing_coins").is_empty() and int(yuri.get("health")) < int(yuri.get("max_health")):
		powerup_timer -= delta
		if powerup_timer <= 0.0:
			_spawn_powerup_pickup()
			powerup_timer = _pattern_rng.randf_range(12.0, 18.0)
	var slow_factor := 0.65 if active_powerup == PowerUp.SLOW else 1.0
	var effective_base := base_scroll_speed * _speed_multiplier * slow_factor
	scroll_speed = minf(effective_base + distance * 0.02, max_scroll_speed * _speed_multiplier)
	run_time_seconds += delta
	stage_distance += scroll_speed * delta
	_combo_decay_timer += delta
	if _combo_decay_timer >= 5.0 and combo_streak > 0:
		_combo_decay_timer = 0.0
		combo_streak = maxi(0, combo_streak - 1)
		_update_runner_hud()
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
	_game_manager.set_score(_current_score())
	_game_manager.set_stat("Streak", combo_streak)
	_game_manager.set_stat("Combo", combo_streak)
	handle_spawns(delta)
	handle_powerups(delta)
	_update_obstacle_speeds()
	_update_lane_visuals(delta)
	_update_runner_hud()


func _update_lane_visuals(delta: float) -> void:
	for index: int in _road_marks.size():
		var mark: ColorRect = _road_marks[index]
		mark.position.x -= scroll_speed * delta
		if mark.position.x < -100.0:
			mark.position.x += 1500.0
		mark.position.y = LANE_FLOOR_Y[floori(float(index) / 3.0)] - 8.0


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
	for golem: Node in get_tree().get_nodes_in_group("yuri_golems"):
		if golem.has_method("set_runner_speed"):
			golem.set_runner_speed(scroll_speed)


func handle_powerups(delta: float) -> void:
	if active_powerup != PowerUp.NONE:
		powerup_time_left -= delta
		if powerup_time_left <= 0.0:
			active_powerup = PowerUp.NONE
			score_multiplier = 1.0
			shield_hits = 0
	if gold_rush_time_left > 0.0:
		gold_rush_time_left -= delta
		if gold_rush_time_left <= 0.0:
			gold_rush_time_left = 0.0
			_apply_gold_rush_to_coins(false)
	# Healing coins are scheduled in _process so only one can exist at once.


func _spawn_powerup_pickup() -> void:
	if get_tree().get_nodes_in_group("yuri_healing_coins").size() > 0:
		return
	var pickup: YuriHealingCoin = AREA_HEALING_COIN_SCENE.instantiate() as YuriHealingCoin
	var lane_index: int = _pattern_rng.randi_range(0, LANE_COUNT - 1)
	pickup.lane_index = lane_index
	pickup.set_meta("lane", lane_index)
	pickup.speed = scroll_speed
	pickup.set_meta("lane", lane_index)
	pickup.set_meta("game", self)
	add_child(pickup)
	pickup.position = Vector2(1350.0, LANE_COIN_Y[lane_index])


func collect_powerup() -> void:
	_apply_random_powerup()


func get_healing_coin_count() -> int:
	return get_tree().get_nodes_in_group("yuri_healing_coins").size()


func heal_yuri(amount: int) -> void:
	var old_health: int = int(yuri.get("health"))
	var new_health: int = mini(int(yuri.get("max_health")), old_health + maxi(0, amount))
	if new_health <= old_health:
		return
	yuri.set("health", new_health)
	yuri.set("invincible", false)
	yuri.set("invincible_timer", 0.0)
	healing_coin_count += 1
	_game_manager.set_health(new_health, int(yuri.get("max_health")))
	_game_manager.set_stat("Healing Coins", healing_coin_count)
	get_node("/root/AudioManager").play_sfx("pickup")
	_update_runner_hud()


func collect_coin(tier: int, _value: int) -> void:
	var safe_tier: int = clampi(tier, 0, 2)
	var tier_names: Array[String] = ["bronze", "silver", "gold"]
	var tier_values: Array[int] = [100, 200, 300]
	coin_count += 1
	coin_score += tier_values[safe_tier]
	coins_collected[tier_names[safe_tier]] = int(coins_collected[tier_names[safe_tier]]) + 1
	combo_streak += 1
	_combo_decay_timer = 0.0
	_game_manager.set_score(_current_score())
	_game_manager.set_stat("Coins", coin_count)
	get_node("/root/AudioManager").play_sfx("pickup")
	_update_runner_hud()


func spawn_runner_coin(tier: int = -1, spawn_lane: int = -1) -> YuriRunnerCoin:
	var coin: YuriRunnerCoin = RUNNER_COIN_SCENE.instantiate() as YuriRunnerCoin
	var selected_lane: int = _pattern_rng.randi_range(0, LANE_COUNT - 1) if spawn_lane < 0 else clampi(spawn_lane, 0, LANE_COUNT - 1)
	if tier < 0:
		tier = _roll_coin_tier()
	coin.setup(self, scroll_speed, tier, selected_lane)
	add_child(coin)
	coin.position = Vector2(1350.0, LANE_COIN_Y[selected_lane])
	return coin


func spawn_gold_rush_star(spawn_lane: int = -1) -> Area2D:
	var star: Area2D = GOLD_RUSH_STAR_SCRIPT.new() as Area2D
	var selected_lane: int = _pattern_rng.randi_range(0, LANE_COUNT - 1) if spawn_lane < 0 else clampi(spawn_lane, 0, LANE_COUNT - 1)
	star.setup(self, scroll_speed, selected_lane)
	add_child(star)
	star.position = Vector2(1350.0, LANE_COIN_Y[selected_lane])
	return star


func is_gold_rush_active() -> bool:
	return gold_rush_time_left > 0.0


func activate_gold_rush() -> void:
	gold_rush_time_left = GOLD_RUSH_DURATION
	_apply_gold_rush_to_coins(true)
	get_node("/root/AudioManager").play_sfx("pickup")
	_update_runner_hud()


func _apply_gold_rush_to_coins(active: bool) -> void:
	for token: Node in get_tree().get_nodes_in_group("yuri_tokens"):
		if token.has_method("apply_gold_rush"):
			token.apply_gold_rush(active)


func _spawn_gold_rush_star() -> void:
	if get_tree().get_nodes_in_group("yuri_gold_rush_stars").size() > 0:
		gold_rush_star_timer = 2.0
		return
	spawn_gold_rush_star()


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
		_game_manager.set_score(_current_score())
		_game_manager.set_stat("Duck Chain x%d" % duck_chain_count, combo_streak)
		get_node("/root/AudioManager").play_sfx("pickup")


func register_near_miss() -> void:
	near_miss_count += 1
	combo_streak += 1
	_combo_decay_timer = 0.0
	var bonus: int = 25 * mini(combo_streak, 12)
	distance += bonus
	_game_manager.set_score(_current_score())
	_game_manager.set_stat("Combo", combo_streak)
	get_node("/root/AudioManager").play_sfx("pickup")


func register_obstacle_dodged(obstacle_position: Vector2, points: int = 150) -> void:
	distance += float(points)
	combo_streak += 1
	_combo_decay_timer = 0.0
	_game_manager.set_score(_current_score())
	_game_manager.set_stat("Combo", combo_streak)
	_show_dodge_popup(obstacle_position, points)


func register_golem_broken(golem_position: Vector2) -> void:
	const GOLEM_BONUS: int = 441
	distance += float(GOLEM_BONUS)
	combo_streak += 1
	_combo_decay_timer = 0.0
	_game_manager.set_score(_current_score())
	_game_manager.set_stat("Combo", combo_streak)
	_show_dodge_popup(golem_position, GOLEM_BONUS)
	get_node("/root/AudioManager").play_sfx("attack")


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
	_combo_decay_timer = 0.0
	near_miss_count = 0
	duck_chain_streak = 0
	_update_runner_hud()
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
	gold_rush_star_timer -= delta
	if gold_rush_star_timer <= 0.0:
		_spawn_gold_rush_star()
		gold_rush_star_timer = _pattern_rng.randf_range(16.0, 24.0)
	obstacle_timer -= delta * _obstacle_multiplier
	if obstacle_timer > 0.0:
		return
	spawn_obstacle()
	obstacle_timer = next_obstacle_interval() / _obstacle_multiplier


func _spawn_token_formation() -> void:
	var coin_lane: int = _pattern_rng.randi_range(0, LANE_COUNT - 1)
	for index: int in range(6):
		var coin: YuriRunnerCoin = RUNNER_COIN_SCENE.instantiate() as YuriRunnerCoin
		var tier: int = _roll_coin_tier()
		coin.setup(self, scroll_speed, tier, coin_lane)
		add_child(coin)
		coin.position = Vector2(1370.0 + float(index) * 125.0, LANE_COIN_Y[coin_lane])


func _roll_coin_tier() -> int:
	var roll: float = _pattern_rng.randf()
	if roll > 0.97:
		return 2
	if roll > 0.78:
		return 1
	return 0


func next_obstacle_interval() -> float:
	var difficulty: float = clampf(distance / 12000.0, 0.0, 1.0)
	var slowest: float = lerpf(3.15, 2.45, difficulty)
	var fastest: float = lerpf(4.35, 3.25, difficulty)
	return _pattern_rng.randf_range(slowest, fastest)


func choose_spawn_pattern() -> String:
	var roll: float = _pattern_rng.randf()
	var chosen: String = "ground"
	if roll < 0.24:
		chosen = "ground"
	elif roll < 0.46:
		chosen = "overhead"
	elif roll < 0.68:
		chosen = "golem"
	elif roll < 0.84:
		chosen = "split_match"
	elif roll < 0.93:
		chosen = "double_ground"
	else:
		chosen = "ground_overhead"
	if chosen == _last_obstacle_type and chosen not in ["split_match", "ground_overhead", "golem"]:
		if chosen == "ground":
			chosen = "overhead"
		elif chosen == "overhead":
			chosen = "golem"
		else:
			chosen = "ground"
	if _last_obstacle_type == "overhead":
		chosen = "ground"
	_last_obstacle_type = chosen
	last_spawn_pattern = chosen
	return chosen


func _pick_spawn_lane() -> int:
	return _pattern_rng.randi_range(0, LANE_COUNT - 1)


func _pick_other_lane(excluded_lane: int) -> int:
	var lane_index: int = _pattern_rng.randi_range(0, LANE_COUNT - 2)
	if lane_index >= excluded_lane:
		lane_index += 1
	return lane_index


func spawn_obstacle() -> void:
	var pattern: String = choose_spawn_pattern()
	var hazard_lane: int = _pick_spawn_lane()
	match pattern:
		"overhead":
			spawn_overhead_obstacle(1350.0, hazard_lane)
		"double_ground":
			spawn_ground_obstacle(1350.0, hazard_lane)
			spawn_ground_obstacle(1350.0, _pick_other_lane(hazard_lane))
		"ground_overhead":
			spawn_ground_obstacle(1350.0, hazard_lane)
			spawn_overhead_obstacle(1760.0, hazard_lane)
		"split_match":
			spawn_ground_obstacle(1350.0, hazard_lane)
			spawn_overhead_obstacle(1350.0, _pick_other_lane(hazard_lane))
		"golem":
			spawn_golem_obstacle(1350.0, hazard_lane)
		_:
			spawn_ground_obstacle(1350.0, hazard_lane)


func _spawn_lane_formation() -> void:
	var safe_lane: int = _pattern_rng.randi_range(0, LANE_COUNT - 1)
	for lane_index: int in range(LANE_COUNT):
		if lane_index != safe_lane:
			spawn_ground_obstacle(1350.0, lane_index)
	if get_tree().get_nodes_in_group("yuri_healing_coins").is_empty() and _pattern_rng.randf() < 0.35:
		_spawn_powerup_pickup()


func spawn_ground_obstacle(spawn_x: float = 1350.0, lane_index: int = PLAY_LANE) -> Area2D:
	var safe_lane: int = clampi(lane_index, 0, LANE_COUNT - 1)
	var obstacle: Area2D = OBSTACLE_SCENE.instantiate() as Area2D
	obstacle.position = Vector2(spawn_x, LANE_OBSTACLE_Y[safe_lane])
	obstacle.z_index = safe_lane
	obstacle.set_meta("lane", safe_lane)
	obstacle.set_meta("lane_block", false)
	obstacle.set_meta("lane_stationary", false)
	obstacle.speed = scroll_speed
	obstacle.set_game(self)
	add_child(obstacle)
	return obstacle


func spawn_golem_obstacle(spawn_x: float = 1350.0, lane_index: int = PLAY_LANE) -> Area2D:
	var safe_lane: int = clampi(lane_index, 0, LANE_COUNT - 1)
	var golem: Area2D = GOLEM_SCENE.instantiate() as Area2D
	golem.position = Vector2(spawn_x, LANE_OBSTACLE_Y[safe_lane])
	golem.set_meta("lane", safe_lane)
	golem.z_index = safe_lane + 1
	golem.speed = scroll_speed
	golem.set_game(self)
	add_child(golem)
	return golem


func spawn_overhead_obstacle(spawn_x: float = 1350.0, lane_index: int = PLAY_LANE) -> void:
	var safe_lane: int = clampi(lane_index, 0, LANE_COUNT - 1)
	var obstacle: Area2D = OVERHEAD_SCENE.instantiate() as Area2D
	obstacle.position = Vector2(spawn_x, LANE_PLAYER_Y[safe_lane] - BEAM_LIFT)
	obstacle.set_meta("lane", safe_lane)
	obstacle.z_index = safe_lane
	obstacle.speed = scroll_speed
	obstacle.set_game(self)
	add_child(obstacle)


func _on_background_style_changed(_style: String) -> void:
	_apply_background()


func _on_back_to_menu_pressed() -> void:
	SceneNavigation.go("res://scenes/UI/main_menu.tscn")


func get_player_position() -> Vector2:
	return yuri.global_position


func _current_score() -> int:
	return int(distance) + coin_score


func get_run_metadata() -> Dictionary:
	return {
		"distance": int(distance),
		"score": _current_score(),
		"coins_collected": coin_count,
		"coin_score": coin_score,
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
