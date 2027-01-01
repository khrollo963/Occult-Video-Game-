extends Node

const MikeScene: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")


func test_mike_jump_animation_uses_valid_full_frame() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	mike.velocity.y = -200.0
	mike.update_animation()
	assert(mike.anim.animation == &"jump")
	assert(mike.anim.sprite_frames.get_frame_texture(&"jump", 0) != null)
	var frame_texture: AtlasTexture = mike.anim.sprite_frames.get_frame_texture(&"jump", 0) as AtlasTexture
	assert(frame_texture.region == Rect2(0, 0, 50, 48))
	assert(mike.anim.material == null)
	game.queue_free()
	await get_tree().process_frame


func test_mike_star_powerup_awards_seven_hundred_points() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	var star_script: Script = preload("res://scenes/levels/Michael/star_powerup.gd")
	var star: Area2D = star_script.new() as Area2D
	game.add_child(star)
	star.global_position = mike.global_position
	var starting_score: int = get_node("/root/GameManager").get_score()
	star.collect(mike)
	assert(mike.star_power)
	assert(mike.anointed_mode)
	assert(mike.current_mode_name() == "Anointed Mode")
	assert(get_node("/root/GameManager").get_score() == starting_score + 700)
	star.collect(mike)
	assert(get_node("/root/GameManager").get_score() == starting_score + 700)
	game.queue_free()
	await get_tree().process_frame


func test_mike_star_power_attack_uses_same_attack_animation_and_keeps_powerup_form() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	mike.activate_star_power()
	assert(mike.star_power)
	assert(mike.anim.sprite_frames == mike.powerup_frames)
	mike.start_attack()
	assert(mike.anim.animation == &"attack")
	assert(mike.anim.sprite_frames.has_animation(&"attack"))
	assert(mike.anim.sprite_frames.get_frame_count(&"attack") == 5)
	assert(mike.base_frames.get_frame_count(&"attack") == 5)
	var white_attack_frame: AtlasTexture = mike.anim.sprite_frames.get_frame_texture(&"attack", 0) as AtlasTexture
	assert(white_attack_frame.region.position == Vector2(3, 441))
	assert(mike.anim.modulate == Color.WHITE)
	for frame_index: int in range(5):
		assert(mike.anim.sprite_frames.get_frame_texture(&"attack", frame_index) != null)
	mike.update_animation()
	assert(mike.anim.animation == &"attack")
	assert(mike.anim.sprite_frames.get_frame_count(&"attack") == 5)
	mike.end_attack()
	mike.update_animation()
	assert(mike.anim.sprite_frames == mike.powerup_frames)
	game.queue_free()
	await get_tree().process_frame


func test_mystery_block_bump_releases_star_once() -> void:
	var block_script: Script = preload("res://scenes/levels/Michael/mystery_block.gd")
	var block: StaticBody2D = block_script.new() as StaticBody2D
	block.forced_drop = "anointed"
	add_child(block)
	await get_tree().process_frame
	block.bump()
	await get_tree().process_frame
	assert(block.hit)
	var released: Array[Node] = get_tree().get_nodes_in_group("star_powerup")
	assert(released.size() == 1)
	var star_sprite: AnimatedSprite2D = released[0].get_node_or_null("StarSprite") as AnimatedSprite2D
	assert(star_sprite != null)
	assert(star_sprite.sprite_frames.get_frame_count(&"spin") == 13)
	var star_frame: AtlasTexture = star_sprite.sprite_frames.get_frame_texture(&"spin", 0) as AtlasTexture
	assert(star_frame != null)
	assert(star_frame.atlas.resource_path.ends_with("Star.png"))
	block.bump()
	assert(get_tree().get_nodes_in_group("star_powerup").size() == 1)
	block.queue_free()
	for star: Node in released:
		star.queue_free()
	await get_tree().process_frame


func test_mike_heart_restores_one_health() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	mike.health = 3
	mike.heal(1)
	assert(mike.health == 4)
	mike.heal(1)
	assert(mike.health == 5)
	mike.heal(1)
	assert(mike.health == 5)
	game.queue_free()
	await get_tree().process_frame


func test_mike_double_jump_and_projectile_spawn() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	mike.jumps_used = 0
	mike.velocity.y = 0.0
	Input.action_press("jump")
	mike._physics_process(1.0 / 60.0)
	Input.action_release("jump")
	assert(mike.jumps_used == 1)
	mike.velocity.y = 0.0
	mike.jumps_used = 1
	Input.action_press("jump")
	mike._physics_process(1.0 / 60.0)
	Input.action_release("jump")
	assert(mike.jumps_used == 2)
	mike.fire_projectile()
	assert(game.get_node_or_null("MikeProjectile") != null)
	game.queue_free()
	await get_tree().process_frame


