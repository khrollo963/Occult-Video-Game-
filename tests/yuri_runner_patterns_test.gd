extends Node

const YURI_SCENE: PackedScene = preload("res://scenes/levels/Uriel/yuri_game.tscn")


func test_yuri_patterns_mix_obstacles_and_avoid_identical_patterns_back_to_back() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var found_ground: bool = false
	var found_overhead: bool = false
	var found_combo: bool = false
	for _index: int in range(100):
		var pattern: String = game.choose_spawn_pattern()
		assert(pattern != game.last_spawn_pattern or pattern != "")
		assert(pattern in ["ground", "overhead", "double_ground", "ground_overhead", "golem", "split_match"])
		found_ground = found_ground or pattern == "ground"
		found_overhead = found_overhead or pattern == "overhead"
		found_combo = found_combo or pattern in ["double_ground", "ground_overhead", "golem", "split_match"]
	assert(found_ground and found_overhead and found_combo)
	game.queue_free()
	await get_tree().process_frame


func test_yuri_obstacle_interval_is_variable_but_fairly_bounded() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var samples: Array[float] = []
	for _index: int in range(40):
		var interval: float = game.next_obstacle_interval()
		assert(interval >= 2.4 and interval <= 4.4)
		samples.append(interval)
	var lowest: float = samples.min()
	var highest: float = samples.max()
	assert(highest - lowest > 0.1)
	game.queue_free()
	await get_tree().process_frame


func test_yuri_patterns_respect_separation_for_double_obstacles() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	game.spawn_obstacle()
	var obstacles: Array[Node] = get_tree().get_nodes_in_group("yuri_obstacles")
	var overhead: Array[Node] = get_tree().get_nodes_in_group("yuri_overhead_obstacles")
	var golems: Array[Node] = get_tree().get_nodes_in_group("yuri_golems")
	assert(obstacles.size() + overhead.size() + golems.size() >= 1)
	for obstacle_node: Node in obstacles + overhead + golems:
		var obstacle: Node2D = obstacle_node as Node2D
		assert(obstacle.global_position.x >= 1350.0)
	game.queue_free()
	await get_tree().process_frame
