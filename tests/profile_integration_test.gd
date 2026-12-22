extends Node

const ScoreManagerScript = preload("res://scripts/score_manager.gd")
const RunHistoryScript = preload("res://scripts/run_history.gd")
const GameProfileScript = preload("res://scripts/game_profile.gd")
const GameManagerScript = preload("res://scripts/game_manager.gd")


func test_completed_run_is_saved_to_score_history_and_profile() -> void:
	var score_manager: Node = ScoreManagerScript.new()
	add_child(score_manager)
	score_manager.best_scores.clear()
	score_manager.configure_save_path("user://test_tmp/integration_score_%d.cfg" % get_instance_id())
	var history: Node = RunHistoryScript.new()
	add_child(history)
	history.configure_history_path("user://test_tmp/integration_history_%d.cfg" % get_instance_id(), true)
	var profile: Node = GameProfileScript.new()
	add_child(profile)
	profile.configure_profile_path("user://test_tmp/integration_profile_%d.cfg" % get_instance_id(), true)
	var manager: Node = GameManagerScript.new()
	add_child(manager)
	manager.run_history_service = history
	manager.game_profile_service = profile
	manager.end_run("yuri", 1250)
	var records: Array[Dictionary] = history.get_recent_runs("yuri")
	assert(records.size() == 1)
	assert(records[0]["score"] == 1250)
	assert(records[0].has("new_best"))
	assert(int(records[0]["metadata"]["distance"]) == 1250)
	assert(int(records[0]["metadata"]["duration_seconds"]) == 0)
	assert(profile.is_completed("yuri"))
	score_manager.queue_free()
	history.queue_free()
	profile.queue_free()
	manager.queue_free()
	await get_tree().process_frame
