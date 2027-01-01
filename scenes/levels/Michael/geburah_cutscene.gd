extends Node2D

## Mars threshold before Geburah. Mike walks the crimson approach and meets
## the many-coloured sentinel, then is shocked into Eternal Justice.

const SceneNavigator := preload("res://scripts/scene_nav.gd")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const MIKE_FRAMES: SpriteFrames = preload("res://assets/characters/frames/mike_lion.tres")
const CUTSCENE_FRAMES: SpriteFrames = preload("res://assets/characters/frames/Mike_Cutscene.tres")
const GRADIENT_SHADER: Shader = preload("res://assets/ui/gradient_bg.gdshader")
const BLACK_KEY: Shader = preload("res://assets/characters/mike_black_key.gdshader")
const SENTINEL_SHEET: Texture2D = preload("res://assets/platforms/mike_geburah..png")
const FIRE_BRICKS: Texture2D = preload("res://assets/platforms/Mike_Platforms/Fire bricks.png")
const LAVA_BRICKS: Texture2D = preload("res://assets/platforms/Mike_Platforms/Lava brick pattern.png")
const FIELD_WIDTH := 3200.0
const GROUND_Y := 628.0
const WALK_SPEED := 210.0
const SENTINEL_X := 2860.0
const FRAME_RECTS: Array[Rect2] = [
	Rect2(21, 24, 22, 40), Rect2(60, 26, 25, 38), Rect2(97, 22, 27, 42),
	Rect2(147, 25, 22, 39), Rect2(182, 25, 24, 39), Rect2(217, 22, 29, 42),
	Rect2(21, 88, 22, 40), Rect2(60, 90, 25, 38), Rect2(97, 86, 27, 42),
	Rect2(147, 89, 22, 39), Rect2(184, 89, 24, 39), Rect2(218, 86, 29, 42),
	Rect2(21, 152, 22, 40), Rect2(60, 154, 25, 38), Rect2(97, 151, 27, 41),
	Rect2(147, 153, 22, 39), Rect2(184, 153, 24, 39), Rect2(217, 150, 29, 42),
	Rect2(22, 216, 22, 40), Rect2(61, 218, 25, 38), Rect2(98, 214, 27, 42),
	Rect2(148, 217, 22, 39), Rect2(185, 217, 24, 39), Rect2(218, 214, 29, 42),
]
const LINE_COLORS: Array[Color] = [
	Color(0.98, 0.82, 0.42),
	Color(0.96, 0.62, 0.58),
	Color(0.92, 0.38, 0.42),
	Color(0.98, 0.54, 0.28),
	Color(0.86, 0.28, 0.34),
	Color(0.78, 0.84, 0.92),
	Color(0.98, 0.90, 0.72),
]
const DIALOGUE_LINES: Array[String] = [
	"We have never truly met such a persistent spirit,",
	"do you not realize what awaits your kind?",
	"Madness, pure madness.",
	"Consumed in the unity of carnality.",
	"Where the ripe fruits are sinked in by the very consuming beast.",
	"Can you really do it Sire?",
	"Can you reconstruct the very order of the heavens?",
]
const AMEN_LINE := "Then So Be it, You Art The Kingdom, The Power, The Glory, Forever Amen"

var mike: CharacterBody2D
var _anim: AnimatedSprite2D
var _camera: Camera2D
var _sentinel: AnimatedSprite2D
var _arsenal: Array[Sprite2D] = []
var _prompt: Label
var _dialogue_layer: CanvasLayer
var _dialogue_panel: ColorRect
var _dialogue_label: Label
var _continue_hint: Label
var _choice_row: HBoxContainer
var _speaker_portrait: TextureRect
var _light_overlay: ColorRect
var _consumed_portrait: AnimatedSprite2D
var _mobile_controls: CanvasLayer
var _frame_textures: Array[AtlasTexture] = []
var _time := 0.0
var _exploring := true
var _dialogue_index := 0
var _awaiting_choice := false
var _amen_shown := false
var _consuming := false
var _finished := false
var _facing := 1.0
var skip_scene_change := false


