extends Node2D

## Liminal field between Netzach and Paroketh.
## Every Mike_Paroketh tree is planted here. Tree 6 teal is the Transition Tree.

const SceneNavigator := preload("res://scripts/scene_nav.gd")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const MIKE_FRAMES: SpriteFrames = preload("res://assets/characters/frames/mike_lion.tres")
const CUTSCENE_FRAMES: SpriteFrames = preload("res://assets/characters/frames/Mike_Cutscene.tres")
const GRADIENT_SHADER: Shader = preload("res://assets/ui/gradient_bg.gdshader")
const TREE_ROOT := "res://assets/platforms/Mike_Paroketh_/"
const TRANSITION_TREE_PATH := "res://assets/platforms/Mike_Paroketh_/Tree 6/TREE 6_TEAL.png"
const FIELD_WIDTH := 5200.0
const GROUND_Y := 628.0
const WALK_SPEED := 210.0
const TREE_PATHS: Array[String] = [
	"res://assets/platforms/Mike_Paroketh_/Tree 1/TREE 1_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 1/TREE 1_SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 1/TREE 1_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 1/TREE 1_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 2/TREE 2_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 2/TREE 2_SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 2/TREE 2_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 2/TREE 2_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 3/TREE 3_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 3/TREE 3_SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 3/TREE 3_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 3/TREE 3_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 4/TREE 4_ SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 4/TREE 4_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 4/TREE 4_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 4/TREE 4_YELlOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 5/TREE 5_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 5/TREE 5_SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 5/TREE 5_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 5/TREE 5_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 6/TREE 6_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 6/TREE 6_SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 6/TREE 6_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 6/TREE 6_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 7/TREE 7_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 7/TREE 7_SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 7/TREE 7_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 7/TREE 7_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 8/TREE 8_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 8/TREE 8_PURPLE.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 8/TREE 8_ROSE.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 8/TREE 8_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 9/TREE 8_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 9/TREE 8_PURPLE.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 9/TREE 8_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 9/TREE 9_ROSE.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 10/TREE 10_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 10/TREE 10_SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 10/TREE 10_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 10/TREE 10_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 11/TREE 11_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 11/TREE 11_SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 11/TREE 11_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 11/TREE 11_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 12/TREE 12_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 12/TREE 12_SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 12/TREE 12_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 12/TREE 12_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 13/TREE 13_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 13/TREE 13_SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 13/TREE 13_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 13/TREE 13_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 14/TREE 14_GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 14/TREE 14_SANDY GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 14/TREE 14_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 14/TREE 14_YELLOWISH GREEN.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 15/TREE 15_ORANGE.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 15/TREE 15_RED.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 15/TREE 15_TEAL.png",
	"res://assets/platforms/Mike_Paroketh_/Tree 15/TREE 15_YELLOW.png",
]
const DIALOGUE_LINES: Array[String] = [
	"Well done, Michael. You have travelled far and overcome many trials.",
	"Your courage has carried you through the Sephiroth, and you have proven yourself worthy of continuing your ascent.",
	"But your journey is not yet complete.",
	"Before you lies Paroketh, the sacred Veil that guards the passage beyond the lower realms of the Tree.",
	"Few reach this threshold. Fewer still are prepared to cross it.",
	"Gather your strength, Michael. A new trial awaits you.",
	"Are you ready to pass through the Veil of Paroketh?",
]
const GLORIA_LINE := "SOLI DIO GLORIA: May the light that guides your ascent never be mistaken for the source from which it shines"

var mike: CharacterBody2D
var _anim: AnimatedSprite2D
var _camera: Camera2D
var _trees: Array[Sprite2D] = []
var _used_tree_paths: Array[String] = []
var _transition_tree: Sprite2D
var _prompt: Label
var _dialogue_layer: CanvasLayer
var _dialogue_label: Label
var _continue_hint: Label
var _choice_row: HBoxContainer
var _light_overlay: ColorRect
var _consumed_portrait: AnimatedSprite2D
var _mobile_controls: CanvasLayer
var _time := 0.0
var _exploring := true
var _dialogue_index := 0
var _awaiting_choice := false
var _gloria_shown := false
var _consuming := false
var _finished := false
var _facing := 1.0
var skip_scene_change := false


func _ready() -> void:
	_build_sky()
	_build_ground()
	_build_field()
	_build_mike()
	_build_ui()
	_add_mobile_controls()
	var game_manager: Node = get_node_or_null("/root/GameManager")
	if game_manager != null:
		game_manager.mike_level = 5
		game_manager.mike_advance_level = true


