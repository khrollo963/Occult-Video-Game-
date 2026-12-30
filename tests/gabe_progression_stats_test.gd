extends Node

const GAME_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")
const HEART_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/heart_pickup.tscn")
const POWERUP_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_powerup.tscn")
const GAMEOVER_SCENE: PackedScene = preload("res://scenes/UI/gameover.tscn")


func test_heart_and_all_powerup_types_are_counted_in_run_metadata() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: Node = game.get_node("Gabe")
	var heart: Area2D = HEART_SCENE.instantiate() as Area2D
	game.add_child(heart)
	heart._on_body_entered(gabe)
	for type_name: String in ["clock", "attract", "fire"]:
		var pickup: Area2D = POWERUP_SCENE.instantiate() as Area2D
		pickup.powerup_type = type_name
		game.add_child(pickup)
		pickup._on_body_entered(gabe)
	assert(game.hearts_collected == 1)
	assert(game.powerups_collected == 3)
	var metadata: Dictionary = game.get_run_metadata()
	assert(int(metadata["hearts_collected"]) == 1)
	assert(int(metadata["powerups_collected"]) == 3)
	game.queue_free()
	await get_tree().process_frame


func test_phoenix_ignores_lethal_damage_and_revives_once_after_power_ends() -> void:
	var game: Node = GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: Node = game.get_node("Gabe")
	var phoenix: Area2D = POWERUP_SCENE.instantiate() as Area2D
	phoenix.powerup_type = "fire"
	game.add_child(phoenix)
	await get_tree().process_frame
	phoenix._on_body_entered(gabe)
	gabe.health = 1
	gabe.take_damage(1)
	assert(not gabe.is_dead)
	assert(gabe.health == 1)
	assert(gabe.invincible)
	assert(gabe.phoenix_form)
	assert(game.phoenix_revive_available)
	assert(not game.phoenix_revive_used)
	game._end_phoenix_power()
	assert(not gabe.invincible)
	assert(not gabe.phoenix_form)
	gabe.is_flashing = false
	gabe.take_damage(1)
	assert(not gabe.is_dead)
	assert(gabe.health == gabe.max_health)
	assert(game.phoenix_revive_used)
	assert(not game.phoenix_revive_available)
	game._end_phoenix_power()
	gabe.health = 1
	gabe.invincible = false
	gabe.phoenix_form = false
	gabe.is_flashing = false
	gabe.take_damage(1)
	assert(gabe.is_dead)
	game.queue_free()
	await get_tree().process_frame


func test_game_over_banner_contains_new_gabe_counters() -> void:
	var manager: Node = get_node("/root/GameManager")
	var old_game_id: String = manager.current_game_id
	manager.current_game_id = "gabe"
	manager.last_run_score = 100
	manager.last_run_new_best = false
	manager.last_run_metadata = {"scorpions_killed": 2, "hearts_collected": 3, "powerups_collected": 4}
	var gameover: Node = GAMEOVER_SCENE.instantiate()
	add_child(gameover)
	await get_tree().process_frame
	var banner: Label = gameover.get_node("CenterContainer/VBoxContainer/ScoreBanner") as Label
	assert(banner.text.contains("SCORPIONS KILLED: 2"))
	assert(banner.text.contains("HEARTS COLLECTED: 3"))
	assert(banner.text.contains("POWERUPS COLLECTED: 4"))
	gameover.queue_free()
	await get_tree().process_frame
	get_tree().paused = false
	manager.current_game_id = old_game_id
