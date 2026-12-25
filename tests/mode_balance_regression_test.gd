extends Node

const RAPH_SCENE: PackedScene = preload("res://scenes/levels/Raphael/raph_game.tscn")
const GABE_SPAWNER_SCRIPT: Script = preload("res://scenes/levels/Gabriel/spawner.gd")


func test_raph_default_platform_gaps_are_reduced_and_stars_exist() -> void:
	var game: Node = RAPH_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(game.min_platform_gap >= 80.0)
	assert(game.max_platform_gap >= 120.0)
	assert(game._stars != null)
	assert(game._stars.get_child_count() >= 100)
	game.queue_free()
	await get_tree().process_frame


func test_gabe_demon_spawn_batch_obeys_base_abundance_score_bonus_and_cap() -> void:
	var spawner: Node = GABE_SPAWNER_SCRIPT.new()
	assert(spawner.spawn_batch_for_score(0, 0, 4) == 2)
	assert(spawner.spawn_batch_for_score(0, 2, 2) == 2)
	assert(spawner.spawn_batch_for_score(400, 0, 4) == 3)
	assert(spawner.spawn_batch_for_score(800, 0, 4) == 4)
	assert(spawner.spawn_batch_for_score(0, 3, 4) == 1)
	assert(spawner.spawn_batch_for_score(0, 4, 0) == 0)
	spawner.free()


func test_gabe_heart_frequency_increases_and_demon_spawn_is_slightly_slower() -> void:
	var spawner: Node = GABE_SPAWNER_SCRIPT.new()
	assert(spawner.spawn_interval == 1.9)
	assert(spawner.heart_timer == 0.8)
	assert(spawner.MAX_DEMONS_ALIVE == 4)
	for _index: int in range(20):
		var delay: float = spawner.next_demon_spawn_delay()
		assert(delay >= 1.45 and delay <= 2.35)
	assert(spawner.heart_spawn_chance() > 0.29)
	spawner.current_wave = 1
	assert(spawner.wave_hazard_bias() >= 0.49)
	spawner.current_wave = 5
	assert(spawner.wave_hazard_bias() >= 0.8)
	spawner.free()