func _ready() -> void:
	_build_frame_textures()
	_build_sky()
	_build_ground()
	_build_arsenal()
	_build_sentinel()
	_build_mike()
	_build_ui()
	_add_mobile_controls()
	var game_manager: Node = get_node_or_null("/root/GameManager")
	if game_manager != null:
		game_manager.mike_level = 7
		game_manager.mike_advance_level = true


func _process(delta: float) -> void:
	_time += delta
	if _sentinel != null and _exploring:
		_sentinel.position.y = GROUND_Y - 96.0 + sin(_time * 1.6) * 6.0
		var glow: Polygon2D = get_node_or_null("SentinelGlow") as Polygon2D
		if glow != null:
			glow.position.y = _sentinel.position.y
		_sentinel.modulate = Color(1.0, 0.92 + sin(_time * 2.2) * 0.08, 0.88, 1.0)
	for index: int in range(_arsenal.size()):
		var figure: Sprite2D = _arsenal[index]
		figure.position.y = float(figure.get_meta("base_y")) + sin(_time * (0.8 + float(index % 5) * 0.12) + float(index)) * 5.0
	_refresh_prompt()


func _physics_process(delta: float) -> void:
	if mike == null or not _exploring:
		if mike != null:
			mike.velocity = Vector2.ZERO
		return
	mike.velocity.y += 900.0 * delta
	var axis: float = Input.get_axis("move_left", "move_right")
	if not is_zero_approx(axis):
		_facing = signf(axis)
		_anim.flip_h = _facing > 0.0
	mike.velocity.x = axis * WALK_SPEED
	if mike.is_on_floor() and Input.is_action_just_pressed("jump"):
		mike.velocity.y = -480.0
	mike.move_and_slide()
	mike.global_position.x = clampf(mike.global_position.x, 48.0, FIELD_WIDTH - 80.0)
	_update_mike_animation()
	if _near_sentinel() and _wants_interact():
		_begin_dialogue()


func _unhandled_input(event: InputEvent) -> void:
	if _consuming or _finished:
		return
	if not _exploring and event.is_action_pressed("ui_accept"):
		_advance_dialogue()
		get_viewport().set_input_as_handled()
	elif not _exploring and event.is_action_pressed("attack"):
		_advance_dialogue()
		get_viewport().set_input_as_handled()


func used_frame_count() -> int:
	return FRAME_RECTS.size()


func is_exploring() -> bool:
	return _exploring


func current_dialogue_text() -> String:
	if _dialogue_label == null:
		return ""
	return _dialogue_label.text


func current_dialogue_color() -> Color:
	if _dialogue_label == null:
		return Color.WHITE
	return _dialogue_label.get_theme_color("font_color")


func begin_sentinel_dialogue() -> void:
	_begin_dialogue()


func advance_dialogue() -> void:
	_advance_dialogue()


func choose_answer(answer: String) -> void:
	_on_choice_pressed(answer)


func is_waiting_for_choice() -> bool:
	return _awaiting_choice


func is_consumed() -> bool:
	return _consuming or _finished


func _build_frame_textures() -> void:
	_frame_textures.clear()
	for rect: Rect2 in FRAME_RECTS:
		var atlas := AtlasTexture.new()
		atlas.atlas = SENTINEL_SHEET
		atlas.region = rect
		_frame_textures.append(atlas)


