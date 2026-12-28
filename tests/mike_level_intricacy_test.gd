extends Node

const MIKE_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")


func test_early_labyrinth_has_multiple_routes_and_visual_platforms() -> void:
	var game: Node = MIKE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var layout: Array[Rect2] = game._labyrinth_layout_for_level(1)
	assert(layout.size() >= 7)
	assert(not is_equal_approx(layout[0].position.x, layout[4].position.x))
	assert(layout[4].size.x < layout[0].size.x)
	assert(layout[5].position.y < layout[1].position.y)
	var malkuth: Dictionary = game.course_for_level(1)
	var yesod: Dictionary = game.course_for_level(2)
	var hod: Dictionary = game.course_for_level(3)
	var malkuth_floor: Rect2 = malkuth.floors[0]
	var yesod_wall: Rect2 = yesod.walls[0]
	var hod_gate: Rect2 = hod.gate
	assert(malkuth_floor.size.x < 500.0)
	assert(malkuth.goal.x > 1800.0)
	assert(malkuth.enemies.size() == 1)
	assert(yesod.enemies.size() == 2)
	assert(yesod.goal.x > yesod_wall.position.x)
	assert(hod_gate.size.y > 300.0)
	assert(hod.enemies.size() == 3)
	var saw_goblin: bool = false
	for spec: Variant in hod.enemies:
		if str(spec.type) == "goblinsmasher":
			saw_goblin = true
	assert(saw_goblin)
	assert(game.get_node("LabyrinthPlatforms").get_node_or_null("MalkuthPlatform_4") != null)
	game.queue_free()
	await get_tree().process_frame
