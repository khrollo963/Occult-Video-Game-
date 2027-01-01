extends Node

const CUTSCENE_SCENE: PackedScene = preload("res://scenes/levels/Michael/geburah_cutscene.tscn")
const MIKE_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")


func test_geburah_cutscene_uses_the_full_sentinel_arsenal() -> void:
	var cutscene: Node = CUTSCENE_SCENE.instantiate()
	cutscene.skip_scene_change = true
	add_child(cutscene)
	await get_tree().process_frame
	assert(ResourceLoader.exists("res://assets/platforms/mike_geburah..png"))
	assert(cutscene.used_frame_count() == 24)
	assert(cutscene.get_node("SentinelArsenal").get_child_count() == 24)
	var sentinel: AnimatedSprite2D = cutscene.get_node("GeburahSentinel") as AnimatedSprite2D
	assert(sentinel != null)
	assert(sentinel.sprite_frames.get_frame_count(&"cycle") == 24)
	assert(cutscene.is_exploring())
	cutscene.queue_free()
	await get_tree().process_frame


func test_geburah_dialogue_yes_and_of_course_both_shock_mike() -> void:
	for answer: String in ["Yes", "Of Course"]:
		var cutscene: Node = CUTSCENE_SCENE.instantiate()
		cutscene.skip_scene_change = true
		add_child(cutscene)
		await get_tree().process_frame
		cutscene.begin_sentinel_dialogue()
		assert(not cutscene.is_exploring())
		assert(cutscene.current_dialogue_text() == cutscene.DIALOGUE_LINES[0])
		var first_color: Color = cutscene.current_dialogue_color()
		cutscene.advance_dialogue()
		assert(cutscene.current_dialogue_text() == cutscene.DIALOGUE_LINES[1])
		assert(cutscene.current_dialogue_color() != first_color)
		for _line: int in range(cutscene.DIALOGUE_LINES.size() - 2):
			cutscene.advance_dialogue()
		assert(cutscene.is_waiting_for_choice())
		assert(cutscene.current_dialogue_text() == "Can you reconstruct the very order of the heavens?")
		cutscene.choose_answer(answer)
		assert(cutscene.current_dialogue_text() == cutscene.AMEN_LINE)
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


func test_tiphereth_next_level_opens_the_geburah_cutscene() -> void:
	var source: String = FileAccess.get_file_as_string("res://scenes/levels/Michael/mike_game.gd")
	assert(source.contains("geburah_cutscene.tscn"))
	assert(source.contains("mike_level == 6"))
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 6
	game_manager.mike_advance_level = true
	var game: Node = MIKE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(game._game_manager.mike_level == 6)
	game.queue_free()
	await get_tree().process_frame
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false
