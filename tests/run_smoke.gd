extends SceneTree

## Run in CI or locally: godot --headless --path . --script tests/run_smoke.gd

const SettingsManagerScript: Script = preload("res://scripts/settings_manager.gd")
const CORE_SCENES: PackedStringArray = [
	"res://scenes/UI/main_menu.tscn",
	"res://scenes/levels/Michael/mike_game.tscn",
	"res://scenes/levels/Michael/paroketh_cutscene.tscn",
	"res://scenes/levels/Michael/paroketh_room.tscn",
	"res://scenes/levels/Michael/geburah_cutscene.tscn",
	"res://scenes/levels/Gabriel/gabe_game.tscn",
	"res://scenes/levels/Uriel/yuri_game.tscn",
	"res://scenes/levels/Raphael/raph_game.tscn",
]


func _init() -> void:
	var failures: PackedStringArray = []
	_test_core_scenes(failures)
	_test_initials_validation(failures)
	_test_leaderboard_files(failures)
	_test_mike_campaign(failures)
	if failures.is_empty():
		print("SMOKE OK: all checks passed")
		quit()
		return
	for message in failures:
		push_error(message)
	quit(1)


func _test_core_scenes(failures: PackedStringArray) -> void:
	for scene_path in CORE_SCENES:
		if not ResourceLoader.exists(scene_path):
			failures.append("Core scene missing: %s" % scene_path)


func _test_initials_validation(failures: PackedStringArray) -> void:
	if not SettingsManagerScript.are_initials_valid("ABC"):
		failures.append("Valid initials ABC should pass")
	if SettingsManagerScript.are_initials_valid("AB"):
		failures.append("Two-character initials should fail")
	if SettingsManagerScript.are_initials_valid("AB!"):
		failures.append("Invalid-character initials should fail")


func _test_leaderboard_files(failures: PackedStringArray) -> void:
	if not FileAccess.file_exists("res://scripts/score_manager.gd"):
		failures.append("score_manager.gd missing")
	if not ResourceLoader.exists("res://scenes/UI/leaderboard.tscn"):
		failures.append("leaderboard.tscn missing")
	if not FileAccess.file_exists("res://config/leaderboard.cfg.example"):
		failures.append("leaderboard.cfg.example missing")
	if not FileAccess.file_exists("res://supabase/migrations/001_leaderboard_entries.sql"):
		failures.append("leaderboard migration missing")


func _test_mike_campaign(failures: PackedStringArray) -> void:
	var source: String = FileAccess.get_file_as_string("res://scenes/levels/Michael/mike_game.gd")
	if not source.contains("\"name\": \"Malkuth\""):
		failures.append("Mike campaign is missing Malkuth")
	if not source.contains("\"name\": \"Keter\""):
		failures.append("Mike campaign is missing Keter")
	if not source.contains("LEVELS.size()"):
		failures.append("Mike campaign level bounds are missing")
