extends Node

const MIKE_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")


func test_first_three_mike_courses_have_routes_puzzles_and_encounters() -> void:
	var game: Node = MIKE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	for level: int in range(1, 5):
		var course: Dictionary = game.course_for_level(level)
		var layout: Array[Rect2] = game._labyrinth_layout_for_level(level)
		assert(course.width >= 2400.0)
		assert(course.floors.size() >= 3)
		assert(layout.size() >= 12)
		assert(course.marks.size() >= 5)
		assert(course.mystery_blocks.size() >= 4)
		assert(course.enemies.size() >= 4)
		assert(course.has("beacons"))
	var malkuth_xs: Array[float] = []
	for enemy_spec: Variant in game.course_for_level(1).enemies:
		malkuth_xs.append((enemy_spec as Dictionary).at.x)
	malkuth_xs.sort()
	assert(malkuth_xs[malkuth_xs.size() - 1] - malkuth_xs[0] >= 1800.0)
	assert(game.course_for_level(1).goal.x > 3600.0)
	assert(game.course_for_level(1).width >= 3800.0)
	assert(game.course_for_level(1).hearts.size() >= 4)
	assert(game.course_for_level(1).platforms.size() >= 18)
	assert(game.course_for_level(1).collectibles.size() == 3)
	assert(game.course_for_level(1).hidden_doors.size() == 1)
	assert(game.course_for_level(1).ladders.size() >= 5)
	var saw_left_ridge: bool = false
	var saw_canopy_return: bool = false
	for platform: Rect2 in game.course_for_level(1).platforms:
		if platform.position.x <= 260.0 and platform.position.y <= 220.0:
			saw_left_ridge = true
		if platform.position.x >= 1500.0 and platform.position.y <= 220.0:
			saw_canopy_return = true
	assert(saw_left_ridge and saw_canopy_return)
	var dragon_pads: int = 0
	for platform: Rect2 in game.course_for_level(1).platforms:
		if platform.size.x >= 200.0 and (is_equal_approx(platform.position.y, 408.0) or is_equal_approx(platform.position.y, 200.0) or is_equal_approx(platform.position.y, 500.0)):
			dragon_pads += 1
	assert(dragon_pads >= 3)
	for block_position: Vector2 in game.course_for_level(1).mystery_blocks:
		assert(block_position.y <= 90.0)
		assert(block_position.y >= 72.0)
		var nearest_platform_y: float = 999.0
		for platform: Rect2 in game.course_for_level(1).platforms:
			if block_position.x >= platform.position.x - 24.0 and block_position.x <= platform.end.x + 24.0 and platform.position.y > block_position.y:
				nearest_platform_y = minf(nearest_platform_y, platform.position.y)
		assert(nearest_platform_y - (block_position.y + 24.0) >= 100.0)
	assert(game.get_tree().get_nodes_in_group("mike_hearts").size() >= 4)
	assert(game.course_for_level(2).walls.size() == 1)
	assert(game.course_for_level(2).platforms.size() >= 16)
	assert(game.course_for_level(2).enemies.size() >= 6)
	assert(game.course_for_level(2).goal.x > 2500.0)
	assert(game.course_for_level(2).platforms.size() >= 18)
	assert(game.course_for_level(2).marks.size() >= 6)
	assert(game.course_for_level(2).collectibles.size() == 3)
	assert(game.course_for_level(2).hidden_doors.size() == 1)
	assert(game.course_for_level(2).ladders.size() >= 8)
	assert(game.course_for_level(2).has("collectible_switch_at"))
	assert(game.course_for_level(2).floors[0].size.x >= 860.0)
	var first_yesod_enemy_x := 9999.0
	for enemy_spec: Variant in game.course_for_level(2).enemies:
		first_yesod_enemy_x = minf(first_yesod_enemy_x, (enemy_spec as Dictionary).at.x)
	assert(first_yesod_enemy_x >= 900.0)
	assert(bool(game.course_for_level(2).hidden_doors[0].get("locked", false)))
	var yesod_collectibles: Array = game.course_for_level(2).collectibles
	var start_block_holds_sword := false
	var seal_sword := false
	for entry: Variant in yesod_collectibles:
		var spec: Dictionary = entry
		if str(spec.get("source", "")) == "mystery" and int(spec.get("block_index", -1)) == 0:
			start_block_holds_sword = true
		if str(spec.get("source", "")) == "world" and (spec.at as Vector2).x >= 1700.0:
			seal_sword = true
	assert(not start_block_holds_sword)
	assert(seal_sword)
	assert(game.course_for_level(2).hearts.size() >= 4)
	for platform: Rect2 in game.course_for_level(2).platforms:
		assert(platform.position.y >= 160.0)
	for block_position: Vector2 in game.course_for_level(2).mystery_blocks:
		assert(block_position.y >= 120.0)
		var nearest_platform_y: float = 999.0
		for platform: Rect2 in game.course_for_level(2).platforms:
			if block_position.x >= platform.position.x - 24.0 and block_position.x <= platform.end.x + 24.0 and platform.position.y > block_position.y:
				nearest_platform_y = minf(nearest_platform_y, platform.position.y)
		assert(nearest_platform_y - (block_position.y + 24.0) >= 100.0)
	assert(game.course_for_level(3).has("gate"))
	assert(game.course_for_level(3).has("switch_at"))
	assert(game.course_for_level(3).collectibles.size() == 3)
	assert(game.course_for_level(3).hidden_doors.size() == 1)
	assert(game.course_for_level(3).hearts.size() >= 4)
	for block_position: Vector2 in game.course_for_level(3).mystery_blocks:
		assert(block_position.y >= 120.0)
	assert(game.course_for_level(4).goal.x > 2400.0)
	assert(game.course_for_level(4).enemies.size() >= 4)
	assert(game.course_for_level(4).collectibles.size() == 3)
	assert(game.course_for_level(4).hidden_doors.size() == 1)
	assert(game.course_for_level(4).hearts.size() >= 4)
	assert(game.course_for_level(4).moving_platforms.size() >= 4)
	var netzach_ids: Array[int] = []
	var netzach_has_world := false
	var netzach_start_holds_sword := false
	for entry: Variant in game.course_for_level(4).collectibles:
		var spec: Dictionary = entry
		netzach_ids.append(int(spec.get("id", -1)))
		if str(spec.get("source", "")) == "world":
			netzach_has_world = true
			assert((spec.at as Vector2).y >= 46.0)
		if str(spec.get("source", "")) == "mystery" and int(spec.get("block_index", -1)) == 0:
			netzach_start_holds_sword = true
	netzach_ids.sort()
	assert(netzach_ids == [9, 10, 11])
	assert(netzach_has_world)
	assert(not netzach_start_holds_sword)
	var saw_horizontal := false
	var saw_vertical := false
	for mover_entry: Variant in game.course_for_level(4).moving_platforms:
		var mover: Dictionary = mover_entry
		var mover_at: Vector2 = mover.at as Vector2
		var mover_size: Vector2 = mover.size as Vector2
		assert(mover_size.x >= 115.0)
		assert(mover_at.y >= 160.0)
		if str(mover.get("axis", "")) == "horizontal":
			saw_horizontal = true
		if str(mover.get("axis", "")) == "vertical":
			saw_vertical = true
	assert(saw_horizontal and saw_vertical)
	for platform: Rect2 in game.course_for_level(4).platforms:
		assert(platform.position.y >= 160.0)
	for block_position: Vector2 in game.course_for_level(4).mystery_blocks:
		assert(block_position.y >= 120.0)
	var seen_swords: Dictionary = {}
	for level: int in range(1, 6):
		var level_course: Dictionary = game.course_for_level(level)
		if not level_course.has("collectibles"):
			continue
		for entry: Variant in level_course.collectibles:
			var sword_id: int = int((entry as Dictionary).get("id", -1))
			assert(sword_id >= 0)
			assert(not seen_swords.has(sword_id))
			seen_swords[sword_id] = true
	assert(seen_swords.size() == 15)
	assert(game.get_node("LabyrinthPlatforms/RouteBeacons").get_child_count() == 2)
	game.queue_free()
	await get_tree().process_frame


