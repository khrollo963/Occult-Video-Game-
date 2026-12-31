extends Node

const GABE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")
const DEMON_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/demon.tscn")
const SCORPION_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/scorpion.tscn")
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_projectile.tscn")
const POWERUP_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_powerup.tscn")
const SCORPION_PROJECTILE: PackedScene = preload("res://scenes/levels/Gabriel/scorpion_projectile.tscn")


func test_apple_pickup_resolves_on_player_impact() -> void:
	var game: Node = GABE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: CharacterBody2D = game.get_node("Gabe") as CharacterBody2D
	var apple: Area2D = load("res://scenes/levels/Gabriel/apple.tscn").instantiate() as Area2D
	game.add_child(apple)
	apple.global_position = gabe.global_position
	var score_before: int = gabe.score
	await get_tree().process_frame
	assert(gabe.score == score_before + 10)
	game.queue_free()
	await get_tree().process_frame


func test_apple_swept_contact_collects_across_player_hitbox_at_multiple_heights() -> void:
	var game: Node = GABE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: CharacterBody2D = game.get_node("Gabe") as CharacterBody2D
	for height_offset: float in [-20.0, -5.0, 20.0]:
		var apple: Area2D = load("res://scenes/levels/Gabriel/apple.tscn").instantiate() as Area2D
		game.add_child(apple)
		apple.global_position = gabe.global_position + Vector2(45.0, 10.0 + height_offset)
		apple.speed = 260.0
		var score_before: int = gabe.score
		apple._process(0.2)
		assert(gabe.score == score_before + gabe._scaled_points(apple.point_value))
		assert(apple._resolved)
	var moving_gabe_apple: Area2D = load("res://scenes/levels/Gabriel/apple.tscn").instantiate() as Area2D
	game.add_child(moving_gabe_apple)
	moving_gabe_apple.position = gabe.position + Vector2(-45.0, 10.0)
	moving_gabe_apple.speed = 0.0
	var moving_score_before: int = gabe.score
	gabe.global_position += Vector2(-50.0, 0.0)
	moving_gabe_apple._process(0.01)
	assert(gabe.score == moving_score_before + gabe._scaled_points(moving_gabe_apple.point_value))
	game.queue_free()
	await get_tree().process_frame


func test_attract_powerup_uses_asset_drops_from_demon_and_attracts_apples_for_five_seconds() -> void:
	var game: Node = GABE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	game.attract_drop_chance = 1.0
	var demon: Area2D = DEMON_SCENE.instantiate() as Area2D
	game.add_child(demon)
	await get_tree().process_frame
	demon.die()
	await get_tree().process_frame
	var pickups: Array[Node] = get_tree().get_nodes_in_group("gabe_powerups")
	var attract_pickup: Area2D = null
	for pickup: Node in pickups:
		if pickup.get("powerup_type") == "attract":
			attract_pickup = pickup as Area2D
	assert(attract_pickup != null)
	attract_pickup._on_body_entered(game.get_node("Gabe"))
	var gabe: Node = game.get_node("Gabe")
	assert(is_equal_approx(gabe.attract_remaining, 5.0))
	var apple: Area2D = load("res://scenes/levels/Gabriel/apple.tscn").instantiate() as Area2D
	game.add_child(apple)
	apple.position = Vector2(700.0, 430.0)
	await get_tree().process_frame
	var start_x: float = apple.global_position.x
	apple._process(0.2)
	assert(apple.global_position.x < start_x)
	assert(apple.global_position.distance_to(gabe.global_position) < start_x - gabe.global_position.x)
	game._update_powerups(5.0)
	assert(is_equal_approx(gabe.attract_remaining, 0.0))
	assert(is_equal_approx(game.attract_duration, 5.0))
	game.queue_free()
	await get_tree().process_frame


func test_clock_awards_300_and_slows_time_for_eight_seconds() -> void:
	var game: Node = GABE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: Node = game.get_node("Gabe")
	var initial_score: int = gabe.score
	game.activate_clock_powerup()
	assert(gabe.score == initial_score + gabe._scaled_points(300))
	assert(is_equal_approx(Engine.time_scale, game.time_slow_scale))
	assert(is_equal_approx(game.time_slow_remaining, 8.0))
	game._update_powerups(8.0)
	assert(is_equal_approx(Engine.time_scale, 1.0))
	Engine.time_scale = 1.0
	game.queue_free()
	await get_tree().process_frame


