extends Node

signal health_changed(current: int, maximum: int)
signal score_changed(score: int)
signal stat_changed(label: String, value: int)

var _health_current := 0
var _health_maximum := 0
var _score := 0
var _stat_label := ""
var _stat_value := 0
var _has_health := false
var _has_score := false
var _has_stat := false
var mike_level := 1
var mike_advance_level := false
var mike_extra_lives := 0
var mike_paroketh_coins := 0
var mike_collected_swords: Array[int] = []
var mike_sword_buys := 0
var mike_life_buys := 0
var current_game_id := ""
var last_run_score := 0
var last_run_new_best := false
var last_run_metadata: Dictionary = {}
var _run_started_msec: int = 0
var _run_started_game_id: String = ""
@onready var _run_history: Node = get_node_or_null("/root/RunHistory")
@onready var _game_profile: Node = get_node_or_null("/root/GameProfile")
var run_history_service: Node = null
var game_profile_service: Node = null


func begin_run(game_id: String) -> void:
	current_game_id = game_id
	_run_started_game_id = game_id
	_run_started_msec = Time.get_ticks_msec()


func reset_mike_bonus_state() -> void:
	mike_extra_lives = 0
	mike_paroketh_coins = 0
	mike_collected_swords.clear()
	mike_sword_buys = 0
	mike_life_buys = 0


func mark_mike_sword(sword_id: int) -> void:
	if sword_id < 0 or mike_collected_swords.has(sword_id):
		return
	mike_collected_swords.append(sword_id)


func next_uncollected_mike_sword() -> int:
	for sword_id: int in range(30):
		if not mike_collected_swords.has(sword_id):
			return sword_id
	return -1


func consume_mike_extra_life() -> bool:
	if mike_extra_lives <= 0:
		return false
	mike_extra_lives -= 1
	return true


func set_health(current: int, maximum: int) -> void:
	_health_current = current
	_health_maximum = maximum
	_has_health = true
	health_changed.emit(current, maximum)


func set_score(score: int) -> void:
	_score = score
	_has_score = true
	score_changed.emit(score)


func get_score() -> int:
	return _score


func set_stat(label: String, value: int) -> void:
	_stat_label = label
	_stat_value = value
	_has_stat = true
	stat_changed.emit(label, value)


func apply_cached_hud(hud: CanvasLayer) -> void:
	if _has_health and hud.has_method("set_health"):
		hud.set_health(_health_current, _health_maximum)
	if _has_score and hud.has_method("set_score"):
		hud.set_score(_score)
	if _has_stat and hud.has_method("set_stat"):
		hud.set_stat(_stat_label, _stat_value)


func end_run(game_id: String, score: int) -> void:
	current_game_id = game_id
	if _run_started_game_id != game_id:
		begin_run(game_id)
	last_run_score = score
	var score_mgr: Node = get_node("/root/ScoreManager")
	last_run_new_best = score_mgr.record_run(game_id, score)
	var run_duration_seconds: int = maxi(0, int((Time.get_ticks_msec() - _run_started_msec) / 1000.0))
	var run_metadata: Dictionary = {"new_best": last_run_new_best, "duration_seconds": run_duration_seconds}
	if game_id == "gabe":
		run_metadata["wave"] = int(_stat_value)
	elif game_id == "mike":
		run_metadata["level"] = mike_level
	elif game_id == "raph":
		run_metadata["height"] = score
	elif game_id == "yuri":
		run_metadata["distance"] = score
	var active_scene: Node = get_tree().current_scene
	if is_instance_valid(active_scene) and active_scene.has_method("get_run_metadata"):
		var scene_metadata: Dictionary = active_scene.get_run_metadata()
		run_metadata.merge(scene_metadata, true)
	last_run_metadata = run_metadata.duplicate(true)
	var history_service: Node = run_history_service if run_history_service != null else _run_history
	var profile_service: Node = game_profile_service if game_profile_service != null else _game_profile
	if history_service != null:
		history_service.record_run(game_id, score, run_metadata)
	if profile_service != null:
		profile_service.record_result(game_id, score, run_metadata)
	get_node("/root/EventBus").run_ended.emit(game_id, score)
	if last_run_new_best:
		get_node("/root/AudioManager").play_sfx("new_high_score")


func show_game_over() -> void:
	get_tree().paused = true


func hide_game_over() -> void:
	get_tree().paused = false
