extends Node

const MENU_SCENE: PackedScene = preload("res://scenes/UI/main_menu.tscn")


func test_main_menu_requests_and_loops_into_the_spaceship_music() -> void:
	var menu: Node = MENU_SCENE.instantiate()
	add_child(menu)
	await get_tree().process_frame
	var player: AudioStreamPlayer = menu.get_node("AudioStreamPlayer")
	assert(player != null)
	assert(player.playing)
	assert(player.stream is AudioStreamWAV)
	var stream: AudioStreamWAV = player.stream as AudioStreamWAV
	assert(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD)
	assert(stream.get_length() > 0.0)
	menu.queue_free()
	await get_tree().process_frame


func test_main_menu_has_detailed_star_canopy() -> void:
	var menu: Node = MENU_SCENE.instantiate()
	add_child(menu)
	await get_tree().process_frame
	var canopy: Control = menu.get_node("SkyOverlay/StarCanopy") as Control
	assert(canopy != null)
	assert(canopy.star_count() >= 250)
	var gradient: ColorRect = menu.get_node("SimpleGradientBg/Gradient") as ColorRect
	assert(gradient.top_color.b > gradient.top_color.g)
	menu.queue_free()
	await get_tree().process_frame
