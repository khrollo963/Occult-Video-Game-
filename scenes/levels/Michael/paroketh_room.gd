extends Node2D

## Paroketh bonus room: adorned treasure vault, collector trial, then the chest shop.

const SceneNavigator := preload("res://scripts/scene_nav.gd")
const HUD_SCENE := preload("res://scenes/UI/hud.tscn")
const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const MIKE_FRAMES: SpriteFrames = preload("res://assets/characters/frames/mike_lion.tres")
const GRADIENT_SHADER: Shader = preload("res://assets/ui/gradient_bg.gdshader")
const TREASURE_SHEET: Texture2D = preload("res://assets/platforms/Paroketh_Room/Treasure+.png")
const SHINE_SHEET: Texture2D = preload("res://assets/platforms/Paroketh_Room/Shine_Sheet.png")
const MikeCollectibleScript: Script = preload("res://scenes/levels/Michael/mike_collectible.gd")
const MikeHiddenDoorScript: Script = preload("res://scenes/levels/Michael/mike_hidden_door.gd")
const TokenScript: Script = preload("res://scenes/levels/Michael/paroketh_token.gd")

const ROOM_WIDTH := 2800.0
const GROUND_Y := 628.0
const WALK_SPEED := 210.0
const TRIAL_SECONDS := 50.0
const SWORD_PRICE := 1080
const LIFE_PRICE := 1440
const SWORD_BUY_LIMIT := 3
const LIFE_BUY_LIMIT := 2
const SWORD_POINTS := 1000
const LIFE_POINTS := 444
const CHEST_CLOSED := Rect2(48, 144, 16, 16)
const CHEST_OPEN := Rect2(16, 144, 16, 16)
const TOKEN_SPAWNS: Array[Dictionary] = [
	{"id": 5, "at": Vector2(260, 560)}, {"id": 5, "at": Vector2(420, 560)}, {"id": 5, "at": Vector2(610, 500)},
	{"id": 5, "at": Vector2(880, 560)}, {"id": 5, "at": Vector2(1120, 470)}, {"id": 5, "at": Vector2(1380, 560)},
	{"id": 5, "at": Vector2(1620, 430)}, {"id": 5, "at": Vector2(1880, 560)}, {"id": 5, "at": Vector2(2140, 500)},
	{"id": 5, "at": Vector2(2380, 560)},
	{"id": 0, "at": Vector2(340, 500)}, {"id": 0, "at": Vector2(740, 430)}, {"id": 0, "at": Vector2(980, 560)},
	{"id": 0, "at": Vector2(1260, 390)}, {"id": 0, "at": Vector2(1540, 560)}, {"id": 0, "at": Vector2(1800, 470)},
	{"id": 0, "at": Vector2(2060, 390)}, {"id": 0, "at": Vector2(2320, 470)},
	{"id": 2, "at": Vector2(500, 390)}, {"id": 2, "at": Vector2(860, 350)}, {"id": 2, "at": Vector2(1200, 560)},
	{"id": 2, "at": Vector2(1480, 350)}, {"id": 2, "at": Vector2(1760, 300)}, {"id": 2, "at": Vector2(2200, 350)},
	{"id": 4, "at": Vector2(640, 300)}, {"id": 4, "at": Vector2(1040, 300)}, {"id": 4, "at": Vector2(1420, 250)},
	{"id": 4, "at": Vector2(1920, 250)}, {"id": 4, "at": Vector2(2280, 300)},
	{"id": 1, "at": Vector2(780, 250)}, {"id": 1, "at": Vector2(1320, 210)}, {"id": 1, "at": Vector2(1700, 210)},
	{"id": 1, "at": Vector2(2100, 250)},
	{"id": 6, "at": Vector2(960, 210)}, {"id": 6, "at": Vector2(1580, 168)}, {"id": 6, "at": Vector2(2000, 180)},
	{"id": 3, "at": Vector2(1180, 168)}, {"id": 3, "at": Vector2(1840, 150)},
	{"id": 7, "at": Vector2(1500, 120)},
]
const DECOR_REGIONS: Array[Rect2] = [
	Rect2(0, 144, 16, 16), Rect2(16, 144, 16, 16), Rect2(32, 144, 16, 16), Rect2(48, 144, 16, 16),
	Rect2(0, 160, 16, 16), Rect2(16, 160, 16, 16), Rect2(32, 160, 16, 16), Rect2(48, 160, 16, 16),
	Rect2(0, 176, 16, 16), Rect2(16, 176, 16, 16), Rect2(32, 176, 16, 16), Rect2(48, 176, 16, 16),
	Rect2(160, 0, 16, 16), Rect2(176, 0, 16, 16), Rect2(192, 0, 16, 16), Rect2(208, 0, 16, 16),
	Rect2(160, 16, 16, 16), Rect2(176, 16, 16, 16), Rect2(192, 16, 16, 16), Rect2(208, 16, 16, 16),
	Rect2(176, 80, 16, 16), Rect2(32, 49, 16, 14), Rect2(96, 64, 16, 16), Rect2(128, 80, 16, 16),
	Rect2(1, 113, 14, 14), Rect2(17, 113, 14, 14), Rect2(80, 113, 16, 15), Rect2(193, 193, 14, 14),
]

