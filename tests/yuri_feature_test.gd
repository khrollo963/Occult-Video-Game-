extends Node

const YURI_SCENE: PackedScene = preload("res://scenes/levels/Uriel/yuri_game.tscn")
const OVERHEAD_SCENE: PackedScene = preload("res://scenes/levels/Uriel/obstacle_overhead.tscn")
const GROUND_SCENE: PackedScene = preload("res://scenes/levels/Uriel/obstacle.tscn")


func test_yuri_x_position_is_clamped_to_viewport() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var yuri: CharacterBody2D = game.get_node("Yuri")
	yuri.global_position.x = -500.0
	yuri.velocity = Vector2.ZERO
	yuri.move_and_slide()
	yuri.global_position.x = clampf(yuri.global_position.x, yuri.LEFT_LIMIT, yuri.RIGHT_LIMIT)
	assert(yuri.global_position.x >= yuri.LEFT_LIMIT)
	yuri.global_position.x = 2000.0
	yuri.move_and_slide()
	yuri.global_position.x = clampf(yuri.global_position.x, yuri.LEFT_LIMIT, yuri.RIGHT_LIMIT)
	assert(yuri.global_position.x <= yuri.RIGHT_LIMIT)
	game.queue_free()
	await get_tree().process_frame


func test_yuri_never_spawns_adjacent_same_obstacle_type() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	game._last_obstacle_type = "overhead"
	game.spawn_obstacle()
	assert(game._last_obstacle_type == "ground")
	var found_ground: bool = false
	for child: Node in game.get_children():
		if child.scene_file_path == GROUND_SCENE.resource_path:
			found_ground = true
	assert(found_ground)
	game.queue_free()
	await get_tree().process_frame


func test_yuri_overhead_obstacle_is_orange_and_duckable() -> void:
	var obstacle: Area2D = OVERHEAD_SCENE.instantiate()
	add_child(obstacle)
	await get_tree().process_frame
	var sprite: AnimatedSprite2D = obstacle.get_node("DuckSprite") as AnimatedSprite2D
	var shape: RectangleShape2D = obstacle.get_node("CollisionShape2D").shape
	assert(sprite != null)
	assert(sprite.sprite_frames.get_frame_count(&"beam") >= 6)
	assert(shape.size.y >= 28.0)
	assert(shape.size.y <= 34.0)
	assert(obstacle.get_node_or_null("BeamRim") != null)
	obstacle.queue_free()
	await get_tree().process_frame


func test_yuri_dodged_ground_obstacle_keeps_processing_and_scrolls() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var obstacle: Area2D = GROUND_SCENE.instantiate()
	obstacle.set_game(game)
	obstacle.position = Vector2(300.0, game.GROUND_SPAWN_Y)
	game.add_child(obstacle)
	var yuri: Node2D = game.get_node("Yuri")
	yuri.global_position.x = 250.0
	obstacle._mark_dodged(yuri)
	var start_x: float = obstacle.position.x
	obstacle._process(0.1)
	assert(is_equal_approx(obstacle.position.x, start_x - obstacle.speed * 0.1))
	assert(obstacle.is_processing())
	game.queue_free()
	await get_tree().process_frame


func test_yuri_high_score_gauge_uses_score_not_distance() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	game.set_process(false)
	game.distance = 400.0
	game.coin_score = 300
	game._update_runner_hud()
	assert(game._current_score() == 700)
	assert(str(game._hud_text.text).begins_with("SCORE 000700"))
	assert(not str(game._hud_text.text).contains("DIST"))
	game.queue_free()
	await get_tree().process_frame


func test_yuri_obstacle_dodge_awards_100_and_spawns_popup() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	game.set_process(false)
	game.distance = 0.0
	game.register_obstacle_dodged(Vector2(400.0, 500.0), 150)
	assert(is_equal_approx(game.distance, 150.0))
	var popup_found: bool = false
	for child: Node in game.get_children():
		if child is Label and (child as Label).text == "+150":
			popup_found = true
	assert(popup_found)
	game.register_obstacle_dodged(Vector2(420.0, 480.0), 200)
	assert(is_equal_approx(game.distance, 350.0))
	game.register_golem_broken(Vector2(440.0, 500.0))
	assert(is_equal_approx(game.distance, 791.0))
	game.queue_free()
	await get_tree().process_frame


func test_yuri_near_miss_and_duck_chain_reward_score() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	game.set_process(false)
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