func _build_sky() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -20
	add_child(layer)
	var sky := ColorRect.new()
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = GRADIENT_SHADER
	material.set_shader_parameter("rainbow_mode", false)
	material.set_shader_parameter("top_color", Color(0.42, 0.06, 0.08, 1.0))
	material.set_shader_parameter("bottom_color", Color(0.18, 0.03, 0.04, 1.0))
	sky.material = material
	layer.add_child(sky)
	var haze := ColorRect.new()
	haze.set_anchors_preset(Control.PRESET_FULL_RECT)
	haze.color = Color(0.72, 0.12, 0.10, 0.16)
	haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(haze)
	var mars := Polygon2D.new()
	var mars_points := PackedVector2Array()
	for index: int in range(24):
		var angle: float = TAU * float(index) / 24.0
		mars_points.append(Vector2(cos(angle), sin(angle)) * 54.0)
	mars.polygon = mars_points
	mars.position = Vector2(980.0, 118.0)
	mars.color = Color(0.86, 0.22, 0.16, 0.92)
	mars.z_index = -8
	add_child(mars)
	var mars_shade := Polygon2D.new()
	var shade_points := PackedVector2Array()
	for index: int in range(24):
		var angle: float = TAU * float(index) / 24.0
		shade_points.append(Vector2(cos(angle), sin(angle)) * 42.0)
	mars_shade.polygon = shade_points
	mars_shade.position = Vector2(998.0, 112.0)
	mars_shade.color = Color(0.42, 0.08, 0.08, 0.55)
	mars_shade.z_index = -7
	add_child(mars_shade)


func _build_ground() -> void:
	var floor_body := StaticBody2D.new()
	floor_body.name = "MarsGround"
	floor_body.position = Vector2(FIELD_WIDTH * 0.5, GROUND_Y + 46.0)
	floor_body.collision_layer = 1
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(FIELD_WIDTH + 80.0, 92.0)
	collision.shape = shape
	floor_body.add_child(collision)
	add_child(floor_body)
	var soil := ColorRect.new()
	soil.position = Vector2(0.0, GROUND_Y)
	soil.size = Vector2(FIELD_WIDTH, 120.0)
	soil.color = Color(0.28, 0.05, 0.06, 1.0)
	soil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(soil)
	_tile_ground_bricks()
	for index: int in range(16):
		var ridge := Polygon2D.new()
		var x: float = 60.0 + float(index) * 200.0
		var width: float = 140.0 + float((index * 29) % 80)
		ridge.polygon = PackedVector2Array([
			Vector2(x, GROUND_Y + 8.0),
			Vector2(x + width * 0.38, GROUND_Y - 22.0 - float(index % 3) * 7.0),
			Vector2(x + width, GROUND_Y + 8.0),
		])
		ridge.color = Color(0.46, 0.08, 0.10, 0.55)
		add_child(ridge)


func _tile_ground_bricks() -> void:
	var cursor := 0.0
	var column := 0
	while cursor < FIELD_WIDTH:
		var sprite := Sprite2D.new()
		sprite.texture = FIRE_BRICKS if column % 2 == 0 else LAVA_BRICKS
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = false
		sprite.region_enabled = true
		sprite.region_rect = Rect2(float(column % 4) * 96.0, 0.0, 96.0, 48.0)
		sprite.position = Vector2(cursor, GROUND_Y - 8.0)
		sprite.scale = Vector2(0.5, 0.5)
		sprite.modulate = Color(1.0, 0.62, 0.52, 1.0)
		var material := ShaderMaterial.new()
		material.shader = BLACK_KEY
		sprite.material = material
		add_child(sprite)
		cursor += 48.0
		column += 1


func _build_arsenal() -> void:
	var host := Node2D.new()
	host.name = "SentinelArsenal"
	add_child(host)
	for index: int in range(_frame_textures.size()):
		var figure := Sprite2D.new()
		figure.texture = _frame_textures[index]
		figure.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		figure.centered = true
		var scale_value: float = 2.4 + float(index % 4) * 0.35
		figure.scale = Vector2(scale_value, scale_value)
		var x: float = 180.0 + float(index) * ((FIELD_WIDTH - 620.0) / float(_frame_textures.size() - 1))
		var y: float = GROUND_Y - 70.0 - float(index % 3) * 18.0
		figure.position = Vector2(x, y)
		figure.set_meta("base_y", y)
		figure.z_index = 1 if index % 2 == 0 else 0
		figure.modulate = Color(1, 1, 1, 0.28 + float(index % 3) * 0.10)
		figure.flip_h = index % 2 == 1
		host.add_child(figure)
		_arsenal.append(figure)


