extends Node

signal mastery_changed(game_id: String, progress: int, goal: int)
signal completion_changed(completion_percent: int)

const PROFILE_PATH: String = "user://game_profile.cfg"
const GAME_IDS: PackedStringArray = ["mike", "gabe", "yuri", "raph"]
const MASTERY_GOALS: Dictionary = {
	"mike": {"id": "mike_campaign", "label": "Reach Chapter 10", "target": 10},
	"gabe": {"id": "gabe_wave_9", "label": "Reach Wave 20", "target": 20},
	"yuri": {"id": "yuri_distance_1000", "label": "Run 1000m", "target": 1000},
	"raph": {"id": "raph_height_5000", "label": "Climb 5000m", "target": 5000},
}

@export var profile_path: String = PROFILE_PATH

var _progress: Dictionary = {}
var _completed: Dictionary = {}
var _sigils: int = 0
var _dirty: bool = false


func _ready() -> void:
	_load_profile()
	for game_id: String in GAME_IDS:
		_progress[game_id] = int(_progress.get(game_id, 0))
		_completed[game_id] = bool(_completed.get(game_id, false))
	if _dirty:
		_save_profile()


func configure_profile_path(path: String, reset: bool = false) -> void:
	profile_path = path
	_progress.clear()
	_completed.clear()
	_sigils = 0
	if not reset:
		_load_profile()


func record_result(game_id: String, score: int, metadata: Dictionary = {}) -> void:
	if not GAME_IDS.has(game_id):
		return
	var goal: Dictionary = MASTERY_GOALS[game_id]
	var old_progress: int = int(_progress.get(game_id, 0))
	var result_value: int = _result_progress(game_id, score, metadata)
	var progress: int = maxi(old_progress, result_value)
	var target: int = int(goal["target"])
	_progress[game_id] = mini(progress, target)
	if int(_progress[game_id]) != old_progress:
		_dirty = true
	if progress >= target and not bool(_completed.get(game_id, false)):
		_completed[game_id] = true
		_sigils += 1
		_dirty = true
		completion_changed.emit(get_completion_percent())
	mastery_changed.emit(game_id, int(_progress[game_id]), target)
	if is_inside_tree():
		_save_profile()


func _result_progress(game_id: String, score: int, metadata: Dictionary) -> int:
	match game_id:
		"mike":
			return int(metadata.get("level", 1 if score > 0 else 0))
		"gabe":
			return int(metadata.get("wave", 0))
		"yuri":
			return maxi(score, int(metadata.get("distance", 0)))
		"raph":
			return maxi(score, int(metadata.get("height", 0)))
	return 0


func get_progress(game_id: String) -> int:
	return int(_progress.get(game_id, 0))


func get_goal(game_id: String) -> Dictionary:
	return (MASTERY_GOALS.get(game_id, {}) as Dictionary).duplicate(true)


func is_completed(game_id: String) -> bool:
	return bool(_completed.get(game_id, false))


func get_completion_percent() -> int:
	var complete_count: int = 0
	for game_id: String in GAME_IDS:
		if bool(_completed.get(game_id, false)):
			complete_count += 1
	return roundi(float(complete_count * 100) / float(GAME_IDS.size()))


func get_sigils() -> int:
	return _sigils


func get_summary_lines() -> PackedStringArray:
	var lines: PackedStringArray = []
	for game_id: String in GAME_IDS:
		var goal: Dictionary = MASTERY_GOALS[game_id]
		var current: int = int(_progress.get(game_id, 0))
		lines.append("%s: %s %d/%d%s" % [game_id.capitalize(), str(goal["label"]), current, int(goal["target"]), "  COMPLETE" if is_completed(game_id) else ""])
	lines.append("Four Trials: %d%% complete   Sigils: %d" % [get_completion_percent(), _sigils])
	return lines


func _load_profile() -> void:
	_progress.clear()
	_completed.clear()
	var config: ConfigFile = ConfigFile.new()
	if config.load(profile_path) != OK:
		return
	_sigils = maxi(0, int(config.get_value("profile", "sigils", 0)))
	for game_id: String in GAME_IDS:
		_progress[game_id] = maxi(0, int(config.get_value("mastery", game_id, 0)))
		_completed[game_id] = bool(config.get_value("completion", game_id, false))


func _save_profile() -> void:
	var absolute_path: String = ProjectSettings.globalize_path(profile_path)
	var directory_error: Error = DirAccess.make_dir_recursive_absolute(absolute_path.get_base_dir())
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		push_warning("Unable to create profile directory: %s" % error_string(directory_error))
		return
	var config: ConfigFile = ConfigFile.new()
	config.set_value("profile", "sigils", _sigils)
	for game_id: String in GAME_IDS:
		config.set_value("mastery", game_id, int(_progress.get(game_id, 0)))
		config.set_value("completion", game_id, bool(_completed.get(game_id, false)))
	var error: Error = config.save(profile_path)
	if error != OK:
		push_warning("Unable to save game profile: %s" % error_string(error))
