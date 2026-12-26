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
