extends Node

const RAPH_SCENE: PackedScene = preload("res://scenes/levels/Raphael/raph_game.tscn")
const GABE_SPAWNER_SCRIPT: Script = preload("res://scenes/levels/Gabriel/spawner.gd")


func test_raph_default_platform_gaps_are_reduced_and_stars_exist() -> void:
	var game: Node = RAPH_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(game.min_platform_gap <= 45.0)
	assert(game.max_platform_gap <= 70.0)
	assert(game._stars != null)
	assert(game._stars.get_child_count() >= 100)
	game.queue_free()
	await get_tree().process_frame


func test_gabe_hazard_frequency_is_increased() -> void:
	var spawner: Node = GABE_SPAWNER_SCRIPT.new()
	spawner.current_wave = 1
	assert(spawner.wave_hazard_bias() >= 0.49)
	spawner.current_wave = 5
	assert(spawner.wave_hazard_bias() >= 0.8)
	spawner.free()
