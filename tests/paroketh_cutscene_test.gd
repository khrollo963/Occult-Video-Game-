extends Node

const CUTSCENE_SCENE: PackedScene = preload("res://scenes/levels/Michael/paroketh_cutscene.tscn")
const MIKE_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")


func test_paroketh_cutscene_plants_every_tree_and_marks_the_transition_tree() -> void:
	var cutscene: Node = CUTSCENE_SCENE.instantiate()
	cutscene.skip_scene_change = true
	add_child(cutscene)
	await get_tree().process_frame
	var used: Array = cutscene.used_tree_paths()
	assert(used.size() == 60)
	for path: String in cutscene.TREE_PATHS:
		assert(ResourceLoader.exists(path))
		assert(used.has(path))
	var transition: Sprite2D = cutscene.get_node("TreeField/TransitionTree") as Sprite2D
	assert(transition != null)
	assert(str(transition.get_meta("tree_path")) == cutscene.TRANSITION_TREE_PATH)
	assert(transition.scale.x >= 6.0)
	assert(cutscene.is_exploring())
	cutscene.queue_free()
	await get_tree().process_frame


func test_transition_tree_dialogue_yes_and_certainly_both_continue() -> void:
	for answer: String in ["Yes", "Certainly"]:
		var cutscene: Node = CUTSCENE_SCENE.instantiate()
		cutscene.skip_scene_change = true
		add_child(cutscene)
		await get_tree().process_frame
		cutscene.begin_tree_dialogue()
		assert(not cutscene.is_exploring())
		assert(cutscene.current_dialogue_text() == cutscene.DIALOGUE_LINES[0])
		for _line: int in range(cutscene.DIALOGUE_LINES.size() - 1):
			cutscene.advance_dialogue()
		assert(cutscene.is_waiting_for_choice())
		assert(cutscene.current_dialogue_text().begins_with("Are you ready to pass through the Veil of Paroketh?"))
		cutscene.choose_answer(answer)
		assert(cutscene.current_dialogue_text() == cutscene.GLORIA_LINE)
		cutscene.advance_dialogue()
		assert(cutscene.is_consumed())
		var mike: CharacterBody2D = cutscene.get_node("Mike") as CharacterBody2D
		var anim: AnimatedSprite2D = mike.get_node("AnimatedSprite2D") as AnimatedSprite2D
		assert(anim.sprite_frames == cutscene.CUTSCENE_FRAMES)
		assert(anim.animation == &"consumed")
		var portrait: AnimatedSprite2D = cutscene.get_node("ConsumedPortraitLayer/ConsumedMike") as AnimatedSprite2D
		assert(portrait != null)
		assert(portrait.visible)
		assert(portrait.animation == &"consumed")
		cutscene.queue_free()
		await get_tree().process_frame


func test_netzach_next_level_opens_the_paroketh_cutscene() -> void:
	var source: String = FileAccess.get_file_as_string("res://scenes/levels/Michael/mike_game.gd")
	assert(source.contains("paroketh_cutscene.tscn"))
	assert(source.contains("mike_level == 4"))
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 4
	game_manager.mike_advance_level = true
	var game: Node = MIKE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(game._game_manager.mike_level == 4)
	game.queue_free()
	await get_tree().process_frame
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false
