extends Node2D

const HUD_SCENE := preload("res://scenes/UI/hud.tscn")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const SceneNavigation := preload("res://scripts/scene_nav.gd")
const ParallaxSetupScript := preload("res://scripts/parallax_setup.gd")
const CameraShake := preload("res://scripts/camera_shake.gd")
const POWERUP_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_powerup.tscn")
const SCORPION_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/scorpion.tscn")
const PHOENIX_TEXTURE: Texture2D = preload("res://assets/characters/Gabe_Phoenix_Powerup.png")
const FIRE_TEXTURE: Texture2D = preload("res://assets/obstacles/fire.png")
const CLOCK_TEXTURE: Texture2D = preload("res://assets/obstacles/Clock.png")
const ATTRACT_TEXTURE: Texture2D = preload("res://assets/obstacles/Attract.png")

@onready var _settings: Node = get_node("/root/SettingsManager")
@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var spawner: Node = $Spawner

var _camera: Camera2D
var apples_missed: int = 0
var shots_fired: int = 0
var shots_hit: int = 0
var demon_kill_bonus: int = 100
var clock_drop_chance: float = 0.22
var fire_drop_chance: float = 0.35
var phoenix_drop_chance: float = 0.196
var attract_drop_chance: float = 0.25
var time_slow_duration: float = 8.0
var time_slow_scale: float = 0.55
var time_slow_remaining: float = 0.0
var phoenix_duration: float = 8.0
var attract_duration: float = 5.0
var phoenix_remaining: float = 0.0
var phoenix_revive_available: bool = false
var phoenix_revive_used: bool = false
var _normal_time_scale: float = 1.0
var scorpion_initial_delay: float = 16.0
var scorpion_spawn_interval_min: float = 14.5
var scorpion_spawn_interval_max: float = 21.5
var scorpion_spawned_this_run: bool = false
var _scorpion_spawn_timer: float = 16.0
var _phoenix_frame_rects: Array[Rect2] = [Rect2(10, 350, 170, 160), Rect2(195, 370, 240, 135), Rect2(425, 375, 215, 125), Rect2(680, 370, 170, 135), Rect2(920, 370, 180, 130), Rect2(1120, 365, 240, 140), Rect2(190, 535, 245, 135)]
var _phoenix_frame_index: int = 0
var _phoenix_sprite_frames: SpriteFrames
var _phoenix_frame_timer: float = 0.0


func _ready() -> void:
	add_to_group("gabe_game")
	var gabe: Node = get_node_or_null("Gabe")
	if gabe != null:
		gabe.add_to_group("gabe_player")
	add_child(HUD_SCENE.instantiate())
	_add_mobile_controls()
	_add_parallax()
	_configure_background()
	_apply_background()
	_add_back_button()
	_add_shake_camera()
	if not _settings.background_style_changed.is_connected(_on_background_style_changed):
		_settings.background_style_changed.connect(_on_background_style_changed)
	_game_manager.set_score(0)
	_game_manager.set_stat("Wave", 1)
	_game_manager.begin_run("gabe")


func _process(delta: float) -> void:
	if spawner.has_method("handle_collectibles"): 
		spawner.handle_collectibles(delta)
	if spawner.has_method("get_wave"):
		_game_manager.set_stat("Wave", spawner.get_wave())
	_update_powerups(delta)
	_scorpion_spawn_timer -= delta
	if _scorpion_spawn_timer <= 0.0:
		spawn_scorpion()
		_scorpion_spawn_timer = randf_range(scorpion_spawn_interval_min, scorpion_spawn_interval_max)


func _update_powerups(delta: float) -> void:
	var real_delta: float = delta / maxf(Engine.time_scale, 0.01)
	if time_slow_remaining > 0.0:
		time_slow_remaining = maxf(0.0, time_slow_remaining - real_delta)
		if time_slow_remaining <= 0.0:
			Engine.time_scale = _normal_time_scale
	var gabe: Node = get_node_or_null("Gabe")
	if gabe != null and float(gabe.get("attract_remaining")) > 0.0:
		gabe.attract_remaining = maxf(0.0, float(gabe.get("attract_remaining")) - real_delta)
		_game_manager.set_stat("ATTRACT %ds" % ceili(float(gabe.get("attract_remaining"))), 0)
	if phoenix_remaining > 0.0:
		phoenix_remaining = maxf(0.0, phoenix_remaining - real_delta)
		_game_manager.set_stat("PHOENIX %ds" % ceili(phoenix_remaining), 0)
		if gabe != null:
			gabe.invincible = true
			gabe.phoenix_form = true
		_phoenix_frame_timer += delta
		if _phoenix_frame_timer >= 0.12:
			_phoenix_frame_timer = 0.0
			_phoenix_frame_index = (_phoenix_frame_index + 1) % _phoenix_frame_rects.size()
			_set_phoenix_frame()
		if phoenix_remaining <= 0.0:
			_end_phoenix_power()