func test_mike_enemy_knocked_off_stage_counts_as_kill_and_awards_points() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var enemies: Array[Node] = get_tree().get_nodes_in_group("mike_enemies")
	assert(enemies.size() >= 1)
	var enemy: CharacterBody2D = enemies[0] as CharacterBody2D
	var starting_score: int = get_node("/root/GameManager").get_score()
	enemy.global_position.y = 740.0
	enemy._physics_process(1.0 / 60.0)
	await get_tree().process_frame
	assert(not is_instance_valid(enemy) or enemy.health <= 0)
	assert(get_node("/root/GameManager").get_score() == starting_score + 200)
	game.queue_free()
	await get_tree().process_frame


func test_mystery_block_can_drop_justice_sword_without_bounce() -> void:
	var block_script: Script = preload("res://scenes/levels/Michael/mystery_block.gd")
	var block: StaticBody2D = block_script.new() as StaticBody2D
	block.forced_drop = "justice"
	block.global_position = Vector2(240, 180)
	add_child(block)
	await get_tree().process_frame
	block.bump()
	await get_tree().process_frame
	var released: Array[Node] = get_tree().get_nodes_in_group("justice_powerup")
	assert(released.size() == 1)
	assert(get_tree().get_nodes_in_group("star_powerup").is_empty())
	var sword: Node2D = released[0] as Node2D
	var sprite: Sprite2D = sword.get_node_or_null("JusticeSprite") as Sprite2D
	assert(sprite != null)
	assert(sprite.texture.resource_path.ends_with("Mike_powerup.png"))
	var spawn_y: float = sword.global_position.y
	assert(spawn_y < block.global_position.y)
	assert(spawn_y >= 46.0)
	for _step: int in range(24):
		await get_tree().physics_frame
		assert(sword.global_position.y >= 46.0)
	assert(is_instance_valid(sword))
	assert(sword.global_position.y < block.global_position.y)
	block.bump()
	assert(get_tree().get_nodes_in_group("justice_powerup").size() == 1)
	block.queue_free()
	sword.queue_free()
	await get_tree().process_frame


func test_mystery_blocks_split_anointed_and_justice_drops() -> void:
	var block_script: Script = preload("res://scenes/levels/Michael/mystery_block.gd")
	var saw_anointed := false
	var saw_justice := false
	for _index: int in range(40):
		var block: StaticBody2D = block_script.new() as StaticBody2D
		add_child(block)
		await get_tree().process_frame
		block.bump()
		await get_tree().process_frame
		if get_tree().get_nodes_in_group("star_powerup").size() > 0:
			saw_anointed = true
		if get_tree().get_nodes_in_group("justice_powerup").size() > 0:
			saw_justice = true
		for star: Node in get_tree().get_nodes_in_group("star_powerup"):
			star.queue_free()
		for sword: Node in get_tree().get_nodes_in_group("justice_powerup"):
			sword.queue_free()
		block.queue_free()
		await get_tree().process_frame
		if saw_anointed and saw_justice:
			break
	assert(saw_anointed)
	assert(saw_justice)


func test_mike_justice_powerup_enters_black_lion_justice_mode() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	var justice_script: Script = preload("res://scenes/levels/Michael/justice_powerup.gd")
	var sword: Area2D = justice_script.new() as Area2D
	game.add_child(sword)
	sword.global_position = mike.global_position
	var starting_score: int = get_node("/root/GameManager").get_score()
	sword.collect(mike)
	assert(mike.justice_mode)
	assert(mike.current_mode_name() == "Justice Mode")
	assert(mike.anim.sprite_frames == mike.justice_frames)
	var walk_frame: AtlasTexture = mike.anim.sprite_frames.get_frame_texture(&"walk", 0) as AtlasTexture
	assert(walk_frame != null)
	assert(walk_frame.region.position.y == 193.0)
	assert(walk_frame.region.size == Vector2(50, 48))
	assert(mike.anim.material == null)
	assert(mike.current_mode_display().begins_with("JUSTICE"))
	assert(mike.current_mode_time_left() > 9.0)
	assert(get_node("/root/GameManager").get_score() == starting_score + 700)
	game.queue_free()
	await get_tree().process_frame


