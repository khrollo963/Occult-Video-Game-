extends Node

const GABE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")
const APPLE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/apple.tscn")


func test_gabe_kill_score_and_run_metadata_include_apple_and_shot_stats() -> void:
	var game: Node = GABE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: Node = game.get_node("Gabe")
	game.award_demon_kill()
	assert(gabe.score == gabe._scaled_points(100))
	assert(game.demons_defeated == 1)
	gabe.eat_apple(10)
	var apple: Area2D = APPLE_SCENE.instantiate() as Area2D
	game.add_child(apple)
	apple.position.x = -301.0
	apple._process(0.0)
	game.record_shot_fired()
	game.record_shot_hit()
	await get_tree().process_frame
	assert(game.apples_missed == 1)
	assert(game.shots_fired == 1)
	assert(game.shots_hit == 1)
	var metadata: Dictionary = game.get_run_metadata()
	assert(int(metadata["apples_collected"]) == 1)
	assert(int(metadata["demons_defeated"]) == 1)
	game.queue_free()
	await get_tree().process_frame
