extends Node

const RAPH_SCENE: PackedScene = preload("res://scenes/levels/Raphael/raph_game.tscn")


func test_platform_generator_spaces_platforms_and_keeps_alternative_routes() -> void:
	var game: Node = RAPH_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(game.min_platform_gap <= 90.0)
	assert(game.max_platform_gap <= 112.0)
	assert(game.platform_branch_chance >= 1.0)
	assert(game.branch_min_offset >= 140.0)
	assert(game.branch_max_offset <= 240.0)
	var platforms_before: int = game.platforms.get_child_count()
	game.spawn_cursor_y = 100.0
	game.last_platform_x = 640.0
	game.rng.seed = 86214
	game._spawn_platform_above()
	var new_count: int = game.platforms.get_child_count() - platforms_before
	assert(new_count >= 2)
	var route_xs: Array[float] = []
	for platform: Node in game.platforms.get_children():
		if platform.global_position.y < 130.0 and platform.global_position.y > -50.0:
			route_xs.append(platform.global_position.x)
	assert(route_xs.size() >= 2)
	var separated_paths: int = 0
	for left_index: int in range(route_xs.size()):
		for right_index: int in range(left_index + 1, route_xs.size()):
			if absf(route_xs[left_index] - route_xs[right_index]) >= 85.0:
				separated_paths += 1
	assert(separated_paths >= 1)
	var seen_route_choices: Dictionary = {}
	for seed_value: int in range(1, 10):
		game.spawn_cursor_y = 100.0
		game.last_platform_x = 640.0
		game.rng.seed = seed_value
		game._spawn_platform_above()
		seen_route_choices[roundi(game.last_platform_x)] = true
	assert(seen_route_choices.size() >= 2)
	game.queue_free()
	await get_tree().process_frame
