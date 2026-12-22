extends Node

const YURI_SCENE: PackedScene = preload("res://scenes/levels/Uriel/yuri_game.tscn")


func test_yuri_near_miss_and_duck_chain_reward_score() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	game.distance = 100.0
	game.combo_streak = 2
	game.register_near_miss()
	assert(game.near_miss_count == 1)
	assert(game.combo_streak == 3)
	assert(game.distance == 175.0)
	game.register_duck_chain()
	game.register_duck_chain()
	assert(game.distance == 175.0)
	game.register_duck_chain()
	assert(game.distance == 225.0)
	assert(game.duck_chain_count == 3)
	game.queue_free()
	await get_tree().process_frame
