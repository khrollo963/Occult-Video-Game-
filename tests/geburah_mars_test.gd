extends Node

const MikeScene: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")
const StageScript: Script = preload("res://scenes/levels/Michael/mike_stages.gd")


func test_geburah_is_a_mars_war_road_with_eternal_justice_and_swords() -> void:
	var course: Dictionary = StageScript.course_for(7)
	assert(float(course.width) >= 3600.0)
	assert(float(course.height) >= 1000.0)
	assert(course.ladders.size() >= 5)
	assert(course.boost_pads.size() >= 2)
	assert(course.collectibles.size() == 3)
	assert(course.enemies.size() >= 8)
	assert(course.platforms.size() >= 20)
	assert(course.has("moving_platforms"))
	var ids: Array[int] = []
	var has_enemy_sword := false
	for entry: Variant in course.collectibles:
		var spec: Dictionary = entry
		ids.append(int(spec.get("id", -1)))
		if str(spec.get("source", "")) == "enemy":
			has_enemy_sword = true
	ids.sort()
	assert(ids == [18, 19, 20])
	assert(has_enemy_sword)
	var first_enemy_x := 9999.0
	for enemy_spec: Variant in course.enemies:
		first_enemy_x = minf(first_enemy_x, (enemy_spec as Dictionary).at.x)
	assert(first_enemy_x >= 1100.0)
	_assert_platforms_are_spaced(course.platforms)
	for block_position: Vector2 in course.mystery_blocks:
		var nearest_platform_y: float = 9999.0
		for platform: Rect2 in course.platforms:
			if block_position.x >= platform.position.x - 24.0 and block_position.x <= platform.end.x + 24.0 and platform.position.y > block_position.y:
				nearest_platform_y = minf(nearest_platform_y, platform.position.y)
		assert(nearest_platform_y - (block_position.y + 24.0) >= 100.0)
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 7
	game_manager.mike_advance_level = true
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().physics_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	assert(mike.eternal_justice)
	assert(mike.justice_mode)
	assert(mike.current_mode_name() == "Eternal Justice")
	assert(mike.current_mode_display() == "ETERNAL JUSTICE")
	assert(mike.anim.sprite_frames == mike.justice_frames)
	mike.handle_invincibility(12.0)
	assert(mike.justice_mode)
	assert(mike.eternal_justice)
	assert(mike.global_position.y >= 900.0)
	assert(get_tree().get_nodes_in_group("mike_ladders").size() >= 5)
	assert(get_tree().get_nodes_in_group("mike_boost_pads").size() >= 2)
	assert(get_tree().get_nodes_in_group("mike_hidden_doors").size() == 1)
	var camera: Camera2D = mike.get_node("Camera2D")
	assert(camera.limit_right >= 3600)
	assert(camera.limit_bottom >= 1000)
	var dropper: Node = null
	for enemy: Node in get_tree().get_nodes_in_group("mike_enemies"):
		if enemy.has_meta("drops_collectible"):
			dropper = enemy
			break
	assert(dropper != null)
	assert(int(dropper.get_meta("drops_collectible")) == 20)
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


func test_geburah_eternal_justice_returns_after_anointed_mode() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 7
	game_manager.mike_advance_level = true
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	assert(mike.eternal_justice)
	mike.activate_anointed_mode()
	assert(mike.star_power)
	assert(mike.current_mode_name() == "Anointed Mode")
	mike.handle_invincibility(11.0)
	assert(not mike.star_power)
	assert(mike.justice_mode)
	assert(mike.eternal_justice)
	assert(mike.current_mode_display() == "ETERNAL JUSTICE")
	game.queue_free()
	await get_tree().process_frame
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false


func _assert_platforms_are_spaced(platforms: Array) -> void:
	for left_index: int in range(platforms.size()):
		var left: Rect2 = platforms[left_index]
		assert(left.size.x >= 115.0)
		for right_index: int in range(left_index + 1, platforms.size()):
			var right: Rect2 = platforms[right_index]
			assert(not left.intersects(right))
			var x_overlap: float = minf(left.end.x, right.end.x) - maxf(left.position.x, right.position.x)
			if x_overlap > 8.0:
				assert(absf(left.position.y - right.position.y) >= 70.0)
			var y_overlap: float = minf(left.end.y, right.end.y) - maxf(left.position.y, right.position.y)
			if y_overlap > 4.0 and x_overlap <= 0.0:
				var x_gap: float = maxf(left.position.x, right.position.x) - minf(left.end.x, right.end.x)
				assert(x_gap >= 48.0)
