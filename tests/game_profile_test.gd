extends Node

const GameProfileScript = preload("res://scripts/game_profile.gd")


func test_mastery_and_four_trial_completion_unlock_sigils_once() -> void:
	var profile: Node = GameProfileScript.new()
	add_child(profile)
	profile.configure_profile_path("user://test_tmp/profile_test_%d.cfg" % get_instance_id(), true)
	profile.record_result("yuri", 1000, {})
	assert(profile.get_progress("yuri") == 1000)
	assert(profile.is_completed("yuri"))
	assert(profile.get_sigils() == 1)
	assert(profile.get_completion_percent() == 25)
	profile.record_result("yuri", 1500, {})
	assert(profile.get_sigils() == 1)
	profile.record_result("gabe", 0, {"wave": 20})
	assert(profile.is_completed("gabe"))
	assert(profile.get_completion_percent() == 50)
	profile.queue_free()
	await get_tree().process_frame