func setup_powerup_visual(powerup: Area2D) -> void:
	var sprite: Sprite2D = powerup.get_node_or_null("Sprite2D") as Sprite2D
	if sprite == null:
		return
	if powerup.powerup_type == "fire":
		sprite.texture = FIRE_TEXTURE
		sprite.scale = Vector2(2.0, 2.0)
	elif powerup.powerup_type == "attract":
		sprite.texture = ATTRACT_TEXTURE
		sprite.region_enabled = true
		sprite.region_rect = Rect2(0.0, 0.0, 1024.0, 1024.0)
		sprite.scale = Vector2(0.09, 0.09)
	else:
		sprite.texture = CLOCK_TEXTURE
		sprite.scale = Vector2(0.055, 0.055)


func _set_phoenix_frame() -> void:
	var gabe: Node = get_node_or_null("Gabe")
	if gabe == null:
		return
	var phoenix_sprite: AnimatedSprite2D = gabe.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if phoenix_sprite != null:
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = PHOENIX_TEXTURE
		atlas.region = _phoenix_frame_rects[_phoenix_frame_index]
		if _phoenix_sprite_frames == null:
			_phoenix_sprite_frames = SpriteFrames.new()
			_phoenix_sprite_frames.add_animation(&"phoenix")
			for frame_rect: Rect2 in _phoenix_frame_rects:
				var frame_atlas: AtlasTexture = AtlasTexture.new()
				frame_atlas.atlas = PHOENIX_TEXTURE
				frame_atlas.region = frame_rect
				_phoenix_sprite_frames.add_frame(&"phoenix", frame_atlas)
			_phoenix_sprite_frames.set_animation_speed(&"phoenix", 8.0)
			_phoenix_sprite_frames.set_animation_loop_mode(&"phoenix", SpriteFrames.LOOP_LINEAR)
		phoenix_sprite.sprite_frames = _phoenix_sprite_frames
		phoenix_sprite.scale = Vector2(0.72, 0.72)
		phoenix_sprite.play(&"phoenix")


var demons_defeated: int = 0
var scorpions_killed: int = 0
var hearts_collected: int = 0
var powerups_collected: int = 0


func record_apple_missed() -> void:
	apples_missed += 1


func record_shot_fired() -> void:
	shots_fired += 1


func record_shot_hit() -> void:
	shots_hit += 1


func get_run_metadata() -> Dictionary:
	var gabe: Node = get_node_or_null("Gabe")
	var apples_collected: int = int(gabe.get("collectibles")) if gabe != null else 0
	return {"demons_defeated": demons_defeated, "demon_kill_bonus": demon_kill_bonus, "scorpions_killed": scorpions_killed, "hearts_collected": hearts_collected, "powerups_collected": powerups_collected, "apples_collected": apples_collected, "apples_missed": apples_missed, "shots_fired": shots_fired, "shots_hit": shots_hit}


func award_demon_kill() -> void:
	demons_defeated += 1
	# Gabe owns the run score; adding it only to the HUD gets overwritten.
	var gabe: Node = get_node_or_null("Gabe")
	if gabe != null:
		gabe.add_score(demon_kill_bonus)
	_game_manager.set_stat("Demons", demons_defeated)
	if spawner.has_method("reset_demon_spawn_timer"):
		spawner.reset_demon_spawn_timer()


func award_scorpion_kill() -> void:
	scorpions_killed += 1
	var gabe: Node = get_node_or_null("Gabe")
	if gabe != null and gabe.has_method("add_score"):
		gabe.add_score(500)
	_game_manager.set_stat("Scorpions killed", scorpions_killed)


func record_heart_collected() -> void:
	hearts_collected += 1


func record_powerup_collected() -> void:
	powerups_collected += 1


func spawn_clock_pickup(spawn_position: Vector2) -> void:
	if randf() > clock_drop_chance:
		return
	_spawn_powerup("clock", spawn_position)


func spawn_fire_pickup(spawn_position: Vector2) -> void:
	if randf() > fire_drop_chance:
		return
	_spawn_powerup("fire", spawn_position)


func spawn_attract_pickup(spawn_position: Vector2) -> void:
	if randf() > attract_drop_chance:
		return
	_spawn_powerup("attract", spawn_position)


func spawn_phoenix_pickup(spawn_position: Vector2) -> void:
	if randf() > phoenix_drop_chance:
		return
	_spawn_powerup("fire", spawn_position)


func activate_attract_powerup() -> void:
	var gabe: Node = get_node_or_null("Gabe")
	if gabe != null:
		gabe.attract_remaining = attract_duration
	_game_manager.set_stat("APPLE ATTRACT", ceili(attract_duration))


func _spawn_powerup(type_name: String, spawn_position: Vector2) -> void:
	var powerup: Area2D = POWERUP_SCENE.instantiate() as Area2D
	powerup.powerup_type = type_name
	powerup.global_position = spawn_position
	add_child.call_deferred(powerup)


