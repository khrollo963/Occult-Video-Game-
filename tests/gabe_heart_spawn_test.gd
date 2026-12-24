extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")


func test_heart_timer_spawns_pickup_from_live_game_spawner() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var spawner: Node = game.get_node("Spawner")
	spawner.heart_timer = 0.01
	spawner.handle_heart_spawn(0.02)
	await get_tree().process_frame
	assert(spawner.hearts_spawned == 1)
	assert(get_tree().get_nodes_in_group("gabe_heart_pickups").size() == 1)
	game.queue_free()
	await get_tree().process_frame
