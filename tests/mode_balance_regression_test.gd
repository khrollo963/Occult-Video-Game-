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


func test_gabe_demon_spawn_batch_obeys_gradual_score_scaling_and_cap() -> void:
	var spawner: Node = GABE_SPAWNER_SCRIPT.new()
	assert(spawner.spawn_batch_for_score(0, 0, 4) == 1)
	assert(spawner.spawn_batch_for_score(0, 2, 2) == 1)
	assert(spawner.spawn_batch_for_score(499, 0, 4) == 1)
	assert(spawner.spawn_batch_for_score(500, 0, 4) == 1)
	assert(spawner.spawn_batch_for_score(1000, 0, 4) == 2)
	assert(spawner.spawn_batch_for_score(10000, 0, 4) == 2)
	assert(spawner.spawn_batch_for_score(500, 2, 4) == 1)
	assert(spawner.spawn_batch_for_score(1000, 3, 4) == 1)
	assert(spawner.spawn_batch_for_score(0, 3, 4) == 1)
	assert(spawner.spawn_batch_for_score(0, 4, 0) == 0)
	assert(spawner.next_demon_spawn_delay_for_score(1000) < spawner.next_demon_spawn_delay_for_score(0) + 0.7)
	spawner.free()


func test_gabe_heart_frequency_increases_and_demon_spawn_gradually_scales_with_score() -> void:
	var spawner: Node = GABE_SPAWNER_SCRIPT.new()
	assert(spawner.spawn_interval == 4.0)
	assert(spawner.heart_timer == 0.8)
	assert(spawner.MAX_DEMONS_ALIVE == 4)
	for _index: int in range(20):
		var delay: float = spawner.next_demon_spawn_delay_for_score(0)
		assert(delay >= 3.65 and delay <= 4.35)
	assert(spawner.next_demon_spawn_delay_for_score(1000) < 3.65)
	assert(spawner.heart_spawn_chance() > 0.29)
	spawner.current_wave = 1
	assert(spawner.wave_hazard_bias() >= 0.42)
	spawner.current_wave = 20
	assert(spawner.wave_hazard_bias() >= 0.89)
	assert(spawner.WAVE_COUNT == 20)
	assert(is_equal_approx(spawner.score_multiplier(), 1.36))
	spawner.current_wave = 1
	assert(is_equal_approx(spawner.score_multiplier(), 1.018))
	spawner.free()
