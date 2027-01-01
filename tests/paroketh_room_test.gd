extends Node

const ROOM_SCENE: PackedScene = preload("res://scenes/levels/Michael/paroketh_room.tscn")
const TokenScript: Script = preload("res://scenes/levels/Michael/paroketh_token.gd")


func test_paroketh_token_values_are_a_surprise_spread_of_ninety() -> void:
	var values: Array[int] = TokenScript.TOKEN_VALUES
	assert(values.size() == 8)
	var expected: Array[int] = [90, 180, 270, 360, 450, 540, 630, 720]
	var sorted_values: Array[int] = values.duplicate()
	sorted_values.sort()
	assert(sorted_values == expected)
	assert(values[0] != 90)
	assert(values[7] == 720)
	assert(values[5] == 90)


func test_paroketh_room_trial_and_shop_economy() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.reset_mike_bonus_state()
	game_manager.set_score(0)
	var room: Node = ROOM_SCENE.instantiate()
	room.skip_scene_change = true
	add_child(room)
	await get_tree().process_frame
	assert(room.current_phase() == "room")
	assert(room.get_node_or_null("GiantChest") != null)
	assert(room.perfect_trial_value() == 11160)
	assert(room.SWORD_PRICE == 1080)
	assert(room.LIFE_PRICE == 1440)
	assert(room.perfect_trial_value() >= 3 * room.SWORD_PRICE + 2 * room.LIFE_PRICE)
	room.begin_trial_dialogue()
	assert(room.current_phase() == "dialogue")
	room.choose_answer("Certainly")
	assert(room.current_phase() == "trial")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var tokens: Array = get_tree().get_nodes_in_group("paroketh_tokens")
	assert(tokens.size() == room.TOKEN_SPAWNS.size())
	var farthest_x := 0.0
	for token in tokens:
		farthest_x = maxf(farthest_x, (token as Node2D).global_position.x)
		assert((token as Node2D).global_position.x > 100.0)
	assert(farthest_x > 1400.0)
	var pickup: Node2D = tokens[0] as Node2D
	var mike: Node2D = room.get_node("Mike") as Node2D
	mike.global_position = pickup.global_position
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert(room.coin_total() > 0)
	room.on_token_collected(720, 7)
	room.on_token_collected(1080, 5)
	assert(room.coin_total() >= 1800)
	room.end_trial()
	assert(room.current_phase() == "after_trial")
	room.open_shop()
	assert(room.current_phase() == "shop")
	assert(room.buy_sword())
	assert(game_manager.get_score() == 1000)
	assert(game_manager.mike_sword_buys == 1)
	assert(room.buy_life() == false)
	room.on_token_collected(1440, 0)
	assert(room.buy_life())
	assert(game_manager.mike_extra_lives == 1)
	assert(game_manager.get_score() == 1444)
	room.leave_for_briah()
	assert(game_manager.mike_level == 6)
	room.queue_free()
	await get_tree().process_frame
	game_manager.reset_mike_bonus_state()
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false


func test_mike_extra_life_prevents_game_over() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 1
	game_manager.mike_advance_level = true
	game_manager.mike_extra_lives = 1
	var mike_scene: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")
	var game: Node = mike_scene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	mike.health = 1
	mike.die()
	assert(not mike.is_dead)
	assert(mike.health == mike.max_health)
	assert(game_manager.mike_extra_lives == 0)
	game.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	game_manager.hide_game_over()
	game_manager.reset_mike_bonus_state()
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false