func _build_sentinel() -> void:
	var frames := SpriteFrames.new()
	frames.add_animation(&"cycle")
	frames.set_animation_loop(&"cycle", true)
	frames.set_animation_speed(&"cycle", 5.0)
	for texture: AtlasTexture in _frame_textures:
		frames.add_frame(&"cycle", texture)
	_sentinel = AnimatedSprite2D.new()
	_sentinel.name = "GeburahSentinel"
	_sentinel.sprite_frames = frames
	_sentinel.animation = &"cycle"
	_sentinel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sentinel.scale = Vector2(8.2, 8.2)
	_sentinel.position = Vector2(SENTINEL_X, GROUND_Y - 96.0)
	_sentinel.z_index = 5
	add_child(_sentinel)
	_sentinel.play(&"cycle")
	var glow := Polygon2D.new()
	var glow_points := PackedVector2Array()
	for index: int in range(18):
		var angle: float = TAU * float(index) / 18.0
		glow_points.append(Vector2(cos(angle), sin(angle)) * 92.0)
	glow.polygon = glow_points
	glow.position = Vector2(SENTINEL_X, GROUND_Y - 96.0)
	glow.color = Color(0.92, 0.18, 0.14, 0.28)
	glow.z_index = 4
	glow.name = "SentinelGlow"
	add_child(glow)
	var gate := ColorRect.new()
	gate.name = "GeburahGate"
	gate.position = Vector2(SENTINEL_X + 70.0, GROUND_Y - 210.0)
	gate.size = Vector2(36.0, 210.0)
	gate.color = Color(0.72, 0.10, 0.12, 0.92)
	gate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gate.z_index = 2
	add_child(gate)


func _build_mike() -> void:
	mike = CharacterBody2D.new()
	mike.name = "Mike"
	mike.position = Vector2(480.0, GROUND_Y - 28.0)
	mike.collision_layer = 2
	mike.collision_mask = 1
	mike.z_index = 6
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(40, 50)
	collision.shape = shape
	mike.add_child(collision)
	_anim = AnimatedSprite2D.new()
	_anim.name = "AnimatedSprite2D"
	_anim.sprite_frames = MIKE_FRAMES
	_anim.animation = &"idle"
	_anim.position = Vector2(0, -8)
	_anim.scale = Vector2(2.5, 2.5)
	_anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mike.add_child(_anim)
	_anim.play(&"idle")
	_camera = Camera2D.new()
	_camera.name = "Camera2D"
	_camera.limit_left = 0
	_camera.limit_top = 0
	_camera.limit_right = int(FIELD_WIDTH)
	_camera.limit_bottom = 720
	_camera.position_smoothing_enabled = true
	mike.add_child(_camera)
	add_child(mike)


