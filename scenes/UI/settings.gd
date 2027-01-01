extends Control

const SceneNavigation := preload("res://scripts/scene_nav.gd")

const HOW_TO_PLAY_TEXT := """[font_size=22][b]How to Play[/b][/font_size]

[b]Global Controls[/b]
• Move: A / D or Left / Right arrows
• Jump: Space
• Attack: Enter
• Duck: Shift
• Yuri lanes: Up / Down arrows
• Yuri jump: Space
• Yuri charge: Enter (golems only)
• Pause: Escape
• Confirm: Enter / Space

[b]Mike — Daunting Quest[/b]
Side-scrolling platformer. Reach the goal flag, attack dragons and the wizard with Enter, and avoid contact damage and enemy shots. Climb ladders with W / S or Up / Down. Collect hearts to restore 1 HP. Bump ? blocks for a 50/50 drop: a star for Anointed Mode (10 seconds of invincibility) or a sword for Justice Mode (rapid fire and a fire burst on every attack).

[b]Gabe — Spectacular Collector[/b]
Fly with Space, move horizontally, collect green apples, and dodge red hazards. Survive 20 waves of increasing chaos. Each wave raises every score award by 1.8%, up to 36% on wave 20.

[b]Yuri — Crazy Endless Runner[/b]
Change lanes with Up / Down, then match the obstacle: Space jumps spikes, Shift ducks beams, Enter charges golems. Grab coins and power-ups across the track. The star starts Gold Rush: every coin turns gold for 9 seconds.

[b]Raph — Funny Flight[/b]
Bounce upward on platforms. Move left and right. Avoid spikes, crumbling platforms, and amber breaking platforms — do not fall below the camera.

[b]Leaderboard[/b]
Set your 3-character arcade initials below. Scores submit automatically when a run ends."""

@onready var _settings: Node = get_node("/root/SettingsManager")
@onready var _score_mgr: Node = get_node("/root/ScoreManager")
@onready var background_option: OptionButton = $MarginContainer/VBox/ScrollContainer/PanelContainer/VBox/BackgroundRow/BackgroundOption
@onready var initials_edit: LineEdit = $MarginContainer/VBox/ScrollContainer/PanelContainer/VBox/InitialsRow/InitialsEdit
@onready var initials_status: Label = $MarginContainer/VBox/ScrollContainer/PanelContainer/VBox/InitialsRow/InitialsStatus
@onready var vfx_check: CheckBox = $MarginContainer/VBox/ScrollContainer/PanelContainer/VBox/VfxRow/VfxCheck
@onready var parallax_check: CheckBox = $MarginContainer/VBox/ScrollContainer/PanelContainer/VBox/ParallaxRow/ParallaxCheck
@onready var how_to_play_label: RichTextLabel = $MarginContainer/VBox/ScrollContainer/PanelContainer/VBox/HowToPlayLabel
@onready var medals_list: VBoxContainer = $MarginContainer/VBox/ScrollContainer/PanelContainer/VBox/MedalsList


func _ready() -> void:
	_configure_background()
	_settings.apply_background(self, _settings.LEGACY_MENU)
	if not _settings.background_style_changed.is_connected(_on_background_style_changed):
		_settings.background_style_changed.connect(_on_background_style_changed)

	background_option.clear()
	background_option.add_item("Gradient", 0)
	background_option.add_item("Classic", 1)
	background_option.selected = 1 if _settings.background_style == "classic" else 0

	initials_edit.text = _settings.get_initials()
	vfx_check.button_pressed = _settings.visual_effects_enabled
	parallax_check.button_pressed = _settings.parallax_enabled
	how_to_play_label.text = HOW_TO_PLAY_TEXT
	_refresh_medals()
	get_node("/root/EventBus").medal_unlocked.connect(func(_id): _refresh_medals())


func _configure_background() -> void:
	var gradient: ColorRect = $SimpleGradientBg.get_node("Gradient")
	gradient.top_color = Color(0.42, 0.24, 0.62, 1.0)
	gradient.bottom_color = Color(0.16, 0.08, 0.28, 1.0)


func _refresh_medals() -> void:
	for child in medals_list.get_children():
		child.queue_free()
	for entry in _score_mgr.get_medal_entries():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var icon := ColorRect.new()
		icon.custom_minimum_size = Vector2(18, 18)
		icon.color = Color(1.0, 0.82, 0.2, 1.0) if entry["unlocked"] else Color(0.45, 0.42, 0.55, 1.0)
		row.add_child(icon)
		var label := Label.new()
		label.text = entry["label"]
		label.modulate = Color(1.0, 0.95, 0.7) if entry["unlocked"] else Color(0.75, 0.72, 0.82)
		row.add_child(label)
		medals_list.add_child(row)


func _on_background_option_item_selected(index: int) -> void:
	_settings.set_background_style("classic" if index == 1 else "gradient")


func _on_initials_edit_text_submitted(new_text: String) -> void:
	_save_initials(new_text)


func _on_initials_edit_focus_exited() -> void:
	_save_initials(initials_edit.text)


func _save_initials(text: String) -> void:
	if _settings.set_initials(text):
		initials_status.text = "Saved: %s" % _settings.get_initials()
		initials_status.modulate = Color(0.6, 1.0, 0.6)
	else:
		initials_status.text = "Use exactly 3 letters or numbers"
		initials_status.modulate = Color(1.0, 0.5, 0.5)


func _on_vfx_check_toggled(pressed: bool) -> void:
	_settings.set_visual_effects_enabled(pressed)


func _on_parallax_check_toggled(pressed: bool) -> void:
	_settings.set_parallax_enabled(pressed)


func _on_background_style_changed(_style: String) -> void:
	_settings.apply_background(self, _settings.LEGACY_MENU)


func _on_back_pressed() -> void:
	get_node("/root/AudioManager").play_ui_click()
	SceneNavigation.go("res://scenes/UI/main_menu.tscn")


func _on_exit_pressed() -> void:
	get_tree().quit()
