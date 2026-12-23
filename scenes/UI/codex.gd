extends Control

const SceneNavigation := preload("res://scripts/scene_nav.gd")


func _ready() -> void:
	var background: ColorRect = ColorRect.new()
	background.color = Color(0.12, 0.06, 0.2, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(800, 560)
	center.add_child(panel)
	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	panel.add_child(margin)
	var layout: VBoxContainer = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	margin.add_child(layout)
	var title: Label = Label.new()
	title.text = "ARCADE CODEX"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	layout.add_child(title)
	var subtitle: Label = Label.new()
	subtitle.text = "Your four trials, recent runs, and mastery records"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)
	var summary: Label = Label.new()
	summary.name = "ProfileSummary"
	summary.text = ""
	summary.add_theme_font_size_override("font_size", 20)
	layout.add_child(summary)
	var history: RichTextLabel = RichTextLabel.new()
	history.name = "RunHistory"
	history.bbcode_enabled = true
	history.fit_content = true
	history.custom_minimum_size = Vector2(0, 250)
	layout.add_child(history)
	var back: Button = Button.new()
	back.text = "Back to Menu"
	back.pressed.connect(_on_back_pressed)
	layout.add_child(back)
	_refresh(summary, history)


func _refresh(summary: Label, history: RichTextLabel) -> void:
	var profile: Node = get_node("/root/GameProfile")
	var run_history: Node = get_node("/root/RunHistory")
	summary.text = "\n".join(profile.get_summary_lines())
	history.clear()
	history.append_text("[b]RECENT RUNS[/b]\n")
	for game_id: String in ["mike", "gabe", "yuri", "raph"]:
		var records: Array[Dictionary] = run_history.get_recent_runs(game_id)
		history.append_text("\n[color=#ffd966]%s[/color]\n" % game_id.to_upper())
		if records.is_empty():
			history.append_text("  No recorded runs yet.\n")
			continue
		for index: int in range(mini(records.size(), 3)):
			var record: Dictionary = records[index]
			var best_marker: String = "  NEW BEST" if bool(record.get("new_best", false)) else ""
			var duration: int = int(record.get("duration_seconds", 0))
			var duration_label: String = "  %ds" % duration if duration > 0 else ""
			history.append_text("  %d. Score %d%s%s\n" % [index + 1, int(record.get("score", 0)), duration_label, best_marker])


func _on_back_pressed() -> void:
	SceneNavigation.go("res://scenes/UI/main_menu.tscn")
