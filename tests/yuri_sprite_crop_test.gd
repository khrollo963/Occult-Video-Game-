extends Node

const YURI_FRAMES: SpriteFrames = preload("res://assets/characters/frames/yuri_bull.tres")
const SOURCE_SIZE: Vector2 = Vector2(596, 192)
const EXPECTED_REGIONS: Dictionary = {
	&"idle": [Rect2(6, 13, 126, 87)],
	&"jump": [Rect2(9, 103, 114, 83)],
	&"duck": [Rect2(262, 24, 127, 76)],
	&"run": [
		Rect2(138, 4, 120, 98),
		Rect2(262, 24, 127, 76),
		Rect2(400, 24, 126, 76),
		Rect2(152, 109, 145, 79),
		Rect2(305, 113, 141, 75),
	],
}


func test_yuri_animation_crops_are_tight_and_inside_source_sheet() -> void:
	for animation: StringName in EXPECTED_REGIONS:
		var expected: Array = EXPECTED_REGIONS[animation]
		assert(YURI_FRAMES.get_frame_count(animation) == expected.size())
		for frame_index: int in range(expected.size()):
			var texture: AtlasTexture = YURI_FRAMES.get_frame_texture(animation, frame_index) as AtlasTexture
			assert(texture != null)
			assert(texture.region == expected[frame_index])
			assert(Rect2(Vector2.ZERO, SOURCE_SIZE).encloses(texture.region))
			var crop_image: Image = texture.get_image()
			var alpha_bounds: Rect2i = crop_image.get_used_rect()
			assert(alpha_bounds.size.x > 0 and alpha_bounds.size.y > 0)
			assert(alpha_bounds.position.x >= 0 and alpha_bounds.position.y >= 0)
			assert(alpha_bounds.end.x <= crop_image.get_width())
			assert(alpha_bounds.end.y <= crop_image.get_height())


func test_yuri_player_has_expected_sprite_frame_resource() -> void:
	var scene: PackedScene = load("res://scenes/levels/Uriel/yuri_game.tscn")
	var game: Node = scene.instantiate()
	add_child(game)
	var sprite: AnimatedSprite2D = game.get_node("Yuri/AnimatedSprite2D")
	assert(sprite.sprite_frames == YURI_FRAMES)
	assert(sprite.visible)
	game.queue_free()
	await get_tree().process_frame
