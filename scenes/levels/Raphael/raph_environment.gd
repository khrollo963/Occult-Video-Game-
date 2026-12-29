class_name RaphEnvironment
extends RefCounted

const RAPH_TILESET_TEXTURE: Texture2D = preload("res://assets/platforms/Raph_tileset.png")
const TILE_SIZE: int = 16


static func create_platform_layer(parent: Node, platform_width: float, platform_height: float, platform_name: String) -> TileMapLayer:
	var tile_layer: TileMapLayer = TileMapLayer.new()
	tile_layer.name = platform_name
	tile_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tile_layer.z_index = 2
	tile_layer.tile_set = _create_tileset()
	parent.add_child(tile_layer)
	var columns: int = maxi(1, ceili(platform_width / float(TILE_SIZE)))
	var rows: int = maxi(1, ceili(platform_height / float(TILE_SIZE)))
	for column: int in range(columns):
		for row: int in range(rows):
			var tile_coords: Vector2i = _pink_stone_tile(column, row, columns, rows)
			tile_layer.set_cell(Vector2i(column, row), 0, tile_coords)
	tile_layer.position = Vector2(-float(columns * TILE_SIZE) * 0.5, -float(rows * TILE_SIZE) * 0.5)
	return tile_layer


static func _create_tileset() -> TileSet:
	var tileset: TileSet = TileSet.new()
	tileset.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	var atlas: TileSetAtlasSource = TileSetAtlasSource.new()
	atlas.texture = RAPH_TILESET_TEXTURE
	atlas.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	for y: int in range(6):
		for x: int in range(6):
			atlas.create_tile(Vector2i(x, y))
	for icon: Vector2i in [Vector2i(6, 4), Vector2i(7, 4), Vector2i(6, 5), Vector2i(7, 5)]:
		atlas.create_tile(icon)
	for heart_origin: Vector2i in [Vector2i(0, 6), Vector2i(2, 6), Vector2i(4, 6), Vector2i(6, 6)]:
		atlas.create_tile(heart_origin, Vector2i(2, 2))
	tileset.add_source(atlas)
	return tileset


static func heart_tile_for_ability(kind: String) -> Vector2i:
	match kind:
		"normal":
			return Vector2i(0, 6)
		"golden":
			return Vector2i(2, 6)
		"spring":
			return Vector2i(4, 6)
		"moving":
			return Vector2i(6, 6)
		"crumble":
			return Vector2i(6, 5)
		"breaking":
			return Vector2i(7, 4)
		"spike":
			return Vector2i(7, 5)
		_:
			return Vector2i(0, 6)


static func small_heart_tile_for_ability(kind: String) -> Vector2i:
	match kind:
		"normal":
			return Vector2i(6, 4)
		"golden":
			return Vector2i(6, 5)
		"spring":
			return Vector2i(7, 4)
		"moving":
			return Vector2i(6, 4)
		"crumble":
			return Vector2i(7, 5)
		"breaking":
			return Vector2i(7, 4)
		"spike":
			return Vector2i(7, 5)
		_:
			return Vector2i(6, 4)


static func _pink_stone_tile(column: int, row: int, columns: int, rows: int) -> Vector2i:
	if rows >= 2 and columns >= 3:
		if row == 0:
			return Vector2i(5 if column == 0 else (7 if column == columns - 1 else 6), 0)
		return Vector2i(0 if column == 0 else (2 if column == columns - 1 else 1), 1)
	var source_column: int = 0 if column == 0 else (2 if column == columns - 1 else 1)
	return Vector2i(source_column, 0 if row == 0 else 1)