func test_mike_justice_mode_rapid_fires_and_bursts_fire_aoe_on_attack() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	mike.activate_justice_mode()
	mike.fire_projectile()
	assert(is_equal_approx(mike.ranged_cooldown_left, mike.JUSTICE_RANGED_COOLDOWN))
	assert(mike.JUSTICE_RANGED_COOLDOWN < mike.RANGED_COOLDOWN)
	var enemies: Array[Node] = get_tree().get_nodes_in_group("mike_enemies")
	assert(enemies.size() >= 1)
	var enemy: CharacterBody2D = enemies[0] as CharacterBody2D
	enemy.global_position = mike.global_position + Vector2(-70.0, 0.0)
	var starting_health: int = enemy.health
	mike.last_facing = 1.0
	mike.start_attack()
	var bursts: Array[Node] = get_tree().get_nodes_in_group("justice_aoe")
	assert(bursts.size() == 1)
	var fire_core: Sprite2D = bursts[0].get_node_or_null("FireCore") as Sprite2D
	assert(fire_core != null)
	assert(fire_core.texture.resource_path.ends_with("fire.png"))
	await get_tree().process_frame
	await get_tree().process_frame
	assert(enemy.health < starting_health)
	game.queue_free()
	await get_tree().process_frame


func test_mike_hearts_are_visible_and_collectable() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var hearts: Array[Node] = get_tree().get_nodes_in_group("mike_hearts")
	assert(hearts.size() >= 4)
	var heart: Area2D = hearts[0] as Area2D
	var sprite: Sprite2D = heart.get_node_or_null("HeartSprite") as Sprite2D
	assert(sprite != null)
	assert(sprite.scale.x >= 0.4)
	assert(heart.collision_mask == 2)
	var mike: CharacterBody2D = game.get_node("Mike")
	mike.health = 3
	heart.global_position = mike.global_position
	heart.collect(mike)
	assert(mike.health == 4)
	game.queue_free()
	await get_tree().process_frame


func test_mike_hidden_collectible_awards_one_thousand_every_pickup() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	var collectible_script: Script = preload("res://scenes/levels/Michael/mike_collectible.gd")
	var starting_score: int = get_node("/root/GameManager").get_score()
	for _pickup_index: int in range(2):
		var pickup: Area2D = collectible_script.new() as Area2D
		pickup.setup(0)
		game.add_child(pickup)
		pickup.global_position = mike.global_position
		pickup.collect(mike)
		await get_tree().process_frame
	assert(get_node("/root/GameManager").get_score() == starting_score + 2000)
	game.queue_free()
	await get_tree().process_frame


