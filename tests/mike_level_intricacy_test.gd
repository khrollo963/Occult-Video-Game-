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
	game.queue_free()
	await get_tree().process_frame