func _process(delta: float) -> void:
	_time += delta
	for index: int in range(_trees.size()):
		var tree: Sprite2D = _trees[index]
		var phase: float = float(index) * 0.37
		tree.rotation = sin(_time * (0.55 + float(index % 5) * 0.08) + phase) * (0.018 + float(index % 4) * 0.006)
	if _transition_tree != null:
		_transition_tree.rotation = sin(_time * 0.42) * 0.012
		_transition_tree.modulate = Color(0.92 + sin(_time * 1.4) * 0.08, 0.98, 0.94, 1.0)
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
	if _near_transition_tree() and _wants_interact():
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


func used_tree_paths() -> Array[String]:
	return _used_tree_paths.duplicate()


func is_exploring() -> bool:
	return _exploring


func current_dialogue_text() -> String:
	if _dialogue_label == null:
		return ""
	return _dialogue_label.text


func begin_tree_dialogue() -> void:
	_begin_dialogue()


func advance_dialogue() -> void:
	_advance_dialogue()


func choose_answer(answer: String) -> void:
	_on_choice_pressed(answer)


func is_waiting_for_choice() -> bool:
	return _awaiting_choice


func is_consumed() -> bool:
	return _consuming or _finished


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
	material.set_shader_parameter("top_color", Color(0.78, 0.76, 0.84, 1.0))
	material.set_shader_parameter("bottom_color", Color(0.58, 0.54, 0.48, 1.0))
	sky.material = material
	layer.add_child(sky)
	var haze := ColorRect.new()
	haze.set_anchors_preset(Control.PRESET_FULL_RECT)
	haze.color = Color(0.86, 0.84, 0.78, 0.16)
	haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(haze)


func _build_ground() -> void:
	var floor_body := StaticBody2D.new()
	floor_body.name = "BarrenGround"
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
	soil.color = Color(0.50, 0.45, 0.36, 1.0)
	soil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	soil.z_index = 0
	add_child(soil)
	var dust := ColorRect.new()
	dust.position = Vector2(0.0, GROUND_Y - 10.0)
	dust.size = Vector2(FIELD_WIDTH, 14.0)
	dust.color = Color(0.62, 0.56, 0.44, 0.85)
	dust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dust)
	for index: int in range(18):
		var ridge := Polygon2D.new()
		var x: float = 80.0 + float(index) * 280.0
		var width: float = 160.0 + float((index * 37) % 90)
		ridge.polygon = PackedVector2Array([
			Vector2(x, GROUND_Y + 8.0),
			Vector2(x + width * 0.35, GROUND_Y - 18.0 - float(index % 3) * 6.0),
			Vector2(x + width, GROUND_Y + 8.0),
		])
		ridge.color = Color(0.46, 0.42, 0.34, 0.55)
		ridge.z_index = 0
		add_child(ridge)


func _build_field() -> void:
	var horizon := Node2D.new()
	horizon.name = "TreeField"
	add_child(horizon)
	for index: int in range(TREE_PATHS.size()):
		var path: String = TREE_PATHS[index]
		var layer_slot: int = index % 3
		var x: float = 140.0 + float(index) * ((FIELD_WIDTH - 520.0) / float(TREE_PATHS.size() - 1))
		x += float((index * 47) % 70) - 35.0
		var scale_value: float = 1.55 + float(index % 5) * 0.28
		var y: float = GROUND_Y + 6.0
		var z_value: int = 1
		var fade: float = 1.0
		if layer_slot == 0:
			scale_value *= 0.72
			y = GROUND_Y - 36.0
			z_value = 0
			fade = 0.62
		elif layer_slot == 2:
			scale_value *= 1.18
			z_value = 3
		_plant_tree(horizon, path, Vector2(x, y), scale_value, z_value, fade, index % 2 == 0)
	# Extra plantings so the barren field still feels dense and varied.
	for extra: int in range(24):
		var path: String = TREE_PATHS[(extra * 7) % TREE_PATHS.size()]
		var x: float = 220.0 + float(extra) * 190.0
		var scale_value: float = 1.2 + float(extra % 4) * 0.35
		_plant_tree(horizon, path, Vector2(x, GROUND_Y - 20.0), scale_value, 0, 0.5, extra % 2 == 1)
	_transition_tree = _plant_tree(horizon, TRANSITION_TREE_PATH, Vector2(FIELD_WIDTH - 280.0, GROUND_Y + 8.0), 7.4, 4, 1.0, false)
	_transition_tree.name = "TransitionTree"
	_transition_tree.modulate = Color(0.92, 0.98, 0.94, 1.0)


