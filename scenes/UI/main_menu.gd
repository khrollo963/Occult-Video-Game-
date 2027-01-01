extends Control

const GAME_SCENES := {
	"mike": "res://scenes/levels/Michael/mike_game.tscn",
	"gabe": "res://scenes/levels/Gabriel/gabe_game.tscn",
	"yuri": "res://scenes/levels/Uriel/yuri_game.tscn",
	"raph": "res://scenes/levels/Raphael/raph_game.tscn",
}
const GAME_NAMES := {
	"mike": "Mike's Daunting Quest",
	"gabe": "Gabe's Spectacular Collector",
	"yuri": "Yuri's Crazy Endless Runner",
	"raph": "Raph's Funny Flight",
}
const ButtonSheen := preload("res://scenes/UI/button_sheen.gd")
const SceneNavigation := preload("res://scripts/scene_nav.gd")
const MenuStarCanopy := preload("res://scenes/UI/menu_star_canopy.gd")
const CharacterSheets := preload("res://scenes/UI/character_sheets.gd")

@onready var _settings: Node = get_node("/root/SettingsManager")
@onready var _score_mgr: Node = get_node("/root/ScoreManager")
@onready var splash: ColorRect = $RandomSplash/Panel
@onready var splash_label: Label = $RandomSplash/Panel/Center/Label
const MENU_THEME: AudioStreamWAV = preload("res://audio/1. Into The Spaceship.wav")


func _ready() -> void:
	_configure_background()
	_build_star_canopy()
	_apply_background()
	if not _settings.background_style_changed.is_connected(_on_background_style_changed):
		_settings.background_style_changed.connect(_on_background_style_changed)
	_ensure_about_buttons()
	_apply_button_sheen()
	_update_best_scores()
	if _settings.needs_initials_prompt():
		_show_initials_prompt()
	splash.visible = false


func _ensure_about_buttons() -> void:
	var cards: Dictionary = {
		"yuri": "CardYuri",
		"raph": "CardRaph",
		"gabe": "CardGabe",
		"mike": "CardMike",
	}
	for game_id: String in cards.keys():
		var card_name: String = str(cards[game_id])
		var vbox: VBoxContainer = get_node_or_null("CharacterRow/%s/VBox" % card_name) as VBoxContainer
		if vbox == null:
			continue
		var button_name: String = "About%s" % game_id.capitalize()
		var about_button: Button = vbox.get_node_or_null(button_name) as Button
		if about_button == null:
			about_button = Button.new()
			about_button.name = button_name
			about_button.text = "About"
			about_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			vbox.add_child(about_button)
		var handler: Callable = Callable(self, "_on_about_%s_pressed" % game_id)
		if not about_button.pressed.is_connected(handler):
			about_button.pressed.connect(handler)
		var card: Control = get_node_or_null("CharacterRow/%s" % card_name) as Control
		if card != null:
			card.custom_minimum_size = Vector2(220, 356)


func _apply_button_sheen() -> void:
	var buttons: Array[Button] = []
	for path: String in [
		"BottomNav/StartButton",
		"BottomNav/SettingsButton",
		"BottomNav/CodexButton",
		"BottomNav/ScriptureButton",
		"BottomNav/LeaderboardButton",
		"LoreButton",
		"AboutButton",
		"CharacterRow/CardYuri/VBox/ButtonYuri",
		"CharacterRow/CardRaph/VBox/ButtonRaph",
		"CharacterRow/CardGabe/VBox/ButtonGabe",
		"CharacterRow/CardMike/VBox/ButtonMike",
		"CharacterRow/CardYuri/VBox/AboutYuri",
		"CharacterRow/CardRaph/VBox/AboutRaph",
		"CharacterRow/CardGabe/VBox/AboutGabe",
		"CharacterRow/CardMike/VBox/AboutMike",
	]:
		var button: Button = get_node_or_null(path) as Button
		if button != null:
			buttons.append(button)
	ButtonSheen.apply_to_buttons(buttons)


