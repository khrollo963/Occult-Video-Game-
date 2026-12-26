extends Node

const RAPH_SCENE: PackedScene = preload("res://scenes/levels/Raphael/raph_game.tscn")


func test_platform_generator_adds_multiple_routes_upward() -> void:
	var game: Node = RAPH_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var platforms_before: int = game.platforms.get_child_count()
	game.spawn_cursor_y = 100.0
	game.last_platform_x = 640.0
	game.rng.seed = 86214
	game._spawn_platform_above()
	var new_count: int = game.platforms.get_child_count() - platforms_before
	assert(new_count >= 2)
	var route_xs: Array[float] = []
	for platform: Node in game.platforms.get_children():
		if platform.global_position.y < 100.0 and platform.global_position.y > -100.0:
			route_xs.append(platform.global_position.x)
	assert(route_xs.size() >= 2)
	var has_alternative_route: bool = false
	for left_x: float in route_xs:
		for right_x: float in route_xs:
			if absf(left_x - right_x) > 140.0:
				has_alternative_route = true
	assert(has_alternative_route)
	game.queue_free()
	await get_tree().process_frame
