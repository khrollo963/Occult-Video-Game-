extends ParallaxBackground

class_name ParallaxSetup

@export var layer_colors: Array[Color] = [
	Color(0.08, 0.05, 0.18, 0.9),
	Color(0.15, 0.08, 0.28, 0.75),
	Color(0.25, 0.12, 0.35, 0.55),
]
@export var scroll_speeds: Array[float] = [0.15, 0.35, 0.6]
@export var cloud_sky_mode: String = "none"

const SKY_CLOUDS_SCRIPT: Script = preload("res://scenes/shared/sky_clouds.gd")


static func create(colors: Array[Color], speeds: Array[float] = []) -> ParallaxSetup:
	var bg := ParallaxSetup.new()
	bg.layer_colors = colors
	if not speeds.is_empty():
		bg.scroll_speeds = speeds
	return bg


func _ready() -> void:
	var settings: Node = get_node("/root/SettingsManager")
	if settings.parallax_enabled:
		_build_layers()
	else:
		_build_cloud_layer()


func _build_cloud_layer() -> void:
	if cloud_sky_mode == "none":
		return
	for child: Node in get_children():
		if child is SkyClouds:
			return
	var clouds: SkyClouds = SKY_CLOUDS_SCRIPT.new() as SkyClouds
	clouds.setup(cloud_sky_mode)
	clouds.z_index = 100
	add_child(clouds)
	move_child(clouds, get_child_count() - 1)


func _build_layers() -> void:
	var layer_count: int = mini(2 if OS.has_feature("web") else 3, layer_colors.size())
	for child: Node in get_children():
		if child is ParallaxLayer:
			remove_child(child)
			child.queue_free()
	for i in layer_count:
		var parallax_layer: ParallaxLayer = ParallaxLayer.new()
		var sprite: ColorRect = ColorRect.new()
		sprite.color = layer_colors[i]
		sprite.custom_minimum_size = Vector2(1400, 900)
		sprite.size = Vector2(1400, 900)
		sprite.position = Vector2(-100, -200 + i * 40)
		parallax_layer.add_child(sprite)
		parallax_layer.motion_scale = Vector2(scroll_speeds[mini(i, scroll_speeds.size() - 1)], 0.2)
		parallax_layer.z_index = -100
		add_child(parallax_layer)
	_build_cloud_layer()
