extends Node

const CODEX_SCENE: PackedScene = preload("res://scenes/UI/codex.tscn")


func test_codex_scene_displays_profile_and_run_history_sections() -> void:
	var codex: Node = CODEX_SCENE.instantiate()
	add_child(codex)
	await get_tree().process_frame
	assert(codex.find_child("ProfileSummary", true, false) != null)
	assert(codex.find_child("RunHistory", true, false) != null)
	assert(codex.find_child("ProfileSummary", true, false).text.contains("Four Trials"))
	codex.queue_free()
	await get_tree().process_frame
