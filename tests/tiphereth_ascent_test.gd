extends Node

const MikeScene: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")
const StageScript: Script = preload("res://scenes/levels/Michael/mike_stages.gd")


func test_tiphereth_is_a_solar_stairway_with_ladders_boosts_and_swords() -> void:
	var course: Dictionary = StageScript.course_for(6)
	assert(float(course.height) >= 4000.0)
	assert(course.goal.y <= 220.0)
	assert((course.spawn as Vector2).y >= 4000.0)
	assert(course.ladders.size() >= 5)
	assert(course.boost_pads.size() >= 4)
	assert(course.collectibles.size() == 3)
	assert(course.enemies.size() >= 8)
	assert(course.platforms.size() >= 27)
	assert(course.has("moving_platforms"))
	var ids: Array[int] = []
	var has_enemy_sword := false
	for entry: Variant in course.collectibles:
		var spec: Dictionary = entry
		ids.append(int(spec.get("id", -1)))
		if str(spec.get("source", "")) == "enemy":
			has_enemy_sword = true
	ids.sort()
	assert(ids == [15, 16, 17])
	assert(has_enemy_sword)
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 6
	game_manager.mike_advance_level = true
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().physics_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	assert(mike.global_position.y >= 4000.0)
	assert(get_tree().get_nodes_in_group("mike_ladders").size() >= 5)
	assert(get_tree().get_nodes_in_group("mike_boost_pads").size() >= 4)
	assert(get_tree().get_nodes_in_group("mike_hidden_doors").size() == 1)
	assert(get_tree().get_nodes_in_group("mike_moving_platforms").size() >= 1)
	var camera: Camera2D = mike.get_node("Camera2D")
	assert(camera.limit_bottom >= 4000)
	var dropper: Node = null
	for enemy: Node in get_tree().get_nodes_in_group("mike_enemies"):
		if enemy.has_meta("drops_collectible"):
			dropper = enemy
			break
	assert(dropper != null)
	assert(int(dropper.get_meta("drops_collectible")) == 17)
	var spawn_at: Vector2 = (dropper as Node2D).global_position
	(dropper as Node2D).global_position.y = float(course.death_y) + 36.0
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().create_timer(0.45).timeout
	var dropped: Node2D = null
	for collectible: Node in get_tree().get_nodes_in_group("mike_collectibles"):
		if str(collectible.name).begins_with("EnemyCollectible_"):
			dropped = collectible as Node2D
			break
	assert(dropped != null)
	assert(dropped.global_position.y < float(course.death_y) - 40.0)
	assert(absf(dropped.global_position.x - spawn_at.x) < 80.0)
	game.queue_free()
	await get_tree().process_frame
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false


func test_tiphereth_first_ladder_lands_mike_on_the_shrine() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 6
	game_manager.mike_advance_level = true
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().physics_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	var ladder: Area2D = get_tree().get_nodes_in_group("mike_ladders")[0] as Area2D
	mike.global_position = Vector2(ladder.global_position.x, 4160.0)
	await get_tree().physics_frame
	Input.action_press("move_up")
	for _frame: int in range(90):
		await get_tree().physics_frame
		if mike.global_position.y <= 4005.0:
			break
	Input.action_release("move_up")
	for _settle: int in range(16):
		await get_tree().physics_frame
		if mike.is_on_floor() and mike.global_position.y < 4010.0:
			break
	assert(mike.is_on_floor())
	assert(mike.global_position.y <= 4010.0)
	assert(mike.global_position.y >= 3960.0)
	game.queue_free()
	await get_tree().process_frame
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false


func test_tiphereth_ladder_and_boost_pad_lift_mike() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 6
	game_manager.mike_advance_level = true
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().physics_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	var ladder: Area2D = get_tree().get_nodes_in_group("mike_ladders")[0] as Area2D
	mike.global_position = ladder.global_position + Vector2(0.0, 90.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var start_y: float = mike.global_position.y
	Input.action_press("move_up")
	for _frame: int in range(16):
		await get_tree().physics_frame
	Input.action_release("move_up")
	assert(mike.global_position.y < start_y - 18.0)
	var pad: Area2D = get_tree().get_nodes_in_group("mike_boost_pads")[0] as Area2D
	mike.global_position = pad.global_position + Vector2(0.0, -20.0)
	mike.velocity = Vector2.ZERO
	await get_tree().physics_frame
	await get_tree().physics_frame
	assert(mike.velocity.y < -400.0 or mike.global_position.y < pad.global_position.y - 24.0)
	game.queue_free()
	await get_tree().process_frame
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false
