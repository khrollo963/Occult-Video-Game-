extends Node

const SETTINGS_SCENE: PackedScene = preload("res://scenes/UI/settings.tscn")


func test_settings_page_keeps_preferences_but_removes_gameplay_mutators() -> void:
	var settings_page: Control = SETTINGS_SCENE.instantiate() as Control
	add_child(settings_page)
	await get_tree().process_frame
	var panel: Node = settings_page.get_node("MarginContainer/VBox/ScrollContainer/PanelContainer/VBox")
	for mutator_name: String in ["MikeRow", "GabeRow", "YuriSpeedRow", "YuriObstacleRow", "RaphRow"]:
		assert(panel.get_node_or_null(mutator_name) == null)
	assert(panel.get_node_or_null("BackgroundRow") != null)
	assert(panel.get_node_or_null("InitialsRow") != null)
	assert(panel.get_node_or_null("VfxRow") != null)
	assert(panel.get_node_or_null("ParallaxRow") != null)
	settings_page.queue_free()
	await get_tree().process_frame
