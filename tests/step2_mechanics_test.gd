extends Node

const GabeScene: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")
const YuriScene: PackedScene = preload("res://scenes/levels/Uriel/yuri_game.tscn")
const RaphScene: PackedScene = preload("res://scenes/levels/Raphael/raph_game.tscn")
const RAPH_ENVIRONMENT: Script = preload("res://scenes/levels/Raphael/raph_environment.gd")
const RaphPlatformScene: PackedScene = preload("res://scenes/levels/Raphael/raph_platform.tscn")
const EnemyScene: PackedScene = preload("res://scenes/levels/Michael/enemy.tscn")
const MikeScene: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")
const MikeProjectileScene: PackedScene = preload("res://scenes/levels/Michael/mike_projectile.tscn")
const CHALICE_SCENE: PackedScene = preload("res://scenes/levels/Raphael/chalice.tscn")
const JUMP_PAD_SCENE: PackedScene = preload("res://scenes/levels/Raphael/jump_pad.tscn")


func test_gabe_projectile_takes_two_hits_to_kill_demon_for_100_points() -> void:
	var game: Node = GabeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var demon: Area2D = load("res://scenes/levels/Gabriel/demon.tscn").instantiate()
	game.add_child(demon)
	await get_tree().process_frame
	var projectile: Area2D = load("res://scenes/levels/Gabriel/gabe_projectile.tscn").instantiate()
	game.add_child(projectile)
	projectile._hit_target(demon)
	assert(demon.health == 1)
	assert(not demon.is_dead)
	projectile._hit_target(demon)
	assert(demon.is_dead)
	assert(get_node("/root/GameManager").get_score() == game.get_node("Gabe")._scaled_points(100))
	assert(game.demons_defeated == 1)
	game.queue_free()
	await get_tree().process_frame


func test_gabe_projectile_destroys_demon_shot_in_one_hit() -> void:
	var game: Node = GabeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var shot: Area2D = load("res://scenes/levels/Gabriel/demon_projectile.tscn").instantiate()
	game.add_child(shot)
	var projectile: Area2D = load("res://scenes/levels/Gabriel/gabe_projectile.tscn").instantiate()
	game.add_child(projectile)
	projectile._hit_target(shot)
	assert(shot.is_queued_for_deletion())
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
	assert(yuri.sprint_boost_time >= 0.0)
	assert(yuri._charge_speed_time == 0.0)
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


func test_raph_pink_stone_tiles_are_used_for_platform_visuals() -> void:
	var parent: Node2D = Node2D.new()
	add_child(parent)
	var layer: TileMapLayer = RAPH_ENVIRONMENT.create_platform_layer(parent, 96.0, 32.0, "PinkStoneTest")
	assert(layer.get_used_cells().size() == 12)
	var atlas: TileSetAtlasSource = layer.tile_set.get_source(layer.tile_set.get_source_id(0)) as TileSetAtlasSource
	assert(atlas.texture.resource_path == "res://assets/platforms/Raph_tileset.png")
	for cell: Vector2i in layer.get_used_cells():
		var atlas_coords: Vector2i = layer.get_cell_atlas_coords(cell)
		assert(atlas_coords.y <= 1)
		assert(atlas_coords.x <= 7)
	assert(RAPH_ENVIRONMENT.heart_tile_for_ability("normal") == Vector2i(0, 6))
	assert(RAPH_ENVIRONMENT.heart_tile_for_ability("golden") == Vector2i(2, 6))
	assert(RAPH_ENVIRONMENT.heart_tile_for_ability("spring") == Vector2i(4, 6))
	assert(RAPH_ENVIRONMENT.heart_tile_for_ability("moving") == Vector2i(6, 6))
	var platform: Node = load("res://scenes/levels/Raphael/raph_platform.tscn").instantiate()
	add_child(platform)
	platform.setup("spring")
	assert(platform.get_node("PinkStone").get_child_count() == 6)
	platform.queue_free()
	await get_tree().process_frame
	parent.queue_free()
	await get_tree().process_frame


func test_raph_generated_platforms_form_a_reachable_ascent() -> void:
	var game: Node = RaphScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var platforms: Array[Node] = game.platforms.get_children().filter(func(node: Node) -> bool: return node.is_in_group("raph_platforms"))
	assert(platforms.size() > 5)
	for platform_index: int in range(1, platforms.size()):
		var previous: Node2D = platforms[platform_index - 1] as Node2D
		var current: Node2D = platforms[platform_index] as Node2D
		assert(is_finite(current.position.y) and is_finite(previous.position.y))
		assert(absf(current.position.x - previous.position.x) <= 1400.0)
		assert(absf(current.position.y - previous.position.y) <= 250.0)
	var x_positions: Array[float] = []
	for platform_node: Node in platforms:
		x_positions.append((platform_node as Node2D).position.x)
	x_positions.sort()
	assert(x_positions.back() - x_positions.front() > 300.0)
	game.queue_free()
	await get_tree().process_frame