func activate_clock_powerup() -> void:
	var gabe: Node = get_node_or_null("Gabe")
	if gabe != null and gabe.has_method("add_score"):
		gabe.add_score(300)
	if time_slow_remaining <= 0.0:
		_normal_time_scale = Engine.time_scale
	Engine.time_scale = time_slow_scale
	time_slow_remaining = time_slow_duration
	_game_manager.set_stat("TIME SLOW", 8)


func try_phoenix_revive() -> bool:
	if phoenix_revive_used:
		return false
	if not phoenix_revive_available:
		return false
	phoenix_revive_available = false
	phoenix_revive_used = true
	_reset_combat_frame()
	var gabe: Node = get_node_or_null("Gabe")
	if gabe != null:
		gabe.set("health", int(gabe.get("max_health")))
		gabe.set("is_dead", false)
		gabe.set("is_flashing", false)
		gabe.invincible = true
		gabe.phoenix_form = true
		gabe.projectile_cooldown = 0.12
		gabe.velocity = Vector2(0.0, -220.0)
		gabe.anim.modulate = Color(1.0, 0.82, 0.35, 1.0)
		if gabe.has_method("_emit_hud"):
			gabe._emit_hud()
	phoenix_remaining = 4.0
	_phoenix_frame_index = 0
	_phoenix_frame_timer = 0.0
	_set_phoenix_frame()
	_show_revive_banner()
	_game_manager.set_stat("PHOENIX REVIVE", 0)
	get_node("/root/VfxManager").spawn("pickup_burst", gabe.global_position if gabe != null else Vector2(640, 360))
	get_node("/root/AudioManager").play_sfx("pickup")
	get_node("/root/EventBus").camera_shake_requested.emit(6.0, 0.28)
	return true


func _reset_combat_frame() -> void:
	for group_name: String in ["scorpion_projectiles", "gabe_triangle_hazards", "gabe_demon_projectiles", "gabe_demons", "gabe_scorpions"]:
		for hazard: Node in get_tree().get_nodes_in_group(group_name):
			if is_instance_valid(hazard):
				hazard.queue_free()
	for child: Node in get_children():
		if child.is_in_group("gabe_projectiles"):
			continue
		if child.has_method("destroy_by_projectile"):
			child.queue_free()
	var gabe: Node2D = get_node_or_null("Gabe") as Node2D
	if gabe != null:
		gabe.global_position = Vector2(220.0, 646.0)
		gabe.set("velocity", Vector2.ZERO)
	if Engine.time_scale != 1.0 and time_slow_remaining <= 0.0:
		Engine.time_scale = 1.0


func _show_revive_banner() -> void:
	var banner: Label = Label.new()
	banner.name = "PhoenixReviveBanner"
	banner.text = "PHOENIX REVIVE"
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_font_size_override("font_size", 42)
	banner.add_theme_color_override("font_color", Color(1.0, 0.78, 0.22, 1.0))
	banner.add_theme_color_override("font_shadow_color", Color(0.25, 0.05, 0.0, 1.0))
	banner.add_theme_constant_override("shadow_offset_x", 3)
	banner.add_theme_constant_override("shadow_offset_y", 3)
	banner.position = Vector2(390, 250)
	banner.size = Vector2(500, 60)
	banner.z_index = 30
	add_child(banner)
	var tween: Tween = create_tween()
	tween.tween_property(banner, "modulate:a", 1.0, 0.08)
	tween.tween_interval(1.1)
	tween.tween_property(banner, "modulate:a", 0.0, 0.45)
	tween.tween_callback(banner.queue_free)


func collect_phoenix_powerup() -> void:
	if phoenix_revive_used:
		return
	phoenix_revive_available = true
	phoenix_remaining = phoenix_duration
	_phoenix_frame_index = 0
	_phoenix_frame_timer = 0.0
	_set_phoenix_frame()
	var gabe: Node = get_node_or_null("Gabe")
	if gabe != null:
		gabe.invincible = true
		gabe.phoenix_form = true
		gabe.projectile_cooldown = 0.12
	_game_manager.set_stat("PHOENIX %ds" % ceili(phoenix_remaining), 0)


func activate_phoenix_powerup() -> void:
	collect_phoenix_powerup()


func _end_phoenix_power() -> void:
	var gabe: Node = get_node_or_null("Gabe")
	if gabe != null:
		gabe.invincible = false
		gabe.phoenix_form = false
		gabe.projectile_cooldown = 0.32
		gabe.anim.sprite_frames = preload("res://assets/characters/frames/gabe_eagle.tres")
		gabe.anim.scale = Vector2(2.2, 2.2)
		gabe.anim.play("idle")
		_game_manager.set_stat("Phoenix ended", 0)


func spawn_scorpion() -> void:
	if get_tree().get_nodes_in_group("gabe_scorpions").size() >= 1:
		return
	var scorpion: Area2D = SCORPION_SCENE.instantiate() as Area2D
	scorpion.position = Vector2(1270.0, 632.0)
	add_child(scorpion)
	scorpion_spawned_this_run = true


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
