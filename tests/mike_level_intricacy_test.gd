extends Node

const MIKE_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")


func test_first_three_mike_courses_have_routes_puzzles_and_encounters() -> void:
	var game: Node = MIKE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	for level: int in range(1, 4):
		var course: Dictionary = game.course_for_level(level)
		var layout: Array[Rect2] = game._labyrinth_layout_for_level(level)
		assert(course.width >= 2400.0)
		assert(course.floors.size() >= 3)
		assert(layout.size() >= 12)
		assert(course.marks.size() >= 5)
		assert(course.mystery_blocks.size() >= 4)
		assert(course.enemies.size() >= 3)
		assert(course.has("beacons"))
	assert(game.course_for_level(1).goal.x > 2000.0)
	assert(game.course_for_level(2).walls.size() == 1)
	assert(game.course_for_level(3).has("gate"))
	assert(game.course_for_level(3).has("switch_at"))
	assert(game.get_node("LabyrinthPlatforms/RouteBeacons").get_child_count() == 2)
	game.queue_free()
	await get_tree().process_frame


func test_stage_platforms_and_mystery_blocks_are_inside_course_bounds() -> void:
	var stage_script: Script = preload("res://scenes/levels/Michael/mike_stages.gd")
	var height_script: Script = preload("res://scenes/levels/Michael/mike_game.gd")
	var height_probe: Node = height_script.new()
	for level: int in range(1, 4):
		var course: Dictionary = stage_script.course_for(level)
		var width: float = float(course.width)
		for platform: Rect2 in course.platforms:
			assert(platform.position.x >= 0.0)
			assert(platform.end.x <= width)
			assert(platform.size.x >= 115.0)
		for block_index: int in range(course.mystery_blocks.size()):
			var block_position: Vector2 = course.mystery_blocks[block_index]
			assert(block_position.x >= 0.0 and block_position.x <= width)
			assert(float(height_probe._mystery_block_height(level, block_index)) == block_position.y)
			assert(block_position.y >= 60.0 and block_position.y <= 230.0)
	height_probe.free()
