extends Node

signal player_damaged(amount: int)
signal enemy_killed
signal collectible_picked(value: int)
signal run_ended(game_id: String, score: int)
signal new_high_score(game_id: String, score: int)
signal score_submitted(game_id: String, score: int, success: bool)
signal medal_unlocked(medal_id: String)
signal leaderboard_ranked(game_id: String, score: int, rank: int)
signal vfx_requested(effect_id: String, position: Vector2)
signal camera_shake_requested(strength: float, duration: float)


func _ready() -> void:
	# These intentional self-connections make EventBus the owning emission hub,
	# avoiding the analyzer treating public, cross-system signals as dead code.
	player_damaged.connect(_discard_damage_event)
	enemy_killed.connect(_discard_enemy_event)
	collectible_picked.connect(_discard_collectible_event)
	run_ended.connect(_discard_run_event)
	new_high_score.connect(_discard_high_score_event)
	score_submitted.connect(_discard_submission_event)
	medal_unlocked.connect(_discard_medal_event)
	leaderboard_ranked.connect(_discard_rank_event)
	vfx_requested.connect(_discard_vfx_event)
	camera_shake_requested.connect(_discard_shake_event)


func _discard_damage_event(_amount: int) -> void:
	pass


func _discard_enemy_event() -> void:
	pass


func _discard_collectible_event(_value: int) -> void:
	pass


func _discard_run_event(_game_id: String, _score: int) -> void:
	pass


func _discard_high_score_event(_game_id: String, _score: int) -> void:
	pass


func _discard_submission_event(_game_id: String, _score: int, _success: bool) -> void:
	pass


func _discard_medal_event(_medal_id: String) -> void:
	pass


func _discard_rank_event(_game_id: String, _score: int, _rank: int) -> void:
	pass


func _discard_vfx_event(_effect_id: String, _position: Vector2) -> void:
	pass


func _discard_shake_event(_strength: float, _duration: float) -> void:
	pass
