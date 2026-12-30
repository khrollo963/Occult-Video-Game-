extends Node

const YURI_SCENE: PackedScene = preload("res://scenes/levels/Uriel/yuri_game.tscn")
const COIN_SCENE: PackedScene = preload("res://scenes/levels/Uriel/runner_coin.tscn")


func test_lane_steps_are_clamped_to_four_distinct_depth_planes() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: Node = game.get_node("Yuri")
	player.set_lane(0)
	assert(player.lane_index == 0)
	assert(is_equal_approx(player._lane_target_y, game.LANE_PLAYER_Y[0]))
	player.set_lane(3)
	assert(player.lane_index == 3)
	assert(game.get_node("FourLaneRoad/RoadLane_0").size.y == 106.0)
	assert(game.LANE_PLAYER_Y[3] - game.LANE_PLAYER_Y[2] > player.JUMP_HEIGHT)
	player.set_lane(9)
	assert(player.lane_index == 3)
	game.queue_free()
	await get_tree().process_frame


func test_up_down_switch_lanes_without_jumping_or_ducking() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().physics_frame
	var player: Node = game.get_node("Yuri")
	player.shift_lane(-1)
	assert(player.lane_index == 0)
	Input.action_press("move_down")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("move_down")
	assert(player.lane_index == 1)
	assert(player._jump_offset <= 0.0)
	assert(not player.is_ducking)
	Input.action_press("jump")
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release("jump")
	assert(player._jump_offset > 0.0)
	for _frame: int in range(70):
		await get_tree().physics_frame
		if player._jump_offset <= 0.0:
			break
	assert(player._jump_offset <= 0.0)
	Input.action_press("duck")
	await get_tree().physics_frame
	assert(player.is_ducking)
	Input.action_release("duck")
	Input.action_release("jump")
	Input.action_release("move_down")
	game.queue_free()
	await get_tree().process_frame


func test_coin_tier_values_and_four_lane_placements_are_distinct() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(COIN_SCENE != null)
	var bronze: Node = game.spawn_runner_coin(0, 0)
	var silver: Node = game.spawn_runner_coin(1, 1)
	var gold: Node = game.spawn_runner_coin(2, 3)
	await get_tree().process_frame
	assert(bronze.tier == 0 and silver.tier == 1 and gold.tier == 2)
	assert(bronze.lane_index == 0 and silver.lane_index == 1 and gold.lane_index == 3)
	assert(is_equal_approx(bronze.position.y, game.LANE_PLAYER_Y[0]))
	assert(is_equal_approx(silver.position.y, game.LANE_PLAYER_Y[1]))
	assert(is_equal_approx(gold.position.y, game.LANE_PLAYER_Y[3]))
	var healing: Node = game.AREA_HEALING_COIN_SCENE.instantiate()
	healing.lane_index = 2
	game.add_child(healing)
	await get_tree().process_frame
	assert(is_equal_approx(healing.position.y, game.LANE_PLAYER_Y[2]))
	healing.queue_free()
	game.collect_coin(0, 10)
	game.collect_coin(1, 25)
	game.collect_coin(2, 50)
	assert(game.coin_score == 600)
	assert(game.coins_collected["bronze"] == 1)
	assert(game.coins_collected["silver"] == 1)
	assert(game.coins_collected["gold"] == 1)
	game.spawn_ground_obstacle(1350.0, 0)
	game.spawn_ground_obstacle(1350.0, 3)
	var obstacle_lanes: Dictionary = {}
	for obstacle: Node in game.get_tree().get_nodes_in_group("yuri_obstacles"):
		obstacle_lanes[int(obstacle.get_meta("lane", -1))] = true
	assert(obstacle_lanes.has(0) and obstacle_lanes.has(3))
	game.yuri.health = 2
	game._spawn_powerup_pickup()
	assert(game.get_healing_coin_count() == 1)
	game._spawn_powerup_pickup()
	assert(game.get_healing_coin_count() == 1)
	game.heal_yuri(1)
	assert(game.yuri.health == 3)
	game.queue_free()
	await get_tree().process_frame


func test_gold_rush_star_turns_coins_gold_for_nine_seconds() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var bronze: Node = game.spawn_runner_coin(0, 0)
	var silver: Node = game.spawn_runner_coin(1, 2)
	await get_tree().process_frame
	assert(bronze.tier == 0 and silver.tier == 1)
	var star: Area2D = game.spawn_gold_rush_star(1)
	await get_tree().process_frame
	assert(star.get_node_or_null("StarSprite") != null)
	game.activate_gold_rush()
	assert(game.is_gold_rush_active())
	assert(is_equal_approx(game.gold_rush_time_left, 9.0))
	assert(bronze.tier == 2 and silver.tier == 2)
	var rush_coin: Node = game.spawn_runner_coin(0, 3)
	await get_tree().process_frame
	assert(rush_coin.tier == 2)
	assert(rush_coin.rolled_tier == 0)
	game.handle_powerups(8.9)
	assert(game.is_gold_rush_active())
	assert(bronze.tier == 2)
	game.handle_powerups(0.2)
	assert(not game.is_gold_rush_active())
	assert(bronze.tier == 0 and silver.tier == 1)
	assert(rush_coin.tier == 0)
	game.queue_free()
	await get_tree().process_frame