func _build_ui() -> void:
	_prompt = Label.new()
	_prompt.name = "SentinelPrompt"
	_prompt.text = "The Geburah sentinel waits.  Enter / Attack"
	_prompt.position = Vector2(360, 86)
	_prompt.visible = false
	_prompt.z_index = 20
	_prompt.add_theme_font_size_override("font_size", 22)
	_prompt.add_theme_color_override("font_color", Color(1.0, 0.82, 0.72))
	add_child(_prompt)

	_dialogue_layer = CanvasLayer.new()
	_dialogue_layer.layer = 12
	_dialogue_layer.visible = false
	add_child(_dialogue_layer)
	_dialogue_panel = ColorRect.new()
	_dialogue_panel.name = "DialoguePanel"
	_dialogue_panel.position = Vector2(120, 430)
	_dialogue_panel.size = Vector2(1040, 250)
	_dialogue_panel.color = Color(0.16, 0.04, 0.06, 0.94)
	_dialogue_layer.add_child(_dialogue_panel)
	_speaker_portrait = TextureRect.new()
	_speaker_portrait.name = "SpeakerPortrait"
	_speaker_portrait.position = Vector2(18, 28)
	_speaker_portrait.size = Vector2(120, 160)
	_speaker_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_speaker_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_speaker_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dialogue_panel.add_child(_speaker_portrait)
	var box := VBoxContainer.new()
	box.position = Vector2(156, 18)
	box.size = Vector2(860, 214)
	box.add_theme_constant_override("separation", 12)
	_dialogue_panel.add_child(box)
	_dialogue_label = Label.new()
	_dialogue_label.name = "DialogueLabel"
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.custom_minimum_size = Vector2(840, 110)
	_dialogue_label.add_theme_font_size_override("font_size", 26)
	_dialogue_label.add_theme_color_override("font_color", LINE_COLORS[0])
	box.add_child(_dialogue_label)
	_continue_hint = Label.new()
	_continue_hint.text = "Enter to continue"
	_continue_hint.add_theme_font_size_override("font_size", 20)
	_continue_hint.add_theme_color_override("font_color", Color(0.96, 0.78, 0.62))
	box.add_child(_continue_hint)
	_choice_row = HBoxContainer.new()
	_choice_row.name = "ChoiceRow"
	_choice_row.visible = false
	_choice_row.add_theme_constant_override("separation", 18)
	box.add_child(_choice_row)
	_add_choice_button("Yes")
	_add_choice_button("Of Course")

	var light_layer := CanvasLayer.new()
	light_layer.layer = 16
	add_child(light_layer)
	_light_overlay = ColorRect.new()
	_light_overlay.name = "JusticeLight"
	_light_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_light_overlay.color = Color(1, 1, 1, 0)
	_light_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	light_layer.add_child(_light_overlay)
	var portrait_layer := CanvasLayer.new()
	portrait_layer.layer = 18
	portrait_layer.name = "ConsumedPortraitLayer"
	add_child(portrait_layer)
	_consumed_portrait = AnimatedSprite2D.new()
	_consumed_portrait.name = "ConsumedMike"
	_consumed_portrait.sprite_frames = CUTSCENE_FRAMES
	_consumed_portrait.animation = &"consumed"
	_consumed_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_consumed_portrait.scale = Vector2(6.0, 6.0)
	_consumed_portrait.position = Vector2(640, 300)
	_consumed_portrait.visible = false
	portrait_layer.add_child(_consumed_portrait)