func _update_best_scores() -> void:
	_set_card_best($CharacterRow/CardMike/VBox, "mike")
	_set_card_best($CharacterRow/CardGabe/VBox, "gabe")
	_set_card_best($CharacterRow/CardYuri/VBox, "yuri")
	_set_card_best($CharacterRow/CardRaph/VBox, "raph")


func _set_card_best(card_vbox: VBoxContainer, game_id: String) -> void:
	var label: Label = card_vbox.get_node_or_null("BestLabel")
	if label == null:
		label = Label.new()
		label.name = "BestLabel"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 18)
		card_vbox.add_child(label)
	var best: int = _score_mgr.get_best(game_id)
	label.text = "Best: %d" % best if best > 0 else "Best: —"


func _configure_background() -> void:
	var gradient: ColorRect = $SimpleGradientBg.get_node("Gradient")
	gradient.top_color = Color(0.42, 0.24, 0.62, 1.0)
	gradient.bottom_color = Color(0.16, 0.08, 0.28, 1.0)
	if gradient.material is ShaderMaterial:
		var background_material: ShaderMaterial = gradient.material as ShaderMaterial
		background_material.set_shader_parameter("top_color", gradient.top_color)
		background_material.set_shader_parameter("bottom_color", gradient.bottom_color)


func _build_star_canopy() -> void:
	var overlay: Control = $SkyOverlay
	for child: Node in overlay.get_children():
		child.queue_free()
	var canopy: Control = MenuStarCanopy.new()
	canopy.name = "StarCanopy"
	canopy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(canopy)


func _apply_background() -> void:
	_settings.apply_background(self, _settings.LEGACY_MENU)


func _ui_click() -> void:
	get_node("/root/AudioManager").play_ui_click()


func start_random_game() -> void:
	var ids := GAME_SCENES.keys()
	var pick: String = ids.pick_random()
	_show_splash_then_go(pick)


func _show_splash_then_go(game_id: String) -> void:
	splash_label.text = GAME_NAMES.get(game_id, game_id.capitalize())
	splash.visible = true
	await get_tree().create_timer(1.1).timeout
	splash.visible = false
	_go_game(game_id)


func _go_game(game_id: String) -> void:
	_ui_click()
	SceneNavigation.go(GAME_SCENES[game_id])


func _show_initials_prompt() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Arcade Initials"
	dialog.dialog_text = ""
	dialog.min_size = Vector2i(420, 160)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 8)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)

	var prompt := Label.new()
	prompt.text = "Enter 3 letters or numbers for the global leaderboard:"
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var edit := LineEdit.new()
	edit.name = "InitialsEdit"
	edit.max_length = 3
	edit.placeholder_text = "ABC"
	edit.custom_minimum_size = Vector2(280, 52)
	edit.virtual_keyboard_enabled = true
	edit.virtual_keyboard_show_on_focus = true
	edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_DEFAULT

	var key_grid: GridContainer = GridContainer.new()
	key_grid.name = "InitialsKeyboard"
	key_grid.columns = 6
	key_grid.add_theme_constant_override("h_separation", 6)
	key_grid.add_theme_constant_override("v_separation", 6)
	for key_text: String in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789":
		var key_button: Button = Button.new()
		key_button.text = key_text
		key_button.custom_minimum_size = Vector2(44, 44)
		key_button.pressed.connect(func() -> void:
			if edit.text.length() < edit.max_length:
				edit.insert_text_at_caret(key_text)
		)
		key_grid.add_child(key_button)
	var backspace_button: Button = Button.new()
	backspace_button.text = "⌫"
	backspace_button.custom_minimum_size = Vector2(94, 44)
	backspace_button.pressed.connect(func() -> void:
		if edit.caret_column > 0:
			edit.delete_text(edit.caret_column - 1, edit.caret_column)
	)
	key_grid.add_child(backspace_button)

	vbox.add_child(prompt)
	vbox.add_child(edit)
	vbox.add_child(key_grid)
	margin.add_child(vbox)
	dialog.add_child(margin)

	var enter_button: Button = Button.new()
	enter_button.name = "InitialsEnterButton"
	enter_button.text = "ENTER"
	enter_button.custom_minimum_size = Vector2(94, 44)
	enter_button.pressed.connect(func() -> void:
		if not _settings.set_initials(edit.text):
			_settings.set_initials("GLQ")
		dialog.hide()
	)
	key_grid.add_child(enter_button)
	dialog.register_text_enter(edit)
	dialog.confirmed.connect(func():
		if not _settings.set_initials(edit.text):
			_settings.set_initials("GLQ")
	)
	add_child(dialog)
	dialog.popup_centered()
	edit.grab_focus.call_deferred()


