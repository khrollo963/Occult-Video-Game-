extends StaticBody2D

@onready var visual: ColorRect = $Visual
@onready var sprite: Sprite2D = $Sprite2D
@onready var spike: Area2D = $SpikeArea
@onready var jagged_cap: Sprite2D = $JaggedHazardCap

var platform_kind := "normal"
var move_dir := 1.0
var move_speed := 80.0
var patrol_center_x: float = 0.0
var _goal_light: PointLight2D
var ability_code: String = "normal"
var _breaking: bool = false
var _broken: bool = false


func setup(kind: String) -> void:
	add_to_group("raph_platforms")
	platform_kind = kind
	ability_code = kind
	if sprite != null:
		var existing_layer: Node = get_node_or_null("PinkStone")
		if existing_layer != null:
			existing_layer.free()
		var pink_layer: TileMapLayer = RaphEnvironment.create_platform_layer(self, 96.0, 32.0, "PinkStone")
		pink_layer.position.y = -16.0
		visual.visible = false
		sprite.visible = false
		_apply_ability_heart(pink_layer)
		_tint_platform_tiles(pink_layer, kind)
	patrol_center_x = position.x
	if spike:
		spike.monitoring = kind == "spike"
	if jagged_cap:
		jagged_cap.visible = kind == "spike"
	if kind == "golden":
		add_to_group("raph_golden_platform")
	elif kind == "spring":
		add_to_group("raph_spring_platform")
	elif kind == "breaking":
		add_to_group("raph_breaking_platform")
	match kind:
		"spring":
			visual.color = Color(0.25, 0.85, 0.6, 1.0)
		"spike":
			if sprite == null:
				visual.color = Color(0.7, 0.2, 0.2, 1.0)
			if jagged_cap:
				jagged_cap.position.y = -25.0
				jagged_cap.scale = Vector2(0.6, 0.48)
		"crumble":
			if sprite == null:
				visual.color = Color(0.45, 0.3, 0.12, 1.0)
		"breaking":
			visual.color = Color(0.78, 0.42, 0.16, 1.0)
			_add_breaking_cracks()
		"moving":
			if sprite == null:
				visual.color = Color(0.35, 0.55, 0.85, 1.0)
			move_dir = 1.0 if randf() > 0.5 else -1.0
		"golden":
			if sprite == null:
				visual.color = Color(1.0, 0.85, 0.2, 1.0)
			_add_glow_light(Color(1.0, 0.9, 0.45, 1.0), 0.7)
		_:
			if sprite == null:
				visual.color = Color(0.55, 0.35, 0.15, 1.0)


func _tint_platform_tiles(tile_layer: TileMapLayer, kind: String) -> void:
	match kind:
		"breaking":
			tile_layer.modulate = Color(1.15, 0.62, 0.22, 1.0)
		"spike":
			tile_layer.modulate = Color(1.0, 0.48, 0.48, 1.0)
		"crumble":
			tile_layer.modulate = Color(0.78, 0.62, 0.42, 1.0)
		"spring":
			tile_layer.modulate = Color(0.62, 1.0, 0.78, 1.0)
		"golden":
			tile_layer.modulate = Color(1.0, 0.92, 0.45, 1.0)
		"moving":
			tile_layer.modulate = Color(0.62, 0.78, 1.0, 1.0)
		_:
			tile_layer.modulate = Color.WHITE


func _add_breaking_cracks() -> void:
	if get_node_or_null("BreakingCracks") != null:
		return
	var cracks: Node2D = Node2D.new()
	cracks.name = "BreakingCracks"
	cracks.z_index = 4
	add_child(cracks)
	var seam_a: Line2D = Line2D.new()
	seam_a.width = 2.0
	seam_a.default_color = Color(0.28, 0.12, 0.05, 0.95)
	seam_a.points = PackedVector2Array([Vector2(-34, -6), Vector2(-12, 2), Vector2(6, -4), Vector2(28, 5)])
	cracks.add_child(seam_a)
	var seam_b: Line2D = Line2D.new()
	seam_b.width = 1.6
	seam_b.default_color = Color(0.96, 0.78, 0.32, 0.9)
	seam_b.points = PackedVector2Array([Vector2(-20, 6), Vector2(-4, -7), Vector2(18, 3)])
	cracks.add_child(seam_b)


func on_player_landed(_player: Node) -> void:
	if platform_kind == "breaking":
		_begin_break()
	elif platform_kind == "crumble":
		_begin_crumble()


func _begin_break() -> void:
	if _breaking or _broken:
		return
	_breaking = true
	var cracks: Node2D = get_node_or_null("BreakingCracks") as Node2D
	if cracks != null:
		cracks.modulate = Color(1.2, 0.85, 0.4, 1.0)
	await get_tree().create_timer(0.28).timeout
	if not is_instance_valid(self):
		return
	_broken = true
	collision_layer = 0
	collision_mask = 0
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.18)
	tween.parallel().tween_property(self, "position:y", position.y + 36.0, 0.18)
	await tween.finished
	queue_free()


func _begin_crumble() -> void:
	if _breaking or _broken:
		return
	_breaking = true
	await get_tree().create_timer(0.35).timeout
	if is_instance_valid(self):
		queue_free()


func _apply_ability_heart(tile_layer: TileMapLayer) -> void:
	var atlas: TileSetAtlasSource = tile_layer.tile_set.get_source(tile_layer.tile_set.get_source_id(0)) as TileSetAtlasSource
	var heart_coords: Vector2i = RaphEnvironment.heart_tile_for_ability(platform_kind)
	var top_left: Vector2i = Vector2i(0, 0)
	if not atlas.has_tile(heart_coords):
		atlas.create_tile(heart_coords, Vector2i(2, 2))
	tile_layer.set_cell(top_left, 0, heart_coords)
	tile_layer.set_cell(top_left + Vector2i(1, 0), 0, heart_coords + Vector2i(1, 0))
	tile_layer.set_cell(top_left + Vector2i(0, 1), 0, heart_coords + Vector2i(0, 1))
	tile_layer.set_cell(top_left + Vector2i(1, 1), 0, heart_coords + Vector2i(1, 1))
	var heart_icon: Vector2i = RaphEnvironment.small_heart_tile_for_ability(platform_kind)
	if atlas.has_tile(heart_icon):
		for column: int in range(6):
			var icon_tile: TileMapLayer = TileMapLayer.new()
			icon_tile.name = "AbilityIcon_%d" % column
			icon_tile.tile_set = tile_layer.tile_set
			tile_layer.add_child(icon_tile)
			icon_tile.set_cell(Vector2i(0, 0), 0, heart_icon)
			icon_tile.position = Vector2(8.0 + float(column) * 16.0, 0.0)
			icon_tile.z_index = 2


func _add_glow_light(color: Color, energy: float) -> void:
	if OS.has_feature("web"):
		return
	if not get_node("/root/SettingsManager").visual_effects_enabled:
		return
	if _goal_light != null:
		return
	_goal_light = PointLight2D.new()
	_goal_light.color = color
	_goal_light.energy = energy
	_goal_light.texture_scale = 0.45
	_goal_light.shadow_enabled = false
	add_child(_goal_light)


func _physics_process(delta: float) -> void:
	if platform_kind == "moving":
		position.x += move_dir * move_speed * delta
		if absf(position.x - patrol_center_x) >= 75.0:
			move_dir *= -1.0


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		on_player_landed(body)


func _on_spike_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1)
