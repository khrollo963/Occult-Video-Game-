extends Node

const YURI_SCENE: PackedScene = preload("res://scenes/levels/Uriel/yuri_game.tscn")


func test_yuri_horizontal_runner_motion_and_lane_alignment() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().physics_frame
	var player: CharacterBody2D = game.get_node("Yuri") as CharacterBody2D
	var starting_x: float = player.global_position.x
	Input.action_press("move_right")
	for frame: int in range(10):
		await get_tree().physics_frame
	Input.action_release("move_right")
	assert(player.global_position.x > starting_x + 30.0)
	var moved_x: float = player.global_position.x
	Input.action_press("move_right")
	for frame: int in range(100):
		await get_tree().physics_frame
	Input.action_release("move_right")
	assert(player.global_position.x > moved_x + 100.0)
	assert(player.global_position.x <= 1130.0)
	Input.action_press("move_left")
	for frame: int in range(100):
		await get_tree().physics_frame
	Input.action_release("move_left")
	assert(player.global_position.x >= 100.0)
	assert(player.global_position.x <= 1130.0)
	assert(is_equal_approx(player.global_position.y, player._lane_blend_y - sin(player._jump_offset * PI) * 52.0))
	game.queue_free()
	await get_tree().process_frame


func test_yuri_duck_and_jump_are_visible_player_states() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().physics_frame
	var player: CharacterBody2D = game.get_node("Yuri") as CharacterBody2D
	Input.action_press("duck")
	await get_tree().physics_frame
	assert(player.is_ducking)
	assert(is_equal_approx((player.collision_shape.shape as RectangleShape2D).size.y, 36.0))
	Input.action_release("duck")
	await get_tree().physics_frame
	assert(not player.is_ducking)
	Input.action_press("jump")
	for frame: int in range(2):
		await get_tree().physics_frame
	Input.action_release("jump")
	assert(player._jump_offset > 0.0)
	for frame: int in range(20):
		await get_tree().physics_frame
	assert(player._jump_offset > 0.0)
	assert(player.global_position.y < player._lane_blend_y)
	game.queue_free()
	await get_tree().process_frame


func test_enter_charge_red_tint_speed_and_hazard_destruction() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: CharacterBody2D = game.get_node("Yuri") as CharacterBody2D
	var hazard: Area2D = game.spawn_ground_obstacle(player.global_position.x + 220.0, player.lane_index)
	await get_tree().process_frame
	player.bull_charge_attack()
	await get_tree().physics_frame
	assert(player._charge_speed_time > 0.0)
	assert(player.anim.modulate.r > player.anim.modulate.g)
	assert(not is_instance_valid(hazard))
	game.queue_free()
	await get_tree().process_frame


func test_charge_moves_player_forward_and_clears_obstacle_in_path() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().physics_frame
	var player: CharacterBody2D = game.get_node("Yuri") as CharacterBody2D
	player.set_lane(1)
	await get_tree().physics_frame
	var hazard: Area2D = game.spawn_ground_obstacle(player.global_position.x + 160.0, player.lane_index)
	await get_tree().physics_frame
	var starting_x: float = player.global_position.x
	player.bull_charge_attack()
	for frame: int in range(5):
		await get_tree().physics_frame
	assert(player.global_position.x > starting_x + 40.0)
	assert(not is_instance_valid(hazard) or hazard.is_queued_for_deletion())
	assert(player.anim.modulate.r > player.anim.modulate.g)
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