func _on_start_button_pressed() -> void:
	start_random_game()


func _on_settings_button_pressed() -> void:
	_ui_click()
	SceneNavigation.go("res://scenes/UI/settings.tscn")


func _on_codex_button_pressed() -> void:
	_ui_click()
	SceneNavigation.go("res://scenes/UI/codex.tscn")


func _on_leaderboard_button_pressed() -> void:
	_ui_click()
	SceneNavigation.go("res://scenes/UI/leaderboard.tscn")


func _on_scripture_button_pressed() -> void:
	_ui_click()
	SceneNavigation.go("res://scenes/UI/scripture.tscn")


func _on_lore_button_pressed() -> void:
	_ui_click()
	SceneNavigation.go("res://scenes/UI/lore.tscn")


func _on_about_button_pressed() -> void:
	_ui_click()
	SceneNavigation.go("res://scenes/UI/about.tscn")


func _on_about_yuri_pressed() -> void:
	_show_character_sheet("yuri")


func _on_about_raph_pressed() -> void:
	_show_character_sheet("raph")


func _on_about_gabe_pressed() -> void:
	_show_character_sheet("gabe")


func _on_about_mike_pressed() -> void:
	_show_character_sheet("mike")


func _show_character_sheet(game_id: String) -> void:
	_ui_click()
	var existing: Node = get_node_or_null("CharacterSheet")
	if existing != null:
		existing.free()
	var sheet: Dictionary = CharacterSheets.sheet_for(game_id)
	if sheet.is_empty():
		return
	var layer := CanvasLayer.new()
	layer.name = "CharacterSheet"
	layer.layer = 40
	add_child(layer)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.04, 0.02, 0.10, 0.94)
	dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			layer.queue_free()
	)
	layer.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -430.0
	panel.offset_top = -310.0
	panel.offset_right = 430.0
	panel.offset_bottom = 310.0
	layer.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title := Label.new()
	title.name = "SheetTitle"
	title.text = str(sheet.get("name", game_id.capitalize()))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(1.0, 1.0, 0.28, 1.0))
	vbox.add_child(title)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(800, 460)
	vbox.add_child(scroll)

	var body := RichTextLabel.new()
	body.name = "SheetBody"
	body.bbcode_enabled = true
	body.fit_content = true
	body.scroll_active = false
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.custom_minimum_size = Vector2(780, 0)
	body.add_theme_font_size_override("normal_font_size", 20)
	body.text = str(sheet.get("body", ""))
	scroll.add_child(body)

	var close_button := Button.new()
	close_button.name = "CloseSheet"
	close_button.text = "Close"
	close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_button.pressed.connect(func() -> void:
		_ui_click()
		layer.queue_free()
	)
	vbox.add_child(close_button)
	ButtonSheen.apply_to_buttons([close_button])


func _on_button_mike_pressed() -> void:
	_go_game("mike")


func _on_button_gabe_pressed() -> void:
	_go_game("gabe")


func _on_button_yuri_pressed() -> void:
	_go_game("yuri")


func _on_button_raph_pressed() -> void:
	_go_game("raph")


func _on_background_style_changed(_style: String) -> void:
	_apply_background()
