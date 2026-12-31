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
	add_child(block)
	await get_tree().process_frame
	block.bump()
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
