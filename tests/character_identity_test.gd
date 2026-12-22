extends Node

const GabeScene: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")
const YuriScene: PackedScene = preload("res://scenes/levels/Uriel/yuri_game.tscn")
const RaphScene: PackedScene = preload("res://scenes/levels/Raphael/raph_game.tscn")
const RaphPlatformScene: PackedScene = preload("res://scenes/levels/Raphael/raph_platform.tscn")


func test_gabe_starts_visible_and_can_flap() -> void:
	var game: Node = GabeScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: CharacterBody2D = game.get_node("Gabe")
	var sprite: AnimatedSprite2D = gabe.get_node("AnimatedSprite2D")
	assert(gabe.visible)
	assert(sprite.visible)
	assert(sprite.sprite_frames.get_animation_loop_mode(&"fly") == SpriteFrames.LOOP_LINEAR)
	assert(game.find_children("Gabe", "CharacterBody2D", true, false).size() == 1)
	assert(game.find_children("*", "AnimatedSprite2D", true, false).size() == 1)
	assert(game.get_node("Gabe/Attackbox").monitoring == false)
	Input.action_press("jump")
	gabe.handle_input(1.0 / 60.0)
	Input.action_release("jump")
	assert(gabe.velocity.y < 0.0)
	gabe.facing_direction = -1.0
	gabe.start_lunge()
	assert(gabe.velocity.x < 0.0)
	assert(gabe.is_lunging)
	assert(gabe.get_node("Attackbox").monitoring == false)
	await get_tree().process_frame
	assert(gabe.get_node("Attackbox").monitoring)
	assert(game.get_node("SkyOverlay").layer < 0)
	assert(game.get_node("Gabe/AnimatedSprite2D").sprite_frames.get_frame_count(&"fly") == 6)
	var first_fly_frame: AtlasTexture = game.get_node("Gabe/AnimatedSprite2D").sprite_frames.get_frame_texture(&"fly", 0) as AtlasTexture
	assert(first_fly_frame != null)
	assert(first_fly_frame.region.size == Vector2(75, 75))
	var last_fly_frame: AtlasTexture = game.get_node("Gabe/AnimatedSprite2D").sprite_frames.get_frame_texture(&"fly", 5) as AtlasTexture
	assert(last_fly_frame != null)
	assert(last_fly_frame.region.position.x + last_fly_frame.region.size.x < 728)
	game.queue_free()
	await get_tree().process_frame


func test_raph_golden_platform_marks_identity() -> void:
	var platform: Node = RaphPlatformScene.instantiate()
	add_child(platform)
	platform.setup("golden")
	assert(platform.is_in_group("raph_golden_platform"))
	platform.queue_free()
	await get_tree().process_frame


func test_yuri_scene_loads_player() -> void:
	var game: Node = YuriScene.instantiate()
	add_child(game)
	await get_tree().process_frame
	assert(game.get_node_or_null("Yuri") != null)
	game.queue_free()
	await get_tree().process_frame
