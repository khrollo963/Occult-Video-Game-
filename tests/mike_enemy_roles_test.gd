extends Node

const MIKE_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")
const MIKE_ENEMY_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_enemy.tscn")
const MIKE_ENVIRONMENT: Script = preload("res://scenes/levels/Michael/mike_environment.gd")


func test_mike_level_spawns_requested_villain_roles_and_brown_malkuth() -> void:
	var game: Node = MIKE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var enemies: Array[Node] = get_tree().get_nodes_in_group("mike_enemies")
	assert(enemies.size() >= 6)
	var enemy_xs: Array[float] = []
	for enemy: Node in enemies:
		enemy_xs.append((enemy as Node2D).global_position.x)
	enemy_xs.sort()
	assert(enemy_xs[enemy_xs.size() - 1] - enemy_xs[0] >= 1800.0)
	var saw_earth: bool = false
	var saw_wizard: bool = false
	for enemy: Node in enemies:
		assert(enemy.enemy_type != "snake")
		assert(enemy.enemy_type != "goblinsmasher")
		if enemy.enemy_type == "earth_dragon":
			saw_earth = true
		elif enemy.enemy_type == "sorcerer":
			saw_wizard = true
	assert(saw_earth and saw_wizard)
	var start_x: Dictionary = {}
	for enemy: Node in enemies:
		start_x[enemy] = (enemy as Node2D).global_position.x
	await get_tree().create_timer(0.7).timeout
	var moved_foes: int = 0
	for enemy: Node in enemies:
		if not is_instance_valid(enemy):
			continue
		var body: CharacterBody2D = enemy as CharacterBody2D
		assert(body.is_on_floor())
		if absf(body.global_position.x - float(start_x[enemy])) > 18.0:
			moved_foes += 1
		var enemy_box := Rect2(body.global_position + Vector2(-40.0, -70.0), Vector2(80.0, 68.0))
		for solid: Node in game.get_node("LabyrinthPlatforms").get_children():
			if not (solid is StaticBody2D):
				continue
			var shape_node: CollisionShape2D = solid.get_node_or_null("CollisionShape2D") as CollisionShape2D
			if shape_node == null or not (shape_node.shape is RectangleShape2D):
				continue
			var solid_size: Vector2 = (shape_node.shape as RectangleShape2D).size
			var solid_box := Rect2((solid as StaticBody2D).position - solid_size * 0.5, solid_size)
			if enemy_box.intersects(solid_box):
				assert(body.global_position.y <= solid_box.position.y + 6.0)
	assert(moved_foes >= 2)
	assert(game.LEVELS[0].color.r > game.LEVELS[0].color.g)
	assert(game.get_node("LabyrinthPlatforms").get_child_count() >= 4)
	assert(game.get_node_or_null("LabyrinthPlatforms/PlatformDressing") != null)
	var dressed: Node = game.get_node("LabyrinthPlatforms/MalkuthPlatform_0/PlatformArt")
	assert(dressed.get_child_count() >= 1)
	game.queue_free()
	await get_tree().process_frame


func test_mike_tileset_has_solid_ground_and_obstacle_atlas_tiles() -> void:
	var tileset: TileSet = MIKE_ENVIRONMENT.create_tileset()
	var atlas: TileSetAtlasSource = tileset.get_source(tileset.get_source_id(0)) as TileSetAtlasSource
	assert(atlas.get_tiles_count() == 64)
	assert(atlas.get_tile_data(Vector2i(4, 3), 0).get_collision_polygons_count(0) == 1)
	assert(atlas.get_tile_data(Vector2i(0, 0), 0).get_collision_polygons_count(0) == 0)


func test_mike_dragon_and_wizard_use_full_animations_and_are_attackable() -> void:
	var dragon: CharacterBody2D = MIKE_ENEMY_SCENE.instantiate() as CharacterBody2D
	dragon.enemy_type = "earth_dragon"
	add_child(dragon)
	await get_tree().process_frame
	assert(dragon.health == 4)
	var dragon_animations: AnimatedSprite2D = dragon.get_node("AnimatedSprite2D") as AnimatedSprite2D
	for animation_name: StringName in [&"idle", &"walk", &"hurt", &"death", &"breath"]:
		assert(dragon_animations.sprite_frames.get_frame_count(animation_name) >= 2)
	assert(dragon_animations.material == null)
	var breath_frame: AtlasTexture = dragon_animations.sprite_frames.get_frame_texture(&"breath", 1) as AtlasTexture
	assert(breath_frame.region.size.x >= 100.0)
	var idle_frame: AtlasTexture = dragon_animations.sprite_frames.get_frame_texture(&"idle", 0) as AtlasTexture
	var idle_image: Image = idle_frame.get_image()
	assert(idle_image.get_pixel(1, 1).a < 0.08)
	var kept_body: bool = false
	for sample_y: int in range(0, idle_image.get_height(), 3):
		for sample_x: int in range(0, idle_image.get_width(), 3):
			var pixel: Color = idle_image.get_pixel(sample_x, sample_y)
			if pixel.a > 0.8 and pixel.r < 0.28 and pixel.g < 0.24:
				kept_body = true
				break
		if kept_body:
			break
	assert(kept_body)
	assert(dragon.get_node("CollisionShape2D").shape.size.x > 78.0)
	dragon.take_damage(1)
	assert(dragon.health == 3)
	dragon.queue_free()
	await get_tree().process_frame
	var wizard: CharacterBody2D = MIKE_ENEMY_SCENE.instantiate() as CharacterBody2D
	wizard.enemy_type = "sorcerer"
	add_child(wizard)
	await get_tree().process_frame
	assert(wizard.health == 6)
	assert(wizard.get_node("CollisionShape2D").shape.size.y >= 100.0)
	var wizard_animations: AnimatedSprite2D = wizard.get_node("AnimatedSprite2D") as AnimatedSprite2D
	assert(wizard_animations.sprite_frames.get_frame_count(&"idle") >= 3)
	assert(wizard_animations.sprite_frames.get_frame_count(&"walk") >= 3)
	assert(wizard_animations.sprite_frames.get_frame_count(&"cast") >= 4)
	assert(wizard_animations.sprite_frames.get_frame_count(&"hurt") >= 2)
	assert(wizard_animations.scale.x >= 1.1)
	wizard.queue_free()
	await get_tree().process_frame