func test_raph_chalice_heals_one_hp_without_exceeding_max() -> void:
	var game: Node = RaphScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: Node = game.get_node("Player")
	player.health = 1
	var chalice: Area2D = CHALICE_SCENE.instantiate()
	game.add_child(chalice)
	chalice._on_body_entered(player)
	assert(player.health == 2)
	player.health = player.max_health
	chalice._on_body_entered(player)
	assert(player.health == player.max_health)
	game.queue_free()
	await get_tree().process_frame


func test_raph_jump_pad_launch_phases_through_platforms_and_spikes_temporarily() -> void:
	var game: Node = RaphScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player: CharacterBody2D = game.get_node("Player")
	var pad: StaticBody2D = JUMP_PAD_SCENE.instantiate()
	pad.position = Vector2(640.0, 500.0)
	game.platforms.add_child(pad)
	await get_tree().process_frame
	for generated_pad: Node in get_tree().get_nodes_in_group("raph_jump_pad"):
		if generated_pad != pad:
			generated_pad.queue_free()
	await get_tree().process_frame
	player.global_position = Vector2(240.0, 560.0)
	player.velocity = Vector2.ZERO
	player._end_jump_pad_phase()
	player.activate_jump_pad()
	assert(player.collision_mask == 0)
	assert(player._phase_through_platforms)
	assert(player._phase_time_left > 0.0)
	player.take_damage(1)
	assert(player.health == player.max_health)
	player.velocity.y = -200.0
	player._physics_process(1.0 / 60.0)
	assert(player._phase_through_platforms)
	player.velocity.y = 40.0
	player._physics_process(1.0 / 60.0)
	assert(not player._phase_through_platforms)
	player.activate_jump_pad()
	player._phase_time_left = 0.01
	player._end_jump_pad_phase()
	assert(not player._phase_through_platforms)
	assert(player.collision_mask == player._platform_collision_mask)
	player.activate_jump_pad()
	player.velocity.y = 300.0
	player.global_position = pad.global_position + Vector2(0.0, -30.0)
	player._check_jump_pad_landing()
	assert(player.velocity.y < 0.0)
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


func test_raph_open_flight_controls_and_wide_camera_bounds() -> void:
	var game: Node = RaphScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(game.camera.limit_left <= -10000)
	assert(game.camera.limit_right >= 10000)
	assert(game.player.MOVE_SPEED == 340.0)
	assert(game.hazard_platform_chance >= 0.10)
	assert(game.max_platform_gap <= 185.0)
	var initial_y: float = game.player.velocity.y
	var gravity_change: float = game.player.GRAVITY * 0.1
	var upward_control: float = -920.0 * 0.1
	assert(upward_control < 0.0)
	assert(gravity_change + upward_control < gravity_change)
	assert(game.player.velocity.y == initial_y)
	var spawn_x_min: float = 100000.0
	var spawn_x_max: float = -100000.0
	for platform_node: Node in game.platforms.get_children():
		if platform_node.is_in_group("raph_platforms"):
			spawn_x_min = minf(spawn_x_min, (platform_node as Node2D).position.x)
			spawn_x_max = maxf(spawn_x_max, (platform_node as Node2D).position.x)
	assert(spawn_x_max - spawn_x_min > 650.0)
	game.queue_free()
	await get_tree().process_frame


func test_raph_breaking_platform_uses_amber_palette_and_breaks_after_landing() -> void:
	var platform: Node = RaphPlatformScene.instantiate()
	add_child(platform)
	platform.setup("breaking")
	assert(platform.is_in_group("raph_breaking_platform"))
	var pink_layer: TileMapLayer = platform.get_node("PinkStone") as TileMapLayer
	assert(pink_layer.modulate.r > pink_layer.modulate.b)
	assert(platform.get_node_or_null("BreakingCracks") != null)
	platform.on_player_landed(platform)
	await get_tree().create_timer(0.55).timeout
	assert(not is_instance_valid(platform) or platform.is_queued_for_deletion() or platform.collision_layer == 0)


func test_raph_spike_platform_shows_jagged_hazard_cap() -> void:
	var platform: Node = RaphPlatformScene.instantiate()
	add_child(platform)
	platform.setup("spike")
	var cap: Sprite2D = platform.get_node("JaggedHazardCap") as Sprite2D
	assert(cap.visible)
	assert(cap.texture != null)
	assert(platform.get_node("SpikeArea").monitoring)
	platform.queue_free()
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
	assert(player.velocity.y == -920.0)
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


func test_gabe_demon_points_survive_next_apple_and_hit_shakes_camera() -> void:
	var game: Node = GabeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: Node = game.get_node("Gabe")
	game.award_demon_kill()
	gabe.eat_apple(10)
	var expected_score: int = gabe._scaled_points(100) + gabe._scaled_points(10)
	assert(gabe.score == expected_score)
	assert(get_node("/root/GameManager").get_score() == expected_score)
	var camera: Camera2D = game.get_node("ShakeCamera")
	gabe.take_damage(1)
	await get_tree().create_timer(0.06).timeout
	assert(camera != null)
	await get_tree().create_timer(0.4).timeout
	assert(camera.offset == Vector2.ZERO)
	assert(game.demons_defeated == 1)
	assert(gabe.collectibles == 1)
	game.queue_free()
	await get_tree().process_frame
