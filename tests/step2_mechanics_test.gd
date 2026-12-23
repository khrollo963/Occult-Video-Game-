extends Node

const GabeScene: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")
const YuriScene: PackedScene = preload("res://scenes/levels/Uriel/yuri_game.tscn")
const RaphScene: PackedScene = preload("res://scenes/levels/Raphael/raph_game.tscn")
const RaphPlatformScene: PackedScene = preload("res://scenes/levels/Raphael/raph_platform.tscn")
const EnemyScene: PackedScene = preload("res://scenes/levels/Michael/enemy.tscn")
const MikeScene: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")
const MikeProjectileScene: PackedScene = preload("res://scenes/levels/Michael/mike_projectile.tscn")


func test_gabe_lunge_damages_only_while_active() -> void:
	var game: Node = GabeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: CharacterBody2D = game.get_node("Gabe")
	var enemy: Node = EnemyScene.instantiate()
	game.add_child(enemy)
	gabe.start_lunge()
	await get_tree().process_frame
	assert(gabe.attackbox.monitoring)
	assert(not gabe.attackbox_shape.disabled)
	gabe._on_attackbox_body_entered(enemy)
	assert(enemy.health == enemy.max_health - 1)
	await get_tree().physics_frame
	gabe.handle_lunge(gabe.lunge_duration + 0.01)
	assert(not gabe.is_lunging)
	await get_tree().process_frame
	assert(gabe.get_node("Attackbox/CollisionShape2D").disabled)
	game.queue_free()
	await get_tree().process_frame


func test_yuri_sprint_charge_and_duck_cancels_charge() -> void:
	var game: Node = YuriScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var yuri: CharacterBody2D = game.get_node("Yuri")
	yuri.update_sprint_charge(0.5, 1.0, false, true)
	assert(yuri.run_charge_time > 0.0)
	yuri.update_sprint_charge(0.5, 1.0, false, true)
	assert(yuri.sprint_boost_time > 0.0)
	yuri.run_charge_time = 0.4
	yuri.update_sprint_charge(0.1, 1.0, true, true)
	assert(yuri.run_charge_time == 0.0)
	game.queue_free()
	await get_tree().process_frame


func test_raph_score_tracks_peak_height_not_current_height() -> void:
	var game: Node = RaphScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: CharacterBody2D = game.get_node("Player")
	player.global_position.y = 420.0
	game._process(0.0)
	assert(game.peak_height == 200)
	assert(get_node("/root/GameManager").get_score() == 200)
	player.global_position.y = 700.0
	game._process(0.0)
	assert(get_node("/root/GameManager").get_score() == 200)
	game.queue_free()
	await get_tree().process_frame


func test_raph_generated_platform_gaps_are_reduced() -> void:
	var game: Node = RaphScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(game.min_platform_gap == 42.0)
	assert(game.max_platform_gap == 66.0)
	assert(game.gap_multiplier <= 1.25)
	game.queue_free()
	await get_tree().process_frame


func test_raph_sprite_is_static_and_faces_movement_direction() -> void:
	var game: Node = RaphScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: CharacterBody2D = game.get_node("Player")
	player.update_animation()
	assert(not player.anim.flip_h)
	player.velocity.x = -100.0
	player.update_animation()
	assert(player.anim.flip_h)
	player.velocity.y = 300.0
	player.update_animation()
	assert(player.anim.flip_h)
	game.queue_free()
	await get_tree().process_frame


func test_raph_spring_platform_gives_higher_bounce() -> void:
	var game: Node = RaphScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: CharacterBody2D = game.get_node("Player")
	var platform: Node = RaphPlatformScene.instantiate()
	game.add_child(platform)
	platform.setup("spring")
	player.apply_landing_bounce(platform)
	assert(player.velocity.y == -670.0)
	game.queue_free()
	await get_tree().process_frame


func test_raph_golden_platform_gives_enhanced_bounce_and_bonus() -> void:
	var game: Node = RaphScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: CharacterBody2D = game.get_node("Player")
	var platform: Node = RaphPlatformScene.instantiate()
	game.add_child(platform)
	platform.setup("golden")
	var score_before: int = get_node("/root/GameManager").get_score()
	player.apply_landing_bounce(platform)
	assert(player.velocity.y == player.BOUNCE_FORCE)
	assert(get_node("/root/GameManager").get_score() == score_before + 250)
	player.apply_landing_bounce(platform)
	assert(get_node("/root/GameManager").get_score() == score_before + 500)
	player.apply_landing_bounce(null)
	assert(player.velocity.y == player.JUMP_FORCE)
	game.queue_free()
	await get_tree().process_frame


func test_mike_projectile_hits_enemy_and_awards_ranged_score() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var enemy: Node = EnemyScene.instantiate()
	game.add_child(enemy)
	var projectile: Area2D = MikeProjectileScene.instantiate()
	game.add_child(projectile)
	projectile._on_body_entered(enemy)
	assert(enemy.health == enemy.max_health - 1)
	assert(get_node("/root/GameManager").get_score() >= 10)
	game.queue_free()
	await get_tree().process_frame
