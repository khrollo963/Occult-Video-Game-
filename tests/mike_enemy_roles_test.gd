extends Node

const MIKE_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")
const MIKE_ENEMY_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_enemy.tscn")
const MIKE_ENVIRONMENT: Script = preload("res://scenes/levels/Michael/mike_environment.gd")


func test_mike_level_spawns_requested_villain_roles_and_brown_malkuth() -> void:
	var game: Node = MIKE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var enemies: Array[Node] = get_tree().get_nodes_in_group("mike_enemies")
	assert(enemies.size() == 3)
	var saw_snake: bool = false
	var saw_goblin: bool = false
	for enemy: Node in enemies:
		if enemy.enemy_type == "snake":
			saw_snake = true
		elif enemy.enemy_type == "goblinsmasher":
			saw_goblin = true
	assert(saw_snake and saw_goblin)
	assert(game.LEVELS[0].color.r > game.LEVELS[0].color.g)
	assert(game.get_node("LabyrinthPlatforms").get_child_count() >= 4)
	game.queue_free()
	await get_tree().process_frame


func test_mike_tileset_has_solid_ground_and_obstacle_atlas_tiles() -> void:
	var tileset: TileSet = MIKE_ENVIRONMENT.create_tileset()
	var atlas: TileSetAtlasSource = tileset.get_source(tileset.get_source_id(0)) as TileSetAtlasSource
	assert(atlas.get_tiles_count() == 64)
	assert(atlas.get_tile_data(Vector2i(4, 3), 0).get_collision_polygons_count(0) == 1)
	assert(atlas.get_tile_data(Vector2i(0, 0), 0).get_collision_polygons_count(0) == 0)


func test_mike_goblinsmasher_uses_full_animations_and_is_attackable() -> void:
	var goblinsmasher: CharacterBody2D = MIKE_ENEMY_SCENE.instantiate() as CharacterBody2D
	goblinsmasher.enemy_type = "goblinsmasher"
	add_child(goblinsmasher)
	await get_tree().process_frame
	assert(goblinsmasher.health == 4)
	var animations: AnimatedSprite2D = goblinsmasher.get_node("AnimatedSprite2D") as AnimatedSprite2D
	for animation_name: StringName in [&"idle", &"run", &"attack", &"hurt", &"death"]:
		assert(animations.sprite_frames.get_frame_count(animation_name) >= 2)
	assert(goblinsmasher.get_node("CollisionShape2D").shape.size.x > 78.0)
	goblinsmasher.take_damage(1)
	assert(goblinsmasher.health == 3)
	goblinsmasher.queue_free()
	await get_tree().process_frame
