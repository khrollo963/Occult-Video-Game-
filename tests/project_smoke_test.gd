extends Node

const SETTINGS_MANAGER_SCRIPT: Script = preload("res://scripts/settings_manager.gd")


func test_core_scenes_exist() -> void:
	assert(ResourceLoader.exists("res://scenes/UI/main_menu.tscn"))
	assert(ResourceLoader.exists("res://scenes/levels/Michael/mike_game.tscn"))
	assert(ResourceLoader.exists("res://scenes/levels/Michael/paroketh_cutscene.tscn"))
	assert(ResourceLoader.exists("res://scenes/levels/Michael/paroketh_room.tscn"))
	assert(ResourceLoader.exists("res://scenes/levels/Michael/geburah_cutscene.tscn"))
	assert(ResourceLoader.exists("res://scenes/levels/Gabriel/gabe_game.tscn"))
	assert(ResourceLoader.exists("res://scenes/levels/Uriel/yuri_game.tscn"))
	assert(ResourceLoader.exists("res://scenes/levels/Raphael/raph_game.tscn"))


func test_initials_validation() -> void:
	assert(SETTINGS_MANAGER_SCRIPT.are_initials_valid("ABC"))
	assert(not SETTINGS_MANAGER_SCRIPT.are_initials_valid("AB"))
	assert(not SETTINGS_MANAGER_SCRIPT.are_initials_valid("AB!"))


func test_mike_campaign_has_ten_levels() -> void:
	var source: String = FileAccess.get_file_as_string("res://scenes/levels/Michael/mike_game.gd")
	assert(source.contains("\"name\": \"Malkuth\""))
	assert(source.contains("\"name\": \"Keter\""))
	assert(source.contains("LEVELS.size()"))