var mike: CharacterBody2D
var _anim: AnimatedSprite2D
var _camera: Camera2D
var _chest: Sprite2D
var _prompt: Label
var _timer_label: Label
var _coins := 0
var _trial_time := 0.0
var _phase := "room"
var _facing := 1.0
var _dialogue_layer: CanvasLayer
var _dialogue_label: Label
var _choice_row: HBoxContainer
var _shop_layer: CanvasLayer
var _shop_label: Label
var _sword_button: Button
var _life_button: Button
var _mobile_controls: CanvasLayer
var skip_scene_change := false
var _trial_root: Node2D
var _sword_chest_opened := false


func _ready() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 5
	game_manager.mike_advance_level = true
	add_child(HUD_SCENE.instantiate())
	_build_sky()
	_build_room()
	_build_mike()
	_build_ui()
	_add_mobile_controls()
	_spawn_room_swords()
	game_manager.set_health(5, 5)
	game_manager.set_stat("Paroketh", 0)
	_refresh_hud()


func _process(_delta: float) -> void:
	_refresh_prompt()


func _physics_process(delta: float) -> void:
	if mike == null:
		return
	if _phase == "dialogue" or _phase == "shop":
		mike.velocity = Vector2.ZERO
		return
	mike.velocity.y += 900.0 * delta
	var axis: float = Input.get_axis("move_left", "move_right")
	if not is_zero_approx(axis):
		_facing = signf(axis)
		_anim.flip_h = _facing > 0.0
	mike.velocity.x = axis * WALK_SPEED
	if mike.is_on_floor() and Input.is_action_just_pressed("jump"):
		mike.velocity.y = -500.0
	mike.move_and_slide()
	mike.global_position.x = clampf(mike.global_position.x, 48.0, ROOM_WIDTH - 64.0)
	_update_mike_animation()
	_try_collect_nearby()
	if _phase == "trial":
		_trial_time -= delta
		_refresh_hud()
		if _trial_time <= 0.0 or get_tree().get_nodes_in_group("paroketh_tokens").is_empty():
			_end_trial()
	elif _near_chest() and _wants_interact():
		if _phase == "room":
			_begin_trial_dialogue()
		elif _phase == "after_trial":
			_open_shop()
	elif _phase == "room" and _near_sword_chest() and _wants_interact():
		_open_sword_chest()


func _unhandled_input(event: InputEvent) -> void:
	if _phase == "dialogue" and (event.is_action_pressed("ui_accept") or event.is_action_pressed("attack")):
		get_viewport().set_input_as_handled()


func on_token_collected(value: int, _token_index: int) -> void:
	_coins += value
	var game_manager: Node = get_node_or_null("/root/GameManager")
	if game_manager != null:
		game_manager.mike_paroketh_coins = _coins
	_refresh_hud()


func begin_trial_dialogue() -> void:
	_begin_trial_dialogue()


func choose_answer(answer: String) -> void:
	_on_choice_pressed(answer)


func start_trial() -> void:
	_start_trial()


func end_trial() -> void:
	_end_trial()


