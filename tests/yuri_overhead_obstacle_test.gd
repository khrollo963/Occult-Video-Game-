extends Node

const YURI_SCENE: PackedScene = preload("res://scenes/levels/Uriel/yuri_game.tscn")
const OVERHEAD_SCENE: PackedScene = preload("res://scenes/levels/Uriel/obstacle_overhead.tscn")


func test_overhead_bar_hits_standing_yuri_but_clears_ducking_yuri() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var yuri: CharacterBody2D = game.get_node("Yuri")
	var obstacle: Area2D = OVERHEAD_SCENE.instantiate()
	obstacle.set_game(game)
	yuri.position = Vector2(260.0, 585.0)
	yuri.velocity = Vector2.ZERO
	obstacle.position = Vector2(260.0, 540.0)
	game.add_child(obstacle)
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert(yuri.health == yuri.max_health - 1)
	assert(obstacle.is_queued_for_deletion())
	game.queue_free()
	await get_tree().process_frame

	var duck_game: Node = YURI_SCENE.instantiate()
	add_child(duck_game)
	await get_tree().process_frame
	var duck_yuri: CharacterBody2D = duck_game.get_node("Yuri")
	duck_yuri.position = Vector2(260.0, 585.0)
	duck_yuri.velocity = Vector2.ZERO
	duck_yuri.is_ducking = true
	duck_yuri._set_hitbox(true)
	var duck_obstacle: Area2D = OVERHEAD_SCENE.instantiate()
	duck_obstacle.set_game(duck_game)
	duck_obstacle.position = Vector2(260.0, 526.0)
	duck_game.add_child(duck_obstacle)
	await get_tree().physics_frame
	assert(duck_yuri.health == duck_yuri.max_health)
	assert(is_instance_valid(duck_obstacle))
	duck_game.queue_free()
	await get_tree().process_frame
