extends Node

const RAPH_SCENE: PackedScene = preload("res://scenes/levels/Raphael/raph_game.tscn")


func test_platform_generator_spaces_platforms_and_keeps_alternative_routes() -> void:
	var game: Node = RAPH_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(game.min_platform_gap >= 90.0)
	assert(game.max_platform_gap <= 185.0)
	assert(game.platform_branch_chance >= 0.1)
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
		if platform.global_position.y < 130.0 and platform.global_position.y > -140.0:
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
	for leftover: Node in game.platforms.get_children():
		leftover.free()
	for chalice_node: Node in get_tree().get_nodes_in_group("raph_chalices"):
		chalice_node.free()
	game.rng.seed = 44117
	game._spawn_starting_platforms()
	await get_tree().process_frame
	var spike_count: int = 0
	var breaking_count: int = 0
	var pad_count: int = 0
	var pads_under_platforms: int = 0
	var pad_ys: Array[float] = []
	for child: Node in game.platforms.get_children():
		if child.is_in_group("raph_platforms") and str(child.get("platform_kind")) == "spike":
			spike_count += 1
		if child.is_in_group("raph_platforms") and str(child.get("platform_kind")) == "breaking":
			breaking_count += 1
		if child.is_in_group("raph_jump_pad"):
			pad_count += 1
			pad_ys.append((child as Node2D).global_position.y)
			var nearest_platform_y: float = 100000.0
			var nearest_delta: float = 100000.0
			for platform: Node in game.platforms.get_children():
				if not platform.is_in_group("raph_platforms"):
					continue
				var delta_x: float = absf((platform as Node2D).global_position.x - (child as Node2D).global_position.x)
				if delta_x > 20.0:
					continue
				var delta_y: float = absf((platform as Node2D).global_position.y - (child as Node2D).global_position.y)
				if delta_y < nearest_delta:
					nearest_delta = delta_y
					nearest_platform_y = (platform as Node2D).global_position.y
			if nearest_delta < 80.0 and (child as Node2D).global_position.y > nearest_platform_y:
				pads_under_platforms += 1
	assert(spike_count >= 4)
	assert(breaking_count >= 1)
	assert(pad_count >= 1)
	assert(pads_under_platforms == 0)
	pad_ys.sort()
	for pad_index: int in range(1, pad_ys.size()):
		assert(absf(pad_ys[pad_index] - pad_ys[pad_index - 1]) >= 400.0)
	assert(get_tree().get_nodes_in_group("raph_chalices").size() >= 2)
	game.queue_free()
	await get_tree().process_frame


func test_raph_opening_rungs_stay_within_a_makeable_bounce() -> void:
	var game: Node = RAPH_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var platforms: Array[Node2D] = []
	for child: Node in game.platforms.get_children():
		if child.is_in_group("raph_platforms"):
			platforms.append(child as Node2D)
	assert(platforms.size() > 5)
	for platform: Node2D in platforms:
		if platform.position.y >= 619.0 or platform.position.y <= 620.0 - 156.0 * 3.0:
			continue
		var nearest_drop: float = 100000.0
		for other: Node2D in platforms:
			if other.position.y <= platform.position.y:
				continue
			nearest_drop = minf(nearest_drop, other.position.y - platform.position.y)
		assert(nearest_drop <= 156.0)
	game.queue_free()
	await get_tree().process_frame