func open_shop() -> void:
	_open_shop()


func buy_sword() -> bool:
	return _buy_sword()


func buy_life() -> bool:
	return _buy_life()


func leave_for_briah() -> void:
	_leave_for_briah()


func coin_total() -> int:
	return _coins


func current_phase() -> String:
	return _phase


func token_values() -> Array[int]:
	return TokenScript.TOKEN_VALUES.duplicate()


func perfect_trial_value() -> int:
	var total := 0
	for spawn: Dictionary in TOKEN_SPAWNS:
		total += int(TokenScript.TOKEN_VALUES[int(spawn.id)])
	return total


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
	material.set_shader_parameter("top_color", Color(0.28, 0.16, 0.34, 1.0))
	material.set_shader_parameter("bottom_color", Color(0.10, 0.06, 0.12, 1.0))
	sky.material = material
	layer.add_child(sky)


func _build_room() -> void:
	var floor_body := StaticBody2D.new()
	floor_body.position = Vector2(ROOM_WIDTH * 0.5, GROUND_Y + 46.0)
	floor_body.collision_layer = 1
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(ROOM_WIDTH + 80.0, 92.0)
	collision.shape = shape
	floor_body.add_child(collision)
	add_child(floor_body)
	var floor_visual := ColorRect.new()
	floor_visual.position = Vector2(0.0, GROUND_Y)
	floor_visual.size = Vector2(ROOM_WIDTH, 120.0)
	floor_visual.color = Color(0.28, 0.16, 0.10, 1.0)
	floor_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(floor_visual)
	_tile_gold_floor()
	_add_platforms()
	_adorn_room()
	_add_spins_and_shines()
	_chest = _make_treasure_sprite(CHEST_CLOSED, Vector2(ROOM_WIDTH - 280.0, GROUND_Y - 112.0), 14.0, 5)
	_chest.name = "GiantChest"


func _tile_gold_floor() -> void:
	var x := 0.0
	while x < ROOM_WIDTH:
		var tile := _make_treasure_sprite(Rect2(192, 16, 16, 16), Vector2(x + 16.0, GROUND_Y + 10.0), 2.0, 1)
		tile.modulate = Color(1.0, 0.86, 0.42, 0.9)
		x += 32.0


func _add_platforms() -> void:
	var shelves: Array[Rect2] = [
		Rect2(300, 530, 150, 18), Rect2(560, 460, 150, 18), Rect2(820, 390, 150, 18),
		Rect2(1080, 330, 150, 18), Rect2(1340, 270, 160, 18), Rect2(1620, 230, 150, 18),
		Rect2(1880, 280, 150, 18), Rect2(2140, 340, 150, 18), Rect2(2380, 470, 160, 18),
		Rect2(700, 530, 140, 18), Rect2(1460, 500, 150, 18), Rect2(1980, 500, 150, 18),
		Rect2(1180, 190, 150, 18), Rect2(1760, 180, 150, 18),
	]
	for index: int in range(shelves.size()):
		var rect: Rect2 = shelves[index]
		var body := StaticBody2D.new()
		body.position = rect.get_center()
		body.collision_layer = 1
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
		var shelf := ColorRect.new()
		shelf.position = rect.position
		shelf.size = rect.size
		shelf.color = Color(0.72, 0.52, 0.16, 1.0)
		shelf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shelf.z_index = 2
		add_child(shelf)
		_make_treasure_sprite(Rect2(192, 0, 16, 16), Vector2(rect.position.x + 10.0, rect.position.y + 8.0), 1.6, 3)
		_make_treasure_sprite(Rect2(208, 0, 16, 16), Vector2(rect.end.x - 10.0, rect.position.y + 8.0), 1.6, 3)


