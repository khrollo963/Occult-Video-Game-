extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")
const SCORPION_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/scorpion.tscn")
const POWERUP_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_powerup.tscn")


func test_scorpion_waits_until_delayed_spawn_and_is_ground_height() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(game._scorpion_spawn_timer >= game.scorpion_initial_delay - 0.2)
	assert(get_tree().get_nodes_in_group("gabe_scorpions").is_empty())
	game.spawn_scorpion()
	var scorpion: Node2D = get_tree().get_first_node_in_group("gabe_scorpions") as Node2D
	assert(scorpion != null)
	assert(is_equal_approx(scorpion.position.y, 632.0))
	assert(is_equal_approx(scorpion.position.x, 1270.0))
	var gabe: Node = game.get_node("Gabe")
	var initial_score: int = gabe.score
	scorpion.die()
	assert(game.scorpions_killed == 1)
	assert(gabe.score == initial_score + gabe._scaled_points(500))
	game.queue_free()
	await get_tree().process_frame


func test_scorpion_moves_fast_and_fires_fixed_direction_projectiles_that_damage_gabe_on_contact() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: CharacterBody2D = game.get_node("Gabe") as CharacterBody2D
	var scorpion: Area2D = SCORPION_SCENE.instantiate() as Area2D
	game.add_child(scorpion)
	await get_tree().process_frame
	assert(is_equal_approx(scorpion.move_speed, 182.28))
	assert(scorpion.collision_mask & 1 == 1)
	var projectile: Area2D = load("res://scenes/levels/Gabriel/scorpion_projectile.tscn").instantiate() as Area2D
	projectile.global_position = Vector2(500.0, 200.0)
	projectile.direction = Vector2.LEFT
	game.add_child(projectile)
	await get_tree().process_frame
	var initial_direction: Vector2 = projectile.direction
	gabe.global_position = Vector2(500.0, 600.0)
	projectile._process(0.1)
	assert(projectile.direction == initial_direction)
	assert(projectile.global_position.x < 500.0)
	assert(is_zero_approx(projectile.global_position.y - 200.0))
	var health_before: int = gabe.health
	projectile._on_body_entered(gabe)
	assert(gabe.health == health_before - 1)
	game.queue_free()
	await get_tree().process_frame


func test_phoenix_pickup_drop_is_rare_and_has_smaller_collision_radius() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(is_equal_approx(game.phoenix_drop_chance, 0.196))
	assert(is_equal_approx(game.phoenix_duration, 8.0))
	var phoenix: Area2D = POWERUP_SCENE.instantiate() as Area2D
	phoenix.powerup_type = "fire"
	game.add_child(phoenix)
	await get_tree().process_frame
	var shape: CollisionShape2D = phoenix.get_node("CollisionShape2D") as CollisionShape2D
	assert(is_equal_approx((shape.shape as CircleShape2D).radius, 12.0))
	game.queue_free()
	await get_tree().process_frame


func test_gabe_wave_twenty_multiplies_every_score_award_and_caps_at_thirty_six_percent() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: Node = game.get_node("Gabe")
	var spawner: Node = game.get_node("Spawner")
	assert(spawner.WAVE_COUNT == 20)
	assert(is_equal_approx(spawner.score_multiplier(), 1.018))
	spawner.current_wave = 20
	assert(is_equal_approx(spawner.score_multiplier(), 1.36))
	var apple_before: int = gabe.score
	gabe.eat_apple(10)
	assert(gabe.score == apple_before + 14)
	var demon_before: int = gabe.score
	game.award_demon_kill()
	assert(gabe.score == demon_before + 136)
	var scorpion_before: int = gabe.score
	game.award_scorpion_kill()
	assert(gabe.score == scorpion_before + 680)
	var clock_before: int = gabe.score
	game.activate_clock_powerup()
	assert(gabe.score == clock_before + 408)
	spawner.current_wave = 25
	assert(is_equal_approx(spawner.score_multiplier(), 1.36))
	Engine.time_scale = 1.0
	game.queue_free()
	await get_tree().process_frame