func test_demon_kill_can_spawn_clock_and_powerup_applies_on_pickup() -> void:
	var game: Node = GABE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	game.clock_drop_chance = 1.0
	var demon: Area2D = DEMON_SCENE.instantiate() as Area2D
	game.add_child(demon)
	await get_tree().process_frame
	demon.die()
	await get_tree().process_frame
	var clocks: Array[Node] = get_tree().get_nodes_in_group("gabe_powerups")
	assert(clocks.size() >= 1)
	var pickup: Area2D = clocks[0] as Area2D
	pickup._on_body_entered(game.get_node("Gabe"))
	assert((game.get_node("Gabe") as Node).score >= 300)
	assert(game.time_slow_remaining > 0.0)
	Engine.time_scale = 1.0
	game.queue_free()
	await get_tree().process_frame


func test_phoenix_invulnerability_homing_and_single_revive_persist_after_power_ends() -> void:
	var game: Node = GABE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: Node = game.get_node("Gabe")
	game.activate_phoenix_powerup()
	assert(is_equal_approx(game.phoenix_remaining, 8.0))
	assert(gabe.invincible)
	assert(gabe.phoenix_form)
	assert(game.phoenix_revive_available)
	var target: Area2D = SCORPION_SCENE.instantiate() as Area2D
	target.position = Vector2(300.0, 300.0)
	game.add_child(target)
	await get_tree().process_frame
	var projectile: Area2D = PROJECTILE_SCENE.instantiate() as Area2D
	projectile.position = Vector2(100.0, 100.0)
	projectile.homing = true
	game.add_child(projectile)
	await get_tree().process_frame
	var shot_sprite: AnimatedSprite2D = projectile.get_node_or_null("ShotSprite") as AnimatedSprite2D
	assert(shot_sprite != null)
	assert(shot_sprite.visible)
	assert(shot_sprite.sprite_frames.get_frame_count(&"fire") >= 4)
	assert(shot_sprite.sprite_frames.get_frame_count(&"fly") >= 2)
	assert(projectile.get_node("Orb").visible == false)
	projectile._process(0.1)
	assert(projectile.position.y > 100.0)
	assert(projectile.position.x > 100.0)
	game.try_phoenix_revive()
	game._end_phoenix_power()
	assert(not gabe.invincible)
	assert(game.phoenix_revive_used)
	assert(not game.try_phoenix_revive())
	game.queue_free()
	await get_tree().process_frame


func test_scorpion_dies_after_five_projectile_hits_and_drops_fire() -> void:
	await get_tree().process_frame
	var game: Node = GABE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	game.phoenix_drop_chance = 1.0
	var scorpion: Area2D = SCORPION_SCENE.instantiate() as Area2D
	game.add_child(scorpion)
	await get_tree().process_frame
	assert(scorpion.health == 5)
	for hit_index: int in range(4):
		var projectile: Area2D = PROJECTILE_SCENE.instantiate() as Area2D
		game.add_child(projectile)
		projectile._hit_target(scorpion)
		assert(not scorpion.is_dead)
		assert(scorpion.health == 4 - hit_index)
	var final_projectile: Area2D = PROJECTILE_SCENE.instantiate() as Area2D
	game.add_child(final_projectile)
	final_projectile._hit_target(scorpion)
	assert(scorpion.is_dead)
	await get_tree().process_frame
	var pickups: Array[Node] = get_tree().get_nodes_in_group("gabe_powerups")
	assert(pickups.size() >= 1)
	assert((pickups[0] as Node).get("powerup_type") == "fire")
	game.queue_free()
	await get_tree().process_frame


func test_phoenix_is_invulnerable_then_revives_once_after_expiring() -> void:
	var game: Node = GABE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: Node = game.get_node("Gabe")
	game.activate_phoenix_powerup()
	assert(gabe.invincible)
	assert(gabe.phoenix_form)
	var health_before: int = gabe.health
	gabe.health = 1
	gabe.take_damage(1)
	gabe.take_damage(3)
	assert(gabe.health == 1)
	assert(not gabe.is_dead)
	assert(gabe.phoenix_form)
	assert(game.phoenix_revive_available)
	assert(not game.phoenix_revive_used)
	gabe.health = health_before
	game._end_phoenix_power()
	assert(not gabe.invincible)
	assert(game.phoenix_revive_available)
	gabe.health = 1
	gabe.is_flashing = false
	gabe.take_damage(1)
	assert(gabe.health == gabe.max_health)
	assert(not gabe.is_dead)
	assert(game.phoenix_revive_used)
	assert(not game.phoenix_revive_available)
	game._end_phoenix_power()
	gabe.is_flashing = false
	gabe.invincible = false
	gabe.phoenix_form = false
	gabe.health = 1
	gabe.take_damage(1)
	assert(gabe.is_dead)
	game.queue_free()
	await get_tree().process_frame
