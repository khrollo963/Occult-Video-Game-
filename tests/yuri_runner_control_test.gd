extends Node

const YURI_SCENE: PackedScene = preload("res://scenes/levels/Uriel/yuri_game.tscn")


func test_yuri_stays_on_the_run_line_without_left_right_motion() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().physics_frame
	var player: CharacterBody2D = game.get_node("Yuri") as CharacterBody2D
	var starting_x: float = player.global_position.x
	Input.action_press("move_right")
	Input.action_press("move_left")
	for frame: int in range(12):
		await get_tree().physics_frame
	Input.action_release("move_right")
	Input.action_release("move_left")
	assert(is_equal_approx(player.global_position.x, starting_x))
	assert(is_equal_approx(player.global_position.x, player.RUN_X))
	game.queue_free()
	await get_tree().process_frame


func test_up_down_change_lanes_while_space_and_shift_jump_and_duck() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().physics_frame
	var player: CharacterBody2D = game.get_node("Yuri") as CharacterBody2D
	assert(player.lane_index == player.PLAY_LANE)
	Input.action_press("move_up")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("move_up")
	assert(player.lane_index == player.PLAY_LANE - 1)
	assert(player._jump_offset <= 0.0)
	for frame: int in range(16):
		await get_tree().physics_frame
	Input.action_press("move_down")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("move_down")
	assert(player.lane_index == player.PLAY_LANE)
	assert(not player.is_ducking)
	for frame: int in range(16):
		await get_tree().physics_frame
	Input.action_press("duck")
	await get_tree().physics_frame
	assert(player.is_ducking)
	assert(is_equal_approx((player.collision_shape.shape as RectangleShape2D).size.y, 30.0))
	Input.action_release("duck")
	await get_tree().physics_frame
	assert(not player.is_ducking)
	Input.action_press("jump")
	for frame: int in range(2):
		await get_tree().physics_frame
	Input.action_release("jump")
	assert(player._jump_offset > 0.0)
	for frame: int in range(8):
		await get_tree().physics_frame
	assert(player._jump_offset > 0.0)
	assert(player.global_position.y < player._lane_blend_y)
	Input.action_release("jump")
	Input.action_release("duck")
	Input.action_release("move_up")
	Input.action_release("move_down")
	game.queue_free()
	await get_tree().process_frame


func test_enter_charge_red_tint_and_golem_break() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	game.set_process(false)
	var player: CharacterBody2D = game.get_node("Yuri") as CharacterBody2D
	var golem: Area2D = game.spawn_golem_obstacle(player.global_position.x + 120.0, player.lane_index)
	await get_tree().process_frame
	player.bull_charge_attack()
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert(player._charge_speed_time > 0.0)
	assert(player.global_position.x > player.RUN_X)
	assert(player.anim.modulate.r > player.anim.modulate.g)
	assert(bool(golem.get("_broken")))
	for _frame: int in range(50):
		await get_tree().physics_frame
		if player._charge_speed_time <= 0.0:
			break
	assert(is_equal_approx(player.global_position.x, player.RUN_X))
	game.queue_free()
	await get_tree().process_frame


func test_charge_does_not_clear_ground_spikes() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().physics_frame
	game.set_process(false)
	var player: CharacterBody2D = game.get_node("Yuri") as CharacterBody2D
	var hazard: Area2D = game.spawn_ground_obstacle(player.global_position.x + 480.0, player.lane_index)
	await get_tree().physics_frame
	var starting_x: float = player.global_position.x
	player.bull_charge_attack()
	var lunged: bool = false
	for frame: int in range(50):
		await get_tree().physics_frame
		if player.global_position.x > starting_x + 8.0:
			lunged = true
		if player._charge_speed_time <= 0.0:
			break
	assert(lunged)
	assert(is_equal_approx(player.global_position.x, starting_x))
	assert(is_instance_valid(hazard) and not hazard.is_queued_for_deletion())
	game.queue_free()
	await get_tree().process_frame


func test_ground_hazards_are_centered_on_their_assigned_player_lane() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	for lane_index: int in range(4):
		game.spawn_ground_obstacle(1350.0, lane_index)
	await get_tree().process_frame
	for obstacle: Node in get_tree().get_nodes_in_group("yuri_obstacles"):
		var lane_index: int = int(obstacle.get_meta("lane"))
		assert(is_equal_approx(obstacle.position.y, game.LANE_OBSTACLE_Y[lane_index]))
	game.queue_free()
	await get_tree().process_frame
