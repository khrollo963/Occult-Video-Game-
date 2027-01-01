extends Node

const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const MAIN_MENU_SCENE: PackedScene = preload("res://scenes/UI/main_menu.tscn")
const GAME_SCENES: Array[PackedScene] = [
	preload("res://scenes/levels/Michael/mike_game.tscn"),
	preload("res://scenes/levels/Gabriel/gabe_game.tscn"),
	preload("res://scenes/levels/Uriel/yuri_game.tscn"),
	preload("res://scenes/levels/Raphael/raph_game.tscn"),
]


func test_initials_prompt_has_touch_keyboard_and_native_mobile_keyboard() -> void:
	var menu: Node = MAIN_MENU_SCENE.instantiate()
	add_child(menu)
	await get_tree().process_frame
	menu._show_initials_prompt()
	var dialog: AcceptDialog = menu.get_child(menu.get_child_count() - 1) as AcceptDialog
	assert(dialog != null)
	var edit: LineEdit = dialog.find_child("InitialsEdit", true, false) as LineEdit
	assert(edit != null)
	assert(edit.virtual_keyboard_enabled)
	assert(edit.virtual_keyboard_show_on_focus)
	var keyboard: GridContainer = dialog.find_child("InitialsKeyboard", true, false) as GridContainer
	assert(keyboard != null)
	assert(keyboard.get_child_count() >= 36)
	var enter_button: Button = dialog.find_child("InitialsEnterButton", true, false) as Button
	assert(enter_button != null)
	assert(enter_button.text == "ENTER")
	menu.queue_free()
	await get_tree().process_frame


func test_mobile_profiles_use_distinct_game_actions() -> void:
	var controls: MobileControls = MOBILE_CONTROLS_SCENE.instantiate() as MobileControls
	add_child(controls)
	controls.set_profile("yuri")
	await get_tree().process_frame
	var actions: PackedStringArray = controls.get_control_actions()
	for action_name: String in ["move_up", "move_down", "jump", "duck", "attack"]:
		assert(actions.has(action_name))
	assert(not actions.has("move_left") and not actions.has("move_right"))
	assert(controls.get_child_count() == 15)
	assert(controls.visible)
	var jump_button: TouchScreenButton = controls.get_node("Touch_jump")
	assert(jump_button.shape is CircleShape2D)
	assert(jump_button.visibility_mode == TouchScreenButton.VISIBILITY_ALWAYS)
	controls.set_profile("raph")
	actions = controls.get_control_actions()
	assert(actions == PackedStringArray(["move_left", "move_right"]))
	controls.set_profile("gabe")
	actions = controls.get_control_actions()
	assert(actions.has("jump") and actions.has("attack") and not actions.has("duck"))
	controls.set_profile("mike")
	actions = controls.get_control_actions()
	assert(actions.has("projectile") and not actions.has("duck"))
	assert(actions.has("move_up") and actions.has("move_down") and actions.has("move_left") and actions.has("move_right"))
	await get_tree().process_frame
	var up_button: TouchScreenButton = controls.get_node("Touch_move_up")
	var down_button: TouchScreenButton = controls.get_node("Touch_move_down")
	var left_button: TouchScreenButton = controls.get_node("Touch_move_left")
	var right_button: TouchScreenButton = controls.get_node("Touch_move_right")
	assert(up_button.position.y < left_button.position.y and up_button.position.y < right_button.position.y)
	assert(down_button.position.y > left_button.position.y and down_button.position.y > right_button.position.y)
	assert(left_button.position.x < up_button.position.x and right_button.position.x > up_button.position.x)
	assert(absf(up_button.position.x - down_button.position.x) < 2.0)
	assert(absf(left_button.position.y - right_button.position.y) < 2.0)
	controls.queue_free()
	await get_tree().process_frame


func test_mobile_controls_are_added_to_action_game_modes() -> void:
	for packed_scene: PackedScene in GAME_SCENES:
		var game: Node = packed_scene.instantiate()
		add_child(game)
		await get_tree().process_frame
		assert(game.get_node_or_null("MobileControls") != null)
		assert(game.get_node("MobileControls").is_in_group("mobile_game_controls"))
		var actions: PackedStringArray = game.get_node("MobileControls").get_control_actions()
		if packed_scene.resource_path.ends_with("yuri_game.tscn"):
			assert(actions.has("move_up") and actions.has("move_down") and actions.has("jump") and actions.has("duck") and actions.has("attack"))
			assert(not actions.has("move_left") and not actions.has("move_right"))
		else:
			assert(actions.has("move_left") and actions.has("move_right"))
		game.queue_free()
		await get_tree().process_frame
