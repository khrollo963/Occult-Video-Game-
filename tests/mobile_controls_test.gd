extends Node

const MOBILE_CONTROLS_SCENE: PackedScene = preload("res://scenes/UI/mobile_controls.tscn")
const GAME_SCENES: Array[PackedScene] = [
	preload("res://scenes/levels/Michael/mike_game.tscn"),
	preload("res://scenes/levels/Gabriel/gabe_game.tscn"),
	preload("res://scenes/levels/Uriel/yuri_game.tscn"),
	preload("res://scenes/levels/Raphael/raph_game.tscn"),
]


func test_mobile_controls_expose_multitouch_gameplay_actions() -> void:
	var controls: MobileControls = MOBILE_CONTROLS_SCENE.instantiate() as MobileControls
	add_child(controls)
	await get_tree().process_frame
	var actions: PackedStringArray = controls.get_control_actions()
	for action_name: String in ["move_left", "move_right", "jump", "duck", "attack"]:
		assert(actions.has(action_name))
	assert(controls.get_child_count() == 15)
	assert(controls.visible)
	var left_button: TouchScreenButton = controls.get_node("Touch_move_left")
	assert(left_button.shape is CircleShape2D)
	assert(left_button.shape.radius > 24.0)
	assert(left_button.visibility_mode == TouchScreenButton.VISIBILITY_ALWAYS)
	controls.queue_free()
	await get_tree().process_frame


func test_mobile_controls_are_added_to_action_game_modes() -> void:
	for packed_scene: PackedScene in GAME_SCENES:
		var game: Node = packed_scene.instantiate()
		add_child(game)
		await get_tree().process_frame
		assert(game.get_node_or_null("MobileControls") != null)
		assert(game.get_node("MobileControls").is_in_group("mobile_game_controls"))
		assert(game.get_node("MobileControls").get_control_actions().has("jump"))
		game.queue_free()
		await get_tree().process_frame