func _add_choice_button(caption: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(200, 42)
	button.pressed.connect(_on_choice_pressed.bind(caption))
	_choice_row.add_child(button)


func _add_mobile_controls() -> void:
	var controls: MobileControls = MOBILE_CONTROLS_SCENE.instantiate() as MobileControls
	controls.name = "MobileControls"
	controls.set_profile("mike")
	controls.add_to_group("mobile_game_controls")
	_mobile_controls = controls
	add_child(controls)


func _update_mike_animation() -> void:
	if _anim == null or _consuming:
		return
	if not mike.is_on_floor():
		_anim.play(&"jump")
	elif absf(mike.velocity.x) > 10.0:
		_anim.play(&"walk")
	else:
		_anim.play(&"idle")


func _near_sentinel() -> bool:
	if mike == null or _sentinel == null:
		return false
	return absf(mike.global_position.x - _sentinel.global_position.x) <= 170.0


func _wants_interact() -> bool:
	return Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("ui_accept")


func _refresh_prompt() -> void:
	if _prompt == null:
		return
	_prompt.visible = _exploring and _near_sentinel()
	if mike != null:
		_prompt.global_position = Vector2(mike.global_position.x - 180.0, 78.0)


func _begin_dialogue() -> void:
	if not _exploring:
		return
	_exploring = false
	_dialogue_index = 0
	_awaiting_choice = false
	_amen_shown = false
	_dialogue_layer.visible = true
	_choice_row.visible = false
	_continue_hint.visible = true
	if _mobile_controls != null:
		_mobile_controls.visible = false
	_show_dialogue_line()
	if mike != null:
		mike.velocity = Vector2.ZERO
		_anim.play(&"idle")
	if _sentinel != null:
		_sentinel.pause()


func _show_dialogue_line() -> void:
	_dialogue_label.text = DIALOGUE_LINES[_dialogue_index]
	_apply_line_look(_dialogue_index)
	var last_line: bool = _dialogue_index == DIALOGUE_LINES.size() - 1
	_choice_row.visible = last_line
	_continue_hint.visible = not last_line
	_awaiting_choice = last_line


func _apply_line_look(line_index: int) -> void:
	var color: Color = LINE_COLORS[clampi(line_index, 0, LINE_COLORS.size() - 1)]
	_dialogue_label.add_theme_color_override("font_color", color)
	_dialogue_panel.color = Color(0.10 + color.r * 0.12, 0.03, 0.05 + color.b * 0.08, 0.94)
	var frame_index: int = (line_index * 3) % _frame_textures.size()
	if _speaker_portrait != null:
		_speaker_portrait.texture = _frame_textures[frame_index]
	if _sentinel != null:
		_sentinel.animation = &"cycle"
		_sentinel.frame = frame_index
		_sentinel.modulate = Color(1.0, 0.92 + color.g * 0.08, 0.88, 1.0)


func _advance_dialogue() -> void:
	if _exploring or _consuming or _finished:
		return
	if _awaiting_choice:
		return
	if _amen_shown:
		_start_consumption()
		return
	_dialogue_index += 1
	if _dialogue_index >= DIALOGUE_LINES.size():
		_dialogue_index = DIALOGUE_LINES.size() - 1
		_show_dialogue_line()
		return
	_show_dialogue_line()


func _on_choice_pressed(answer: String) -> void:
	if not _awaiting_choice:
		return
	if answer != "Yes" and answer != "Of Course":
		return
	_awaiting_choice = false
	_choice_row.visible = false
	_continue_hint.visible = true
	_amen_shown = true
	_dialogue_label.text = AMEN_LINE
	_apply_line_look(LINE_COLORS.size() - 1)
	var audio_manager: Node = get_node_or_null("/root/AudioManager")
	if audio_manager != null:
		audio_manager.play_sfx("pickup")


func _start_consumption() -> void:
	if _consuming:
		return
	_consuming = true
	_dialogue_layer.visible = false
	if _mobile_controls != null:
		_mobile_controls.visible = false
	_anim.sprite_frames = CUTSCENE_FRAMES
	_anim.play(&"consumed")
	_anim.visible = false
	_consumed_portrait.visible = true
	_consumed_portrait.play(&"consumed")
	var audio_manager: Node = get_node_or_null("/root/AudioManager")
	if audio_manager != null:
		audio_manager.play_sfx("level_complete")
	var tween := create_tween()
	tween.tween_interval(0.85)
	tween.tween_property(_light_overlay, "color:a", 0.55, 0.55)
	tween.tween_interval(1.05)
	tween.tween_property(_light_overlay, "color:a", 1.0, 0.7)
	tween.tween_callback(_enter_geburah)


func _enter_geburah() -> void:
	if _finished:
		return
	_finished = true
	var game_manager: Node = get_node_or_null("/root/GameManager")
	if game_manager != null:
		game_manager.mike_level = 7
		game_manager.mike_advance_level = true
	if skip_scene_change:
		return
	SceneNavigator.go("res://scenes/levels/Michael/mike_game.tscn")