func _adorn_room() -> void:
	for index: int in range(48):
		var region: Rect2 = DECOR_REGIONS[index % DECOR_REGIONS.size()]
		var x: float = 70.0 + float(index) * 56.0
		var y: float = GROUND_Y - 22.0 - float(index % 4) * 14.0
		_make_treasure_sprite(region, Vector2(x, y), 2.8 + float(index % 3) * 0.35, 3)
	for shelf_decor: int in range(14):
		var region: Rect2 = DECOR_REGIONS[(shelf_decor * 3) % DECOR_REGIONS.size()]
		_make_treasure_sprite(region, Vector2(340.0 + float(shelf_decor) * 170.0, 430.0 - float(shelf_decor % 5) * 40.0), 2.6, 3)
	for pile_index: int in range(8):
		_make_treasure_sprite(Rect2(160 + (pile_index % 4) * 16, 0, 16, 16), Vector2(180.0 + float(pile_index) * 320.0, GROUND_Y - 22.0), 3.2, 3)
	_make_treasure_sprite(Rect2(16, 160, 16, 16), Vector2(520.0, GROUND_Y - 20.0), 3.0, 3)
	_make_treasure_sprite(Rect2(32, 176, 16, 16), Vector2(1680.0, GROUND_Y - 20.0), 3.0, 3)
	_make_treasure_sprite(Rect2(176, 80, 16, 16), Vector2(980.0, GROUND_Y - 24.0), 2.8, 3)


func _add_spins_and_shines() -> void:
	_add_sheet_anim("res://assets/platforms/Paroketh_Room/Coin_spin_sheet.png", 16, 16, 7, Vector2(240, 540), 2.4)
	_add_sheet_anim("res://assets/platforms/Paroketh_Room/Coin_spin2_sheet.png", 16, 16, 12, Vector2(760, 430), 2.4)
	_add_sheet_anim("res://assets/platforms/Paroketh_Room/Coin_spin3_sheet.png", 32, 32, 18, Vector2(1320, 500), 2.0)
	_add_sheet_anim("res://assets/platforms/Paroketh_Room/Coin_spin_sheet.png", 16, 16, 7, Vector2(1880, 470), 2.4)
	_add_sheet_anim("res://assets/platforms/Paroketh_Room/Coin_spin2_sheet.png", 16, 16, 12, Vector2(2260, 540), 2.4)
	for shine_index: int in range(1, 12):
		var path := "res://assets/platforms/Paroketh_Room/Shine%d_sheet.png" % shine_index
		var frames := 6
		if ResourceLoader.exists(path):
			var texture: Texture2D = load(path) as Texture2D
			if texture != null:
				frames = maxi(1, int(texture.get_width() / 16))
		_add_sheet_anim(path, 16, 16, frames, Vector2(160.0 + float(shine_index) * 220.0, 360.0 + float(shine_index % 3) * 40.0), 2.2)
	for spark: int in range(8):
		var shine := Sprite2D.new()
		var atlas := AtlasTexture.new()
		atlas.atlas = SHINE_SHEET
		atlas.region = Rect2(float((spark % 8) * 16), float(int(spark / 8) * 16), 16, 16)
		shine.texture = atlas
		shine.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		shine.position = Vector2(300.0 + float(spark) * 280.0, 300.0)
		shine.scale = Vector2(2.0, 2.0)
		shine.z_index = 4
		add_child(shine)


func _spawn_room_swords() -> void:
	var door: StaticBody2D = MikeHiddenDoorScript.new() as StaticBody2D
	door.door_size = Vector2(28, 96)
	door.collectible_id = 12
	door.global_position = Vector2(120, 560)
	add_child(door)
	var shelf_sword: Area2D = MikeCollectibleScript.new() as Area2D
	shelf_sword.setup(13)
	add_child(shelf_sword)
	shelf_sword.global_position = Vector2(1760, 148)
	_make_treasure_sprite(CHEST_CLOSED, Vector2(2140, GROUND_Y - 18.0), 3.2, 4).name = "SwordChest"


func _build_mike() -> void:
	mike = CharacterBody2D.new()
	mike.name = "Mike"
	mike.position = Vector2(180.0, GROUND_Y - 28.0)
	mike.collision_layer = 2
	mike.collision_mask = 1
	mike.z_index = 6
	mike.add_to_group("mike_player")
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(40, 50)
	collision.shape = shape
	mike.add_child(collision)
	_anim = AnimatedSprite2D.new()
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
	_camera.limit_right = int(ROOM_WIDTH)
	_camera.limit_bottom = 720
	_camera.position_smoothing_enabled = true
	mike.add_child(_camera)
	add_child(mike)