func test_authored_floors_are_thick_enough_to_walk() -> void:
	var stage_script: Script = preload("res://scenes/levels/Michael/mike_stages.gd")
	for level: int in range(1, 5):
		var course: Dictionary = stage_script.course_for(level)
		assert(course.floors.size() >= 3)
		for floor_rect: Rect2 in course.floors:
			assert(floor_rect.size.x >= 240.0)
			assert(floor_rect.size.y >= 44.0)


func test_stage_platforms_and_mystery_blocks_are_inside_course_bounds() -> void:
	var stage_script: Script = preload("res://scenes/levels/Michael/mike_stages.gd")
	var height_script: Script = preload("res://scenes/levels/Michael/mike_game.gd")
	var height_probe: Node = height_script.new()
	for level: int in range(1, 5):
		var course: Dictionary = stage_script.course_for(level)
		var width: float = float(course.width)
		for platform: Rect2 in course.platforms:
			assert(platform.position.x >= 0.0)
			assert(platform.end.x <= width)
			assert(platform.size.x >= 115.0)
		for mover_entry: Variant in course.get("moving_platforms", []):
			var mover: Dictionary = mover_entry
			var mover_at: Vector2 = mover.at as Vector2
			var mover_size: Vector2 = mover.size as Vector2
			var travel: float = float(mover.get("distance", 0.0))
			var axis_name: String = str(mover.get("axis", "horizontal"))
			assert(mover_size.x >= 115.0)
			if axis_name == "vertical":
				assert(mover_at.x - mover_size.x * 0.5 >= 0.0)
				assert(mover_at.x + mover_size.x * 0.5 <= width)
				assert(mover_at.y - travel >= 160.0)
			else:
				assert(mover_at.x - mover_size.x * 0.5 - travel >= 0.0)
				assert(mover_at.x + mover_size.x * 0.5 + travel <= width)
				assert(mover_at.y >= 160.0)
		for block_index: int in range(course.mystery_blocks.size()):
			var block_position: Vector2 = course.mystery_blocks[block_index]
			assert(block_position.x >= 0.0 and block_position.x <= width)
			assert(float(height_probe._mystery_block_height(level, block_index)) == block_position.y)
			assert(block_position.y >= 60.0 and block_position.y <= 230.0)
		_assert_platforms_are_spaced(course.platforms)
	height_probe.free()


func _assert_platforms_are_spaced(platforms: Array) -> void:
	for left_index: int in range(platforms.size()):
		var left: Rect2 = platforms[left_index]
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