func _plant_tree(parent: Node2D, path: String, at: Vector2, scale_value: float, z_value: int, fade: float, flip: bool) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(path) as Texture2D
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = true
	sprite.position = at
	if sprite.texture != null:
		sprite.offset = Vector2(0.0, -sprite.texture.get_height() * 0.5)
	sprite.scale = Vector2(scale_value, scale_value)
	sprite.flip_h = flip
	sprite.z_index = z_value
	sprite.modulate = Color(1, 1, 1, fade)
	sprite.set_meta("tree_path", path)
	parent.add_child(sprite)
	_trees.append(sprite)
	if not _used_tree_paths.has(path):
		_used_tree_paths.append(path)
	return sprite


func _build_mike() -> void:
	mike = CharacterBody2D.new()
	mike.name = "Mike"
	mike.position = Vector2(240.0, GROUND_Y - 28.0)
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
	_prompt.name = "TreePrompt"
	_prompt.text = "The Transition Tree waits.  Enter / Attack"
	_prompt.position = Vector2(360, 86)
	_prompt.visible = false
	_prompt.z_index = 20
	_prompt.add_theme_font_size_override("font_size", 22)
	_prompt.add_theme_color_override("font_color", Color(0.96, 0.94, 0.86))
	add_child(_prompt)

	_dialogue_layer = CanvasLayer.new()
	_dialogue_layer.layer = 12
	_dialogue_layer.visible = false
	add_child(_dialogue_layer)
	var panel := ColorRect.new()
	panel.name = "DialoguePanel"
	panel.position = Vector2(120, 455)
	panel.size = Vector2(1040, 230)
	panel.color = Color(0.10, 0.07, 0.16, 0.94)
	_dialogue_layer.add_child(panel)
	var box := VBoxContainer.new()
	box.position = Vector2(24, 18)
	box.size = Vector2(992, 196)
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	_dialogue_label = Label.new()
	_dialogue_label.name = "DialogueLabel"
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.custom_minimum_size = Vector2(980, 110)
	_dialogue_label.add_theme_font_size_override("font_size", 26)
	_dialogue_label.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88))
	box.add_child(_dialogue_label)
	_continue_hint = Label.new()
	_continue_hint.text = "Enter to continue"
	_continue_hint.add_theme_font_size_override("font_size", 20)
	_continue_hint.add_theme_color_override("font_color", Color(0.86, 0.80, 0.62))
	box.add_child(_continue_hint)
	_choice_row = HBoxContainer.new()
	_choice_row.name = "ChoiceRow"
	_choice_row.visible = false
	_choice_row.add_theme_constant_override("separation", 18)
	box.add_child(_choice_row)
	_add_choice_button("Yes")
	_add_choice_button("Certainly")

	var light_layer := CanvasLayer.new()
	light_layer.layer = 16
	add_child(light_layer)
	_light_overlay = ColorRect.new()
	_light_overlay.name = "VeilLight"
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
	button.custom_minimum_size = Vector2(180, 42)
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


func _near_transition_tree() -> bool:
	if mike == null or _transition_tree == null:
		return false
	return absf(mike.global_position.x - _transition_tree.global_position.x) <= 150.0


func _wants_interact() -> bool:
	return Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("ui_accept")


func _refresh_prompt() -> void:
	if _prompt == null:
		return
	_prompt.visible = _exploring and _near_transition_tree()
	if mike != null:
		_prompt.global_position = Vector2(mike.global_position.x - 180.0, 78.0)


func _begin_dialogue() -> void:
	if not _exploring:
		return
	_exploring = false
	_dialogue_index = 0
	_awaiting_choice = false
	_gloria_shown = false
	_dialogue_layer.visible = true
	_choice_row.visible = false
	_continue_hint.visible = true
	if _mobile_controls != null:
		_mobile_controls.visible = false
	_show_dialogue_line()
	if mike != null:
		mike.velocity = Vector2.ZERO
		_anim.play(&"idle")


func _show_dialogue_line() -> void:
	_dialogue_label.text = DIALOGUE_LINES[_dialogue_index]
	var last_line: bool = _dialogue_index == DIALOGUE_LINES.size() - 1
	_choice_row.visible = last_line
	_continue_hint.visible = not last_line
	_awaiting_choice = last_line


func _advance_dialogue() -> void:
	if _exploring or _consuming or _finished:
		return
	if _awaiting_choice:
		return
	if _gloria_shown:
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
	if answer != "Yes" and answer != "Certainly":
		return
	_awaiting_choice = false
	_choice_row.visible = false
	_continue_hint.visible = true
	_gloria_shown = true
	_dialogue_label.text = GLORIA_LINE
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
	tween.tween_callback(_enter_paroketh)


func _enter_paroketh() -> void:
	if _finished:
		return
	_finished = true
	var game_manager: Node = get_node_or_null("/root/GameManager")
	if game_manager != null:
		game_manager.mike_level = 5
		game_manager.mike_advance_level = true
	if skip_scene_change:
		return
	SceneNavigator.go("res://scenes/levels/Michael/paroketh_room.tscn")