func test_malkuth_has_climbable_ladders() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().physics_frame
	var course: Dictionary = game.course_for_level(1)
	assert(course.has("ladders"))
	assert(course.ladders.size() >= 3)
	var ladders: Array = get_tree().get_nodes_in_group("mike_ladders")
	assert(ladders.size() >= 3)
	var mike: CharacterBody2D = game.get_node("Mike")
	var ladder: Area2D = ladders[0] as Area2D
	mike.global_position = ladder.global_position + Vector2(0.0, 140.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var start_y: float = mike.global_position.y
	Input.action_press("move_up")
	for _frame: int in range(16):
		await get_tree().physics_frame
	Input.action_release("move_up")
	assert(mike.global_position.y < start_y - 18.0)
	game.queue_free()
	await get_tree().process_frame


func test_malkuth_hides_three_collectible_swords() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var course: Dictionary = game.course_for_level(1)
	assert(course.collectibles.size() == 3)
	assert(get_tree().get_nodes_in_group("mike_hidden_doors").size() == 1)
	var collectible_blocks: int = 0
	for child: Node in game.get_children():
		if child.is_in_group("mike_hidden_doors"):
			continue
		if child.get("collectible_id") != null and int(child.get("collectible_id")) >= 0 and child.has_method("bump"):
			collectible_blocks += 1
			child.bump()
	await get_tree().process_frame
	assert(collectible_blocks == 1)
	assert(get_tree().get_nodes_in_group("mike_collectibles").size() == 1)
	var door: Node = get_tree().get_nodes_in_group("mike_hidden_doors")[0]
	door.open()
	await get_tree().process_frame
	assert(get_tree().get_nodes_in_group("mike_collectibles").size() == 2)
	var dropper: Node = null
	for enemy: Node in get_tree().get_nodes_in_group("mike_enemies"):
		if enemy.has_meta("drops_collectible"):
			dropper = enemy
			break
	assert(dropper != null)
	dropper.take_damage(9)
	await get_tree().process_frame
	await get_tree().process_frame
	assert(get_tree().get_nodes_in_group("mike_collectibles").size() == 3)
	game.queue_free()
	await get_tree().process_frame


func test_yesod_contraption_opens_the_locked_chapel_sword() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 2
	game_manager.mike_advance_level = true
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var door: Node = get_tree().get_nodes_in_group("mike_hidden_doors")[0]
	assert(bool(door.get("locked")))
	door.try_open_from_attack(game.get_node("Mike"))
	assert(not bool(door.get("opened")))
	var seal: Area2D = game.get_node("LabyrinthPlatforms/MoonContraption") as Area2D
	assert(seal != null)
	game._on_collectible_contraption(game.get_node("Mike"), seal.get_node("MoonPad"), seal.get_child(2))
	await get_tree().process_frame
	assert(bool(door.get("opened")))
	game.queue_free()
	await get_tree().process_frame
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false


func test_netzach_sky_parkour_moves_and_hides_unique_swords() -> void:
	var game_manager: Node = get_node("/root/GameManager")
	game_manager.mike_level = 4
	game_manager.mike_advance_level = true
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var course: Dictionary = game.course_for_level(4)
	assert(course.collectibles.size() == 3)
	assert(get_tree().get_nodes_in_group("mike_hidden_doors").size() == 1)
	assert(get_tree().get_nodes_in_group("mike_collectibles").size() == 1)
	var movers: Array[Node] = get_tree().get_nodes_in_group("mike_moving_platforms")
	assert(movers.size() >= 4)
	var start_positions: Array[Vector2] = []
	var saw_horizontal := false
	var saw_vertical := false
	for mover: Node in movers:
		start_positions.append((mover as Node2D).global_position)
		if str(mover.get_meta("move_axis", "")) == "horizontal":
			saw_horizontal = true
		if str(mover.get_meta("move_axis", "")) == "vertical":
			saw_vertical = true
	assert(saw_horizontal and saw_vertical)
	for _frame: int in range(18):
		await get_tree().physics_frame
	var moved := false
	for index: int in range(movers.size()):
		if (movers[index] as Node2D).global_position.distance_to(start_positions[index]) > 4.0:
			moved = true
			break
	assert(moved)
	var door: Node = get_tree().get_nodes_in_group("mike_hidden_doors")[0]
	door.open()
	await get_tree().process_frame
	assert(get_tree().get_nodes_in_group("mike_collectibles").size() == 2)
	var dropper: Node = null
	for enemy: Node in get_tree().get_nodes_in_group("mike_enemies"):
		if enemy.has_meta("drops_collectible"):
			dropper = enemy
			break
	assert(dropper != null)
	assert(int(dropper.get_meta("drops_collectible")) == 11)
	dropper.take_damage(9)
	await get_tree().process_frame
	await get_tree().process_frame
	assert(get_tree().get_nodes_in_group("mike_collectibles").size() == 3)
	game.queue_free()
	await get_tree().process_frame
	game_manager.mike_level = 1
	game_manager.mike_advance_level = false


func test_mike_campaign_inserts_paroketh_and_abyss() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(game.LEVELS.size() == 12)
	assert(str(game.LEVELS[4].name) == "Paroketh")
	assert(str(game.LEVELS[8].name) == "Abyss")
	assert(str(game.LEVELS[11].name) == "Keter")
	var plan: Array = game.MikeStages.collectible_plan() if game.get("MikeStages") != null else []
	if plan.is_empty():
		var stage_script: Script = preload("res://scenes/levels/Michael/mike_stages.gd")
		plan = stage_script.collectible_plan()
	assert(plan.size() == 12)
	assert(int(plan[0].count) == 3)
	assert(int(plan[4].count) == 3)
	assert(int(plan[8].count) == 0)
	assert(int(plan[11].count) == 0)
	game.queue_free()
	await get_tree().process_frame


func test_mike_anointed_mode_still_blocks_damage() -> void:
	var game: Node = MikeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var mike: CharacterBody2D = game.get_node("Mike")
	mike.activate_anointed_mode()
	var starting_health: int = mike.health
	mike.take_damage(1)
	assert(mike.health == starting_health)
	assert(mike.current_mode_name() == "Anointed Mode")
	assert(mike.current_mode_display().begins_with("ANOINTED"))
	assert(mike.current_mode_time_left() > 9.0)
	var powerup_label: Label = mike.get_node_or_null("PowerupLabel") as Label
	assert(powerup_label != null)
	game._refresh_mode_status()
	assert(powerup_label.visible)
	assert(powerup_label.text.begins_with("ANOINTED"))
	assert(powerup_label.get_parent() == mike)
	game.queue_free()
	await get_tree().process_frame

