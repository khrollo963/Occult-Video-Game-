class_name MikeEnvironment
extends RefCounted

const MIKE_TILESET_TEXTURE: Texture2D = preload("res://assets/platforms/mike_tileset.png")
const TILE_SIZE: int = 16


static func create_tileset() -> TileSet:
	var tileset: TileSet = TileSet.new()
	tileset.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 1)
	var atlas: TileSetAtlasSource = TileSetAtlasSource.new()
	atlas.texture = MIKE_TILESET_TEXTURE
	atlas.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	for y: int in range(4):
		for x: int in range(16):
			atlas.create_tile(Vector2i(x, y))
	tileset.add_source(atlas)
	for tile_index: int in range(16):
		_set_solid_tile(atlas, Vector2i(tile_index, 3))
	for tile_index: int in range(16):
		_set_solid_tile(atlas, Vector2i(tile_index, 2))
	for tile_y: int in range(2):
		for tile_x: int in range(3):
			_set_solid_tile(atlas, Vector2i(10 + tile_x, tile_y))
	for tile_index: int in range(16):
		_set_solid_tile(atlas, Vector2i(tile_index, 1))
	return tileset


static func _set_solid_tile(atlas: TileSetAtlasSource, atlas_coords: Vector2i) -> void:
	var tile_data: TileData = atlas.get_tile_data(atlas_coords, 0)
	tile_data.set_collision_polygons_count(0, 1)
	tile_data.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(-8.0, -8.0), Vector2(8.0, -8.0), Vector2(8.0, 8.0), Vector2(-8.0, 8.0),
	]))
