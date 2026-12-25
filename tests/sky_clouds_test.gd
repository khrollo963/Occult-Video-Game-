extends Node

const SKY_CLOUDS_SCRIPT: Script = preload("res://scenes/shared/sky_clouds.gd")
const PARALLAX_SCRIPT: Script = preload("res://scripts/parallax_setup.gd")


func test_cloud_group_uses_multiple_cloud_textures_and_modes() -> void:
	var clouds: SkyClouds = SKY_CLOUDS_SCRIPT.new() as SkyClouds
	clouds.setup("night")
	add_child(clouds)
	assert(clouds.get_child_count() == 18)
	var texture_paths: Dictionary = {}
	for child: Node in clouds.get_children():
		var cloud: Sprite2D = child as Sprite2D
		assert(cloud.texture != null)
		texture_paths[cloud.texture.resource_path] = true
	assert(texture_paths.size() >= 5)
	for texture: Texture2D in SkyClouds.CLOUD_TEXTURES:
		var source_image: Image = texture.get_image()
		assert(source_image.get_pixel(0, 0).a8 == 0)
		var transparent_pixel_count: int = 0
		for pixel_y: int in range(source_image.get_height()):
			for pixel_x: int in range(source_image.get_width()):
				if source_image.get_pixel(pixel_x, pixel_y).a8 == 0:
					transparent_pixel_count += 1
		assert(transparent_pixel_count > 0)
	clouds.queue_free()
	await get_tree().process_frame


func test_character_parallax_layers_add_sky_clouds() -> void:
	for mode: String in ["day", "night"]:
		var parallax: ParallaxSetup = PARALLAX_SCRIPT.new() as ParallaxSetup
		parallax.cloud_sky_mode = mode
		add_child(parallax)
		await get_tree().process_frame
		var cloud_layer: SkyClouds = parallax.get_node_or_null("SkyClouds") as SkyClouds
		assert(cloud_layer != null)
		assert(cloud_layer.get_child_count() == 18)
		parallax.queue_free()
		await get_tree().process_frame
