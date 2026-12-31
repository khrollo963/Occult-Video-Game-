extends CanvasLayer

const SceneNavigation := preload("res://scripts/scene_nav.gd")

@onready var score_banner: Label = $CenterContainer/VBoxContainer/ScoreBanner

var _paused_menu: bool = false


func set_paused_menu(paused: bool) -> void:
	_paused_menu = paused


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	var gm: Node = _game_manager()
	var heading: Label = $CenterContainer/VBoxContainer/Label
	var retry_button: Button = $CenterContainer/VBoxContainer/RetryButton
	if _paused_menu:
		heading.text = "PAUSED"
		score_banner.text = "Take a breather."
		retry_button.text = "Resume"
		$CenterContainer/VBoxContainer/MenuButton.text = "Main Menu"
	else:
		if gm.last_run_score > 0:
			var text: String = "Score: %d" % gm.last_run_score
			if gm.last_run_new_best:
				text += "\nNEW PERSONAL BEST!"
			score_banner.text = text
		else:
			score_banner.text = ""
		if gm.current_game_id == "gabe":
			var metadata: Dictionary = gm.last_run_metadata
			var collected: int = int(metadata.get("apples_collected", 0))
			var missed: int = int(metadata.get("apples_missed", 0))
			var fired: int = int(metadata.get("shots_fired", 0))
			var hit: int = int(metadata.get("shots_hit", 0))
			var kills: int = int(metadata.get("demons_defeated", 0))
			var bonus_per_kill: int = int(metadata.get("demon_kill_bonus", 100))
			var scorpions_killed: int = int(metadata.get("scorpions_killed", 0))
			var hearts_collected: int = int(metadata.get("hearts_collected", 0))
			var powerups_collected: int = int(metadata.get("powerups_collected", 0))
			_append_banner("DEMONS DEFEATED: %d  (+%d each)" % [kills, bonus_per_kill])
			_append_banner("SCORPIONS KILLED: %d" % scorpions_killed)
			_append_banner("HEARTS COLLECTED: %d" % hearts_collected)
			_append_banner("POWERUPS COLLECTED: %d" % powerups_collected)
			_append_banner("APPLES COLLECTED : MISSED   %d : %d" % [collected, missed])
			_append_banner("SHOTS FIRED : HIT   %d : %d" % [fired, hit])
		elif gm.current_game_id == "yuri":
			var metadata: Dictionary = gm.last_run_metadata
			_append_banner("SCORE: %d" % int(metadata.get("score", gm.last_run_score)))
			_append_banner("COINS COLLECTED: %d" % int(metadata.get("coins_collected", 0)))
	var bus: Node = get_node("/root/EventBus")
	var leaderboard: Node = get_node("/root/LeaderboardService")
	if not bus.score_submitted.is_connected(_on_score_submitted):
		bus.score_submitted.connect(_on_score_submitted)
	if not bus.leaderboard_ranked.is_connected(_on_leaderboard_ranked):
		bus.leaderboard_ranked.connect(_on_leaderboard_ranked)
	if not leaderboard.submit_failed.is_connected(_on_submit_failed):
		leaderboard.submit_failed.connect(_on_submit_failed)


func _append_banner(line: String) -> void:
	if score_banner.text.is_empty():
		score_banner.text = line
	else:
		score_banner.text += "\n" + line


func _on_score_submitted(game_id: String, _score: int, success: bool) -> void:
	if not success or game_id != _game_manager().current_game_id:
		return
	_append_banner("Submitted to leaderboard!")


func _on_submit_failed(game_id: String, _score: int, message: String) -> void:
	if game_id != _game_manager().current_game_id:
		return
	_append_banner("Leaderboard: %s" % message)


func _on_leaderboard_ranked(game_id: String, _score: int, rank: int) -> void:
	if game_id != _game_manager().current_game_id or rank <= 0 or rank > 10:
		return
	_append_banner("GLOBAL TOP 10 — #%d!" % rank)
	get_node("/root/AudioManager").play_sfx("new_high_score")


func _game_manager() -> Node:
	return get_node("/root/GameManager")


func _on_retry_pressed() -> void:
	get_node("/root/AudioManager").play_ui_click()
	_game_manager().hide_game_over()
	if _paused_menu:
		queue_free()
		return
	if _game_manager().current_game_id == "mike":
		_game_manager().mike_level = 1
		_game_manager().mike_advance_level = false
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	get_node("/root/AudioManager").play_ui_click()
	_game_manager().hide_game_over()
	SceneNavigation.go("res://scenes/UI/main_menu.tscn")
