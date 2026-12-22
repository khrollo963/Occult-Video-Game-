extends Node

signal history_updated(game_id: String, records: Array[Dictionary])

const HISTORY_PATH: String = "user://run_history.cfg"
const MAX_RECORDS_PER_GAME: int = 10
const GAME_IDS: PackedStringArray = ["mike", "gabe", "yuri", "raph"]

@export var history_path: String = HISTORY_PATH

var _records: Dictionary = {}


func _ready() -> void:
	_load_history()


func configure_history_path(path: String, reset: bool = false) -> void:
	history_path = path
	_records.clear()
	if not reset:
		_load_history()


func record_run(game_id: String, score: int, metadata: Dictionary = {}) -> void:
	if not GAME_IDS.has(game_id):
		push_warning("RunHistory ignored unknown game id: %s" % game_id)
		return
	if not _records.has(game_id):
		_records[game_id] = []
	var records: Array[Dictionary] = get_recent_runs(game_id)
	var record: Dictionary = {
		"game_id": game_id,
		"score": score,
		"timestamp": int(Time.get_unix_time_from_system()),
		"new_best": bool(metadata.get("new_best", false)),
		"duration_seconds": int(metadata.get("duration_seconds", 0)),
		"metadata": metadata.duplicate(true),
	}
	records.push_front(record)
	while records.size() > MAX_RECORDS_PER_GAME:
		records.pop_back()
	_records[game_id] = records
	_save_history()
	history_updated.emit(game_id, records.duplicate(true))


func get_recent_runs(game_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var stored: Variant = _records.get(game_id, [])
	if stored is Array:
		for item: Variant in stored:
			if item is Dictionary:
				result.append(item.duplicate(true))
	return result


func _load_history() -> void:
	var config: ConfigFile = ConfigFile.new()
	if config.load(history_path) != OK:
		return
	for game_id: String in GAME_IDS:
		var stored: Variant = config.get_value("history", game_id, [])
		if stored is Array:
			var records: Array[Dictionary] = []
			for item: Variant in stored:
				if item is Dictionary:
					records.append(item.duplicate(true))
					if records.size() >= MAX_RECORDS_PER_GAME:
						break
			_records[game_id] = records


func _save_history() -> void:
	var absolute_path: String = ProjectSettings.globalize_path(history_path)
	var directory_path: String = absolute_path.get_base_dir()
	var directory_error: Error = DirAccess.make_dir_recursive_absolute(directory_path)
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		push_warning("Unable to create run history directory: %s" % error_string(directory_error))
		return
	var config: ConfigFile = ConfigFile.new()
	for game_id: String in GAME_IDS:
		config.set_value("history", game_id, _records.get(game_id, []))
	var error: Error = config.save(history_path)
	if error != OK:
		push_warning("Unable to save run history: %s" % error_string(error))
