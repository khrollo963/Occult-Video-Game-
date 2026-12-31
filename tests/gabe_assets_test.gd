extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")
const APPLE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/apple.tscn")
const HEART_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/heart_pickup.tscn")


func test_demon_batch_size_increases_gradually_with_score_and_caps_at_two() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var spawner: Node = game.get_node("Spawner")
	assert(is_equal_approx(spawner.spawn_interval, 4.0))
	assert(spawner.demon_spawn_timer <= 4.0)
	assert(spawner.demon_batch_size_for_score(0) == 1)
	assert(spawner.demon_batch_size_for_score(499) == 1)
	assert(spawner.demon_batch_size_for_score(500) == 1)
	assert(spawner.demon_batch_size_for_score(1000) == 2)
	assert(spawner.demon_batch_size_for_score(10000) == 2)
	assert(spawner.next_demon_spawn_delay_for_score(1000) < spawner.next_demon_spawn_delay_for_score(0) + 0.7)
	game.queue_free()
	await get_tree().process_frame


func test_apple_weights_and_values() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var spawner: Node = game.get_node("Spawner")
	assert(spawner.roll_apple_type() in ["green", "red", "yellow"])
	var apple: Area2D = APPLE_SCENE.instantiate()
	game.add_child(apple)
	apple.setup("green")
	assert(apple.point_value == 10)
	apple.setup("red")
	assert(apple.point_value == 20)
	apple.setup("yellow")
	assert(apple.point_value == 30)
	game.queue_free()
	await get_tree().process_frame


func test_spawn_batches_are_staggered_and_respect_alive_cap() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var spawner: Node = game.get_node("Spawner")
	spawner.spawn_interval = 0.2
	spawner.minimum_spawn_interval = 0.2
	spawner.demon_interval_jitter = 0.0
	spawner.demon_spawn_timer = 0.01
	spawner.update_demon_spawns(0.02)
	assert(spawner.demon_spawn_index == 1)
	assert(get_tree().get_nodes_in_group("gabe_demons").size() == 1)
	spawner.demon_spawn_timer = 0.01
	spawner.update_demon_spawns(0.02)
	assert(spawner.demon_spawn_index == 2)
	get_node("/root/GameManager").set_score(1000)
	spawner.spawn_demon_batch(4)
	assert(spawner.demon_spawn_index == 4)
	assert(get_tree().get_nodes_in_group("gabe_demons").size() == 4)
	spawner.spawn_demon_batch(4)
	assert(spawner.demon_spawn_index == 4)
	game.queue_free()
	await get_tree().process_frame


func test_demon_moves_smoothly_toward_gabe_without_patrol_reversals() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var demon: Area2D = load("res://scenes/levels/Gabriel/demon.tscn").instantiate()
	demon.global_position = Vector2(1000.0, 250.0)
	game.add_child(demon)
	await get_tree().process_frame
	var start_x: float = demon.global_position.x
	demon._process(1.0)
	assert(demon.global_position.x < start_x)
	assert(demon.global_position.x > 220.0)
	game.queue_free()
	await get_tree().process_frame


func test_heart_pickup_heals_exactly_one_hp_up_to_max() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: Node = game.get_node("Gabe")
	var heart: Area2D = HEART_SCENE.instantiate()
	game.add_child(heart)
	gabe.health = 1
	heart._on_body_entered(gabe)
	assert(gabe.health == 2)
	gabe.health = gabe.max_health
	heart._on_body_entered(gabe)
	assert(gabe.health == gabe.max_health)
	assert(game.get_node("Spawner").heart_spawn_chance() > 0.27)
	var spawner: Node = game.get_node("Spawner")
	spawner.heart_timer = 0.01
	spawner.handle_heart_spawn(0.02)
	assert(spawner.hearts_spawned == 1)
	game.queue_free()
	await get_tree().process_frame


func test_apple_pickup_awards_variant_score() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: Node = game.get_node("Gabe")
	var score_before: int = gabe.score
	gabe.eat_apple(30)
	assert(gabe.score == score_before + gabe._scaled_points(30))
	game.queue_free()
	await get_tree().process_frame
