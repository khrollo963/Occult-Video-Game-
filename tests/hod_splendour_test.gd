extends Node

const MikeScene: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")
const StageScript: Script = preload("res://scenes/levels/Michael/mike_stages.gd")


func test_hod_is_a_ladder_course_with_seal_split_and_swords() -> void:
	var course: Dictionary = StageScript.course_for(3)
	assert(float(course.width) >= 3200.0)
	assert(course.has("spawn"))
	assert(course.ladders.size() >= 7)
	assert(course.has("gate"))
	assert(course.has("switch_at"))
	assert(course.collectibles.size() == 3)
	assert(course.enemies.size() >= 6)
	assert(course.platforms.size() >= 16)
	var ids: Array[int] = []
	var has_enemy_sword := false
	for entry: Variant in course.collectibles:
		var spec: Dictionary = entry
		ids.append(int(spec.get("id", -1)))
		if str(spec.get("source", "")) == "enemy":
			has_enemy_sword = true
	ids.sort()
	assert(ids == [6, 7, 8])
	assert(has_enemy_sword)
	var first_enemy_x := 9999.0
	for enemy_spec: Variant in course.enemies:
		first_enemy_x = minf(first_enemy_x, (enemy_spec as Dictionary).at.x)
	assert(first_enemy_x >= 1100.0)
	_assert_platforms_are_spaced(course.platforms)
	_assert_ladders_do_not_pierce_platforms(course)
	for block_position: Vector2 in course.mystery_blocks:
		assert(block_position.y >= 120.0)
		var nearest_platform_y: float = 9999.0
		for platform: Rect2 in course.platforms:
			if block_position.x >= platform.position.x - 24.0 and block_position.x <= platform.end.x + 24.0 and platform.position.y > block_position.y:
				nearest_platform_y = minf(nearest_platform_y, platform.position.y)
		assert(nearest_platform_y - (block_position.y + 24.0) >= 100.0)
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 3
	game_manager.mike_advance_level = true
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().physics_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	assert(mike.global_position.x <= 240.0)
	assert(get_tree().get_nodes_in_group("mike_ladders").size() >= 7)
	assert(get_tree().get_nodes_in_group("mike_hidden_doors").size() == 1)
	assert(game.get_node_or_null("LabyrinthPlatforms/HodGate") != null)
	var camera: Camera2D = mike.get_node("Camera2D")
	assert(camera.limit_right >= 3200)
	var dropper: Node = null
	for enemy: Node in get_tree().get_nodes_in_group("mike_enemies"):
		if enemy.has_meta("drops_collectible"):
			dropper = enemy
			break
	assert(dropper != null)
	assert(int(dropper.get_meta("drops_collectible")) == 8)
	game.queue_free()
	await get_tree().process_frame
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false


func test_hod_scriptorium_ladder_lands_mike_on_the_hall() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 3
	game_manager.mike_advance_level = true
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().physics_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	var ladders: Array = get_tree().get_nodes_in_group("mike_ladders")
	var hall_ladder: Area2D = null
	for ladder_node: Node in ladders:
		var ladder: Area2D = ladder_node as Area2D
		if ladder != null and absf(ladder.global_position.x - 140.0) <= 4.0 and absf(ladder.global_position.y - 390.0) <= 4.0:
			hall_ladder = ladder
			break
	assert(hall_ladder != null)
	mike.global_position = Vector2(140.0, 560.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_press("move_up")
	for _frame: int in range(120):
		await get_tree().physics_frame
		if mike.global_position.y <= 375.0:
			break
	Input.action_release("move_up")
	for _settle: int in range(20):
		await get_tree().physics_frame
		if mike.is_on_floor() and mike.global_position.y < 380.0:
			break
	assert(mike.is_on_floor())
	assert(mike.global_position.y <= 380.0)
	assert(mike.global_position.y >= 330.0)
	game.queue_free()
	await get_tree().process_frame
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false


func test_hod_seal_ladder_and_gate_are_reachable() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 3
	game_manager.mike_advance_level = true
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().physics_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	var seal_ladder: Area2D = null
	for ladder_node: Node in get_tree().get_nodes_in_group("mike_ladders"):
		var ladder: Area2D = ladder_node as Area2D
		if ladder != null and absf(ladder.global_position.x - 1540.0) <= 4.0:
			seal_ladder = ladder
			break
	assert(seal_ladder != null)
	mike.global_position = Vector2(1540.0, 560.0)
	await get_tree().physics_frame
	var start_y: float = mike.global_position.y
	Input.action_press("move_up")
	for _frame: int in range(90):
		await get_tree().physics_frame
		if mike.global_position.y <= 365.0:
			break
	Input.action_release("move_up")
	for _settle: int in range(16):
		await get_tree().physics_frame
		if mike.is_on_floor() and mike.global_position.y < 370.0:
			break
	assert(mike.global_position.y < start_y - 80.0)
	assert(mike.is_on_floor())
	assert(mike.global_position.y <= 370.0)
	var gate: Node = game.get_node_or_null("LabyrinthPlatforms/HodGate")
	assert(gate != null)
	mike.global_position = Vector2(1600.0, 348.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().process_frame
	assert(game.get_node_or_null("LabyrinthPlatforms/HodGate") == null)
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


func _assert_ladders_do_not_pierce_platforms(course: Dictionary) -> void:
	for entry: Variant in course.ladders:
		var spec: Dictionary = entry
		var ladder_at: Vector2 = spec.at as Vector2
		var bottom: float = ladder_at.y + float(spec.get("height", 0.0))
		for platform: Rect2 in course.platforms:
			if ladder_at.x >= platform.position.x - 4.0 and ladder_at.x <= platform.end.x + 4.0:
				if platform.position.y > ladder_at.y + 8.0 and platform.position.y < bottom - 8.0:
					assert(false)
