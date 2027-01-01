extends Area2D

## Solar boost pad. Launches Mike upward so the stairway can clear a tall rise.

var boost_force := -880.0
var _cooldown := 0.0


func setup(spec: Dictionary) -> void:
	boost_force = float(spec.get("force", -880.0))
	global_position = spec.get("at", Vector2.ZERO) as Vector2
	_build()


func _ready() -> void:
	add_to_group("mike_boost_pads")
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	z_index = 4
	if get_child_count() == 0:
		_build()
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)


func _build() -> void:
	for child: Node in get_children():
		child.queue_free()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(54.0, 18.0)
	collision.shape = shape
	collision.position = Vector2(0.0, -8.0)
	add_child(collision)
	var pad := ColorRect.new()
	pad.name = "BoostPad"
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.position = Vector2(-27.0, -14.0)
	pad.size = Vector2(54.0, 14.0)
	pad.color = Color(1.0, 0.86, 0.22, 0.96)
	add_child(pad)
	var glow := ColorRect.new()
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.position = Vector2(-18.0, -28.0)
	glow.size = Vector2(36.0, 12.0)
	glow.color = Color(1.0, 0.96, 0.55, 0.72)
	add_child(glow)
	var arrow := Polygon2D.new()
	arrow.polygon = PackedVector2Array([Vector2(0, -42), Vector2(-10, -26), Vector2(10, -26)])
	arrow.color = Color(1.0, 0.94, 0.42, 0.95)
	add_child(arrow)


func _on_body_entered(body: Node2D) -> void:
	if _cooldown > 0.0 or body == null or not body.is_in_group("mike_player"):
		return
	if body.has_method("apply_boost"):
		body.apply_boost(boost_force)
		_cooldown = 0.38
		var audio_manager: Node = get_node_or_null("/root/AudioManager")
		if audio_manager != null:
			audio_manager.play_sfx("jump")
