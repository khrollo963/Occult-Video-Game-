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
	block.bump()
	assert(get_tree().get_nodes_in_group("star_powerup").size() == 1)
	block.queue_free()
	for star: Node in released:
		star.queue_free()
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