func _build_ui() -> void:
	_prompt = Label.new()
	_prompt.visible = false
	_prompt.z_index = 20
	_prompt.add_theme_font_size_override("font_size", 22)
	_prompt.add_theme_color_override("font_color", Color(0.98, 0.90, 0.55))
	add_child(_prompt)

	var hud_layer := CanvasLayer.new()
	hud_layer.layer = 11
	add_child(hud_layer)
	_timer_label = Label.new()
	_timer_label.visible = false
	_timer_label.position = Vector2(500, 18)
	_timer_label.size = Vector2(280, 32)
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_label.add_theme_font_size_override("font_size", 22)
	_timer_label.add_theme_color_override("font_color", Color(0.98, 0.90, 0.55))
	hud_layer.add_child(_timer_label)

	_dialogue_layer = CanvasLayer.new()
	_dialogue_layer.layer = 12
	_dialogue_layer.visible = false
	add_child(_dialogue_layer)
	var panel := ColorRect.new()
	panel.position = Vector2(140, 470)
	panel.size = Vector2(1000, 210)
	panel.color = Color(0.10, 0.07, 0.14, 0.94)
	_dialogue_layer.add_child(panel)
	_dialogue_label = Label.new()
	_dialogue_label.position = Vector2(168, 492)
	_dialogue_label.size = Vector2(940, 90)
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.add_theme_font_size_override("font_size", 28)
	_dialogue_layer.add_child(_dialogue_label)
	_choice_row = HBoxContainer.new()
	_choice_row.position = Vector2(168, 600)
	_choice_row.add_theme_constant_override("separation", 18)
	_dialogue_layer.add_child(_choice_row)
	_add_choice_button("Yes")
	_add_choice_button("Certainly")

	_shop_layer = CanvasLayer.new()
	_shop_layer.layer = 13
	_shop_layer.visible = false
	add_child(_shop_layer)
	var shop_panel := ColorRect.new()
	shop_panel.position = Vector2(180, 150)
	shop_panel.size = Vector2(920, 430)
	shop_panel.color = Color(0.09, 0.06, 0.12, 1.0)
	_shop_layer.add_child(shop_panel)
	_shop_label = Label.new()
	_shop_label.position = Vector2(210, 170)
	_shop_label.size = Vector2(860, 150)
	_shop_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shop_label.add_theme_font_size_override("font_size", 24)
	_shop_layer.add_child(_shop_label)
	_sword_button = _make_shop_button("Buy next sword  •  1080 coins", Vector2(210, 340), _buy_sword)
	_life_button = _make_shop_button("Buy extra life  •  1440 coins", Vector2(210, 400), _buy_life)
	_make_shop_button("Enter Briah", Vector2(210, 470), _leave_for_briah)


