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
	var overlay: Control = menu.get_node("SkyOverlay") as Control
	var canopy: Control = menu.get_node("SkyOverlay/StarCanopy") as Control
	assert(overlay != null)
	assert(overlay.visible)
	assert(canopy != null)
	assert(canopy.star_count() >= 250)
	var settings: Node = get_node("/root/SettingsManager")
	var previous_parallax: bool = bool(settings.parallax_enabled)
	settings.parallax_enabled = false
	menu._apply_background()
	assert(overlay.visible)
	settings.parallax_enabled = previous_parallax
	menu._apply_background()
	var gradient: ColorRect = menu.get_node("SimpleGradientBg/Gradient") as ColorRect
	assert(gradient.top_color.b > gradient.top_color.g)
	menu.queue_free()
	await get_tree().process_frame


func test_main_menu_about_buttons_open_character_sheets() -> void:
	var menu: Node = MENU_SCENE.instantiate()
	add_child(menu)
	await get_tree().process_frame
	for game_id: String in ["yuri", "raph", "gabe", "mike"]:
		var card_name: String = "Card%s" % game_id.capitalize()
		var about_button: Button = menu.get_node("CharacterRow/%s/VBox/About%s" % [card_name, game_id.capitalize()]) as Button
		assert(about_button != null)
		assert(about_button.text == "About")
		about_button.pressed.emit()
		await get_tree().process_frame
		var sheet: Node = menu.get_node_or_null("CharacterSheet")
		assert(sheet != null)
		var title: Label = sheet.find_child("SheetTitle", true, false) as Label
		assert(title != null)
		assert(title.text == game_id.capitalize())
		var body: RichTextLabel = sheet.find_child("SheetBody", true, false) as RichTextLabel
		assert(body != null)
		assert(body.text.length() > 40)
		var close_button: Button = sheet.find_child("CloseSheet", true, false) as Button
		assert(close_button != null)
		close_button.pressed.emit()
		await get_tree().process_frame
		assert(menu.get_node_or_null("CharacterSheet") == null)
	menu._show_character_sheet("yuri")
	await get_tree().process_frame
	var yuri_body: RichTextLabel = menu.get_node("CharacterSheet").find_child("SheetBody", true, false) as RichTextLabel
	assert(yuri_body.text.contains("Genesis 3:24"))
	assert(yuri_body.text.contains("Classical Element: Earth"))
	menu._show_character_sheet("raph")
	await get_tree().process_frame
	var raph_body: RichTextLabel = menu.get_node("CharacterSheet").find_child("SheetBody", true, false) as RichTextLabel
	assert(raph_body.text.contains("Tobit 12:15"))
	assert(raph_body.text.contains("I am Raphael, one of the seven angels who stand in the glorious presence of the Lord, ready to serve him."))
	assert(raph_body.text.contains("Classical Element: Air"))
	menu._show_character_sheet("gabe")
	await get_tree().process_frame
	var gabe_body: RichTextLabel = menu.get_node("CharacterSheet").find_child("SheetBody", true, false) as RichTextLabel
	assert(gabe_body.text.contains("Luke 1:19"))
	assert(gabe_body.text.contains("Classical Element: Water"))
	menu._show_character_sheet("mike")
	await get_tree().process_frame
	var mike_body: RichTextLabel = menu.get_node("CharacterSheet").find_child("SheetBody", true, false) as RichTextLabel
	assert(mike_body.text.contains("Revelation 12:7"))
	assert(mike_body.text.contains("Classical Element: Fire"))
	menu.queue_free()
	await get_tree().process_frame
