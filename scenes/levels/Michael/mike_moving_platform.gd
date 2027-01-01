extends AnimatableBody2D

## Sky terrace that ferries Mike left-right or up-down.
## AnimatableBody2D keeps CharacterBody2D riders attached while the ledge moves.

var axis := Vector2.RIGHT
var distance := 70.0
var period := 3.4
var origin := Vector2.ZERO
var platform_size := Vector2(140, 20)
var _elapsed := 0.0


func setup(spec: Dictionary) -> void:
	add_to_group("mike_moving_platforms")
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = true
	z_index = 2
	platform_size = spec.get("size", Vector2(140, 20)) as Vector2
	origin = spec.get("at", Vector2.ZERO) as Vector2
	global_position = origin
	var axis_name: String = str(spec.get("axis", "horizontal"))
	axis = Vector2.DOWN if axis_name == "vertical" else Vector2.RIGHT
	distance = float(spec.get("distance", 70.0))
	period = float(spec.get("period", 3.4))
	_elapsed = float(spec.get("phase", 0.0))
	set_meta("role", "platform")
	set_meta("move_axis", axis_name)
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = platform_size
	collision.shape = shape
	add_child(collision)
	var visual := ColorRect.new()
	visual.name = "ColorRect"
	visual.position = -platform_size * 0.5
	visual.size = platform_size
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(visual)
	var lip := ColorRect.new()
	lip.name = "Lip"
	lip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lip.position = visual.position
	lip.size = Vector2(platform_size.x, 5)
	add_child(lip)


func _physics_process(delta: float) -> void:
	_elapsed += delta
	var wave: float = sin(_elapsed * TAU / maxf(period, 0.2))
	global_position = origin + axis * distance * wave