func _add_choice_button(caption: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(180, 42)
	button.pressed.connect(_on_choice_pressed.bind(caption))
	_choice_row.add_child(button)


func _make_shop_button(caption: String, at: Vector2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.custom_minimum_size = Vector2(420, 46)
	button.pressed.connect(callback)
	_shop_layer.add_child(button)
	return button


func _add_mobile_controls() -> void:
	var controls: MobileControls = MOBILE_CONTROLS_SCENE.instantiate() as MobileControls
	controls.set_profile("mike")
	controls.add_to_group("mobile_game_controls")
	_mobile_controls = controls
	add_child(controls)


func _make_treasure_sprite(region: Rect2, at: Vector2, scale_value: float, z_value: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	var atlas := AtlasTexture.new()
	atlas.atlas = TREASURE_SHEET
	atlas.region = region
	sprite.texture = atlas
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = at
	sprite.scale = Vector2(scale_value, scale_value)
	sprite.z_index = z_value
	add_child(sprite)
	return sprite


func _add_sheet_anim(path: String, frame_w: int, frame_h: int, frames: int, at: Vector2, scale_value: float) -> void:
	if not ResourceLoader.exists(path):
		return
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		return
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, frame_w, frame_h)
	sprite.position = at
	sprite.scale = Vector2(scale_value, scale_value)
	sprite.z_index = 4
	sprite.set_meta("frame_w", frame_w)
	sprite.set_meta("frames", frames)
	sprite.set_meta("frame", 0)
	add_child(sprite)
	var timer := Timer.new()
	timer.wait_time = 0.09
	timer.autostart = true
	sprite.add_child(timer)
	timer.timeout.connect(_advance_sheet_frame.bind(sprite))


func _advance_sheet_frame(sprite: Sprite2D) -> void:
	if not is_instance_valid(sprite):
		return
	var frames: int = int(sprite.get_meta("frames", 1))
	var frame: int = (int(sprite.get_meta("frame", 0)) + 1) % frames
	sprite.set_meta("frame", frame)
	var frame_w: int = int(sprite.get_meta("frame_w", 16))
	sprite.region_rect = Rect2(frame * frame_w, 0, frame_w, sprite.region_rect.size.y)


func _update_mike_animation() -> void:
	if not mike.is_on_floor():
		_anim.play(&"jump")
	elif absf(mike.velocity.x) > 10.0:
		_anim.play(&"walk")
	else:
		_anim.play(&"idle")


func _try_collect_nearby() -> void:
	for token in get_tree().get_nodes_in_group("paroketh_tokens"):
		if is_instance_valid(token) and token is Node2D and mike.global_position.distance_to((token as Node2D).global_position) < 52.0:
			if token.has_method("collect"):
				token.collect(mike)
	for collectible in get_tree().get_nodes_in_group("mike_collectibles"):
		if is_instance_valid(collectible) and collectible is Node2D and mike.global_position.distance_to((collectible as Node2D).global_position) < 42.0:
			if collectible.has_method("collect"):
				collectible.collect(mike)


func _near_chest() -> bool:
	return mike != null and _chest != null and absf(mike.global_position.x - _chest.global_position.x) <= 140.0


func _near_sword_chest() -> bool:
	var sword_chest: Node2D = get_node_or_null("SwordChest") as Node2D
	return sword_chest != null and mike.global_position.distance_to(sword_chest.global_position) <= 70.0


func _wants_interact() -> bool:
	return Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("ui_accept")


func _refresh_prompt() -> void:
	if _prompt == null or mike == null:
		return
	if _phase == "dialogue" or _phase == "shop" or _phase == "trial":
		_prompt.visible = false
		return
	if _phase == "room" and _near_chest():
		_prompt.text = "Giant Treasure Chest  •  Enter / Attack"
		_prompt.visible = true
	elif _phase == "after_trial" and _near_chest():
		_prompt.text = "Return to the chest  •  Enter / Attack"
		_prompt.visible = true
	elif _phase == "room" and _near_sword_chest() and not _sword_chest_opened:
		_prompt.text = "Open the small chest"
		_prompt.visible = true
	else:
		_prompt.visible = false
	_prompt.global_position = Vector2(mike.global_position.x - 160.0, 78.0)


func _refresh_hud() -> void:
	var game_manager: Node = get_node_or_null("/root/GameManager")
	if game_manager == null:
		return
	game_manager.set_stat("Coins", _coins)
	if _timer_label != null:
		_timer_label.visible = _phase == "trial"
		if _phase == "trial":
			_timer_label.text = "%ds left" % maxi(0, ceili(_trial_time))


func _begin_trial_dialogue() -> void:
	_phase = "dialogue"
	_dialogue_layer.visible = true
	_dialogue_label.text = "Initiate the Collector Trial of Paroketh"
	if _prompt != null:
		_prompt.visible = false
	if _mobile_controls != null:
		_mobile_controls.visible = false


func _on_choice_pressed(answer: String) -> void:
	if _phase != "dialogue":
		return
	if answer != "Yes" and answer != "Certainly":
		return
	_dialogue_layer.visible = false
	if _mobile_controls != null:
		_mobile_controls.visible = true
	_start_trial()


func _start_trial() -> void:
	_phase = "trial"
	if _prompt != null:
		_prompt.visible = false
	_trial_time = TRIAL_SECONDS
	_coins = 0
	if _trial_root != null:
		_trial_root.queue_free()
	_trial_root = Node2D.new()
	_trial_root.name = "CollectorTrial"
	add_child(_trial_root)
	for spawn: Dictionary in TOKEN_SPAWNS:
		var token: Area2D = TokenScript.new() as Area2D
		token.setup(int(spawn.id))
		token.position = spawn.at as Vector2
		_trial_root.add_child(token)
		if token.has_method("place_at"):
			token.place_at(spawn.at as Vector2)
	_refresh_hud()


func _end_trial() -> void:
	if _phase != "trial":
		return
	_phase = "after_trial"
	if _trial_root != null:
		for token in get_tree().get_nodes_in_group("paroketh_tokens"):
			token.queue_free()
	_refresh_hud()
	if _chest != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = TREASURE_SHEET
		atlas.region = CHEST_OPEN
		_chest.texture = atlas


func _open_sword_chest() -> void:
	if _sword_chest_opened:
		return
	_sword_chest_opened = true
	var pickup: Area2D = MikeCollectibleScript.new() as Area2D
	pickup.setup(14)
	add_child(pickup)
	pickup.global_position = Vector2(2140, GROUND_Y - 48.0)
	var sword_chest: Sprite2D = get_node_or_null("SwordChest") as Sprite2D
	if sword_chest != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = TREASURE_SHEET
		atlas.region = CHEST_OPEN
		sword_chest.texture = atlas


func _open_shop() -> void:
	_phase = "shop"
	_shop_layer.visible = true
	if _prompt != null:
		_prompt.visible = false
	if _mobile_controls != null:
		_mobile_controls.visible = false
	_refresh_shop()


func _refresh_shop() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	var next_sword: int = int(game_manager.next_uncollected_mike_sword())
	_shop_label.text = "The chest weighs your %d coins.\nSword unlocks: %d / %d    Extra lives: %d / %d\nA perfect trial is worth %d coins. Spend carefully before Briah." % [
		_coins, int(game_manager.mike_sword_buys), SWORD_BUY_LIMIT, int(game_manager.mike_life_buys), LIFE_BUY_LIMIT, perfect_trial_value()
	]
	_sword_button.disabled = _coins < SWORD_PRICE or int(game_manager.mike_sword_buys) >= SWORD_BUY_LIMIT or next_sword < 0
	_life_button.disabled = _coins < LIFE_PRICE or int(game_manager.mike_life_buys) >= LIFE_BUY_LIMIT
	_sword_button.text = "Buy next sword  •  %d coins  •  +%d" % [SWORD_PRICE, SWORD_POINTS]
	_life_button.text = "Buy extra life  •  %d coins  •  +%d" % [LIFE_PRICE, LIFE_POINTS]


func _buy_sword() -> bool:
	var game_manager: Node = get_node("/root/GameManager")
	if _coins < SWORD_PRICE or int(game_manager.mike_sword_buys) >= SWORD_BUY_LIMIT:
		return false
	var sword_id: int = int(game_manager.next_uncollected_mike_sword())
	if sword_id < 0:
		return false
	_coins -= SWORD_PRICE
	game_manager.mike_paroketh_coins = _coins
	game_manager.mike_sword_buys = int(game_manager.mike_sword_buys) + 1
	game_manager.mark_mike_sword(sword_id)
	game_manager.set_score(game_manager.get_score() + SWORD_POINTS)
	_refresh_shop()
	_refresh_hud()
	return true


func _buy_life() -> bool:
	var game_manager: Node = get_node("/root/GameManager")
	if _coins < LIFE_PRICE or int(game_manager.mike_life_buys) >= LIFE_BUY_LIMIT:
		return false
	_coins -= LIFE_PRICE
	game_manager.mike_paroketh_coins = _coins
	game_manager.mike_life_buys = int(game_manager.mike_life_buys) + 1
	game_manager.mike_extra_lives = int(game_manager.mike_extra_lives) + 1
	game_manager.set_score(game_manager.get_score() + LIFE_POINTS)
	_refresh_shop()
	_refresh_hud()
	return true


func _leave_for_briah() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 6
	game_manager.mike_advance_level = true
	if skip_scene_change:
		return
	SceneNavigator.go("res://scenes/levels/Michael/mike_game.tscn")
