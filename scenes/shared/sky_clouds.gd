class_name SkyClouds
extends Node2D

const CLOUD_TEXTURES: Array[Texture2D] = [
	preload("res://assets/obstacles/Cloud-2.png"),
	preload("res://assets/obstacles/Cloud-5.png"),
	preload("res://assets/obstacles/Cloud-7.png"),
	preload("res://assets/obstacles/Cloud-10.png"),
	preload("res://assets/obstacles/Cloud-21.png"),
	preload("res://assets/obstacles/Cloud-23.png"),
	preload("res://assets/obstacles/Cloud-25.png"),
	preload("res://assets/obstacles/Cloud-27.png"),
	preload("res://assets/obstacles/Cloud-31.png"),
	preload("res://assets/obstacles/Cloud-43.png"),
]

var _sprites: Array[Sprite2D] = []
var _sky_mode: String = "day"
var _viewport_size: Vector2 = Vector2(1280.0, 720.0)
var _camera: Camera2D
var _camera_origin: Vector2 = Vector2.ZERO
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _cloud_shader: Shader = preload("res://scenes/shared/sky_clouds.gdshader")


func setup(sky_mode: String) -> void:
	_sky_mode = sky_mode
	name = "SkyClouds"
	z_index = 0
	var viewport: Viewport = get_viewport()
	_camera = viewport.get_camera_2d() if viewport != null else null
	_camera_origin = _camera.global_position if is_instance_valid(_camera) else Vector2.ZERO
	_rng.randomize()
	for index: int in range(18):
		var cloud: Sprite2D = Sprite2D.new()
		cloud.texture = CLOUD_TEXTURES[_rng.randi_range(0, CLOUD_TEXTURES.size() - 1)]
		cloud.region_enabled = true
		cloud.region_rect = Rect2(0.0, 0.0, float(cloud.texture.get_width()), float(cloud.texture.get_height()))
		cloud.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cloud.position = Vector2(_rng.randf_range(-80.0, 1360.0), _rng.randf_range(40.0, 640.0))
		cloud.material = null
		var base_scale: float = _rng.randf_range(1.0, 2.7)
		if cloud.texture == CLOUD_TEXTURES[0] or cloud.texture == CLOUD_TEXTURES[4]:
			base_scale *= 0.58
		cloud.scale = Vector2(base_scale, base_scale)
		var shader_material: ShaderMaterial = ShaderMaterial.new()
		shader_material.shader = _cloud_shader
		shader_material.set_shader_parameter("sky_tint", Color(0.55, 0.68, 0.88, 0.5) if sky_mode == "night" else Color(1.0, 1.0, 1.0, 0.88))
		shader_material.set_shader_parameter("night_mode", sky_mode == "night")
		cloud.material = shader_material
		cloud.self_modulate = Color(0.72, 0.83, 1.0, 0.65) if sky_mode == "night" else Color(1.0, 1.0, 1.0, 0.95)
		cloud.z_index = -index
		add_child(cloud)
		_sprites.append(cloud)


func _process(delta: float) -> void:
	for cloud: Sprite2D in _sprites:
		cloud.position.x -= delta * (8.0 + float(abs(cloud.z_index)) * 2.4)
		if cloud.position.x < -300.0:
			cloud.position.x = 1500.0 + _rng.randf_range(0.0, 400.0)
			cloud.position.y = _rng.randf_range(40.0, _viewport_size.y - 60.0)
