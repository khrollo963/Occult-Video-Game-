extends Node

const RunHistoryScript = preload("res://scripts/run_history.gd")


func test_run_history_keeps_bounded_newest_records_per_game() -> void:
	var history: Node = RunHistoryScript.new()
	add_child(history)
	history.configure_history_path("user://test_tmp/run_history_test_%d.cfg" % get_instance_id(), true)
	for score: int in range(12):
		history.record_run("yuri", score, {"distance": score * 10})
	var records: Array[Dictionary] = history.get_recent_runs("yuri")
	assert(records.size() == 10)
	assert(records[0]["score"] == 11)
	assert(records[9]["score"] == 2)
	assert(records[0]["metadata"]["distance"] == 110)
	assert(history.get_recent_runs("mike").is_empty())
	history.queue_free()
	await get_tree().process_frame
