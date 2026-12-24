extends Node

const GabeScene: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")


func test_gabe_sprite_crops_are_unchanged_with_projectile_attack() -> void:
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
	var player: Node = player_sprites[0].get_parent()
	player.shoot_projectile()
	assert(game.get_node_or_null("GabeProjectile") != null)
	assert(not player.has_method("start_lunge"))
	assert(attack_texture.get_size() == Vector2(130, 80))
	game.queue_free()
	await get_tree().process_frame
