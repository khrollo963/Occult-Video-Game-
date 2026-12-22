extends Node

const GabeScene: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")


func test_gabe_sprite_crops_isolate_idle_and_full_lunge() -> void:
	var game: Node = GabeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var player_sprites: Array[Node] = game.find_children("*", "AnimatedSprite2D", true, false)
	assert(player_sprites.size() == 1)
	assert(player_sprites[0].get_parent().name == "Gabe")
	var sprite: AnimatedSprite2D = player_sprites[0]
	var frames: SpriteFrames = sprite.sprite_frames
	var idle_texture: AtlasTexture = frames.get_frame_texture(&"idle", 0) as AtlasTexture
	assert(idle_texture != null)
	assert(idle_texture.region == Rect2(0, 0, 34, 82))
	var attack_texture: AtlasTexture = frames.get_frame_texture(&"attack", 0) as AtlasTexture
	assert(attack_texture != null)
	assert(attack_texture.region == Rect2(180, 83, 130, 80))
	assert(sprite.animation_finished.is_connected(Callable(player_sprites[0].get_parent(), "_on_attack_animation_finished")))
	var player: Node = player_sprites[0].get_parent()
	player.start_lunge()
	await get_tree().process_frame
	assert(sprite.animation == &"attack")
	assert(player.is_lunging)
	assert(attack_texture.get_size() == Vector2(130, 80))
	player.is_lunging = false
	sprite.animation_finished.emit()
	assert(sprite.animation != &"attack")
	game.queue_free()
	await get_tree().process_frame
