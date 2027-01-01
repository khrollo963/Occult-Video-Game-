class_name MobileControls
extends CanvasLayer

const BUTTON_RADIUS: float = 64.0
const EDGE_MARGIN: float = 26.0
const BUTTON_GAP: float = 14.0
const BUTTON_FONT_SIZE: int = 24

var _buttons: Array[TouchScreenButton] = []
var _just_pressed_actions: Dictionary = {}
var profile: String = "default"
var _configured_actions: Array[String] = []
var _configured_labels: Array[String] = []


func _ready() -> void:
	layer = 20
	visible = true
	get_viewport().size_changed.connect(_layout_controls)
	set_profile(profile)


func set_profile(profile_name: String) -> void:
	profile = profile_name.to_lower()
	match profile:
		"raph", "raphael":
			_configured_actions = ["move_left", "move_right"]
			_configured_labels = ["◀", "▶"]
		"gabe", "gabriel":
			_configured_actions = ["move_left", "move_right", "jump", "attack"]
			_configured_labels = ["◀", "▶", "JUMP", "ATTACK"]
		"mike", "michael":
			_configured_actions = ["move_left", "move_right", "move_up", "move_down", "jump", "attack", "projectile"]
			_configured_labels = ["◀", "▶", "▲", "▼", "JUMP", "ATTACK", "SHIFT"]
		"yuri", "uriel":
			_configured_actions = ["move_up", "move_down", "jump", "duck", "attack"]
			_configured_labels = ["▲", "▼", "JUMP", "DUCK", "CHARGE"]
		_:
			_configured_actions = ["move_left", "move_right", "jump", "duck", "attack"]
			_configured_labels = ["◀", "▶", "JUMP", "DUCK", "ATTACK"]
	_rebuild_controls()


func _rebuild_controls() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.queue_free()
	_buttons.clear()
	_just_pressed_actions.clear()
	for index: int in _configured_actions.size():
		var action_name: String = _configured_actions[index]
		_add_action_button(action_name, _configured_labels[index], _button_color(action_name))
	if is_inside_tree():
		_layout_controls()


func _button_color(action_name: String) -> Color:
	match action_name:
		"move_left", "move_right", "move_up", "move_down":
			return Color(0.24, 0.46, 0.72, 0.88)
		"jump":
			return Color(0.18, 0.7, 0.38, 0.9)
		"attack", "projectile":
			return Color(0.78, 0.22, 0.2, 0.9)
		"duck":
			return Color(0.9, 0.52, 0.12, 0.9)
		"projectile":
			return Color(0.98, 0.58, 0.12, 0.94)
	return Color(0.45, 0.34, 0.72, 0.9)


func _add_action_button(action_name: String, caption: String, color: Color) -> void:
	var button: TouchScreenButton = TouchScreenButton.new()
	button.name = "Touch_%s" % action_name
	button.action = action_name
	button.passby_press = true
	button.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = BUTTON_RADIUS
	button.shape = circle
	button.pressed.connect(_on_touch_pressed.bind(action_name))
	add_child(button)
	_buttons.append(button)
	var face: Polygon2D = Polygon2D.new()
	face.name = "Face_%s" % action_name
	face.polygon = _make_circle(BUTTON_RADIUS)
	face.color = color
	face.z_index = 1
	add_child(face)
	var label: Label = Label.new()
	label.name = "Label_%s" % action_name
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size = Vector2(BUTTON_RADIUS * 2.0, 40.0)
	label.add_theme_font_size_override("font_size", BUTTON_FONT_SIZE if caption.length() < 5 else 18)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_index = 2
	add_child(label)


func _make_circle(radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in 32:
		var angle: float = TAU * float(index) / 32.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points


func _layout_controls() -> void:
	if _buttons.is_empty():
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var radius: float = minf(BUTTON_RADIUS, minf(viewport_size.x * 0.09, viewport_size.y * 0.12))
	var margin: float = minf(EDGE_MARGIN, minf(viewport_size.x, viewport_size.y) * 0.05)
	var left_center: Vector2 = Vector2(margin + radius, viewport_size.y - margin - radius)
	var right_center: Vector2 = Vector2(viewport_size.x - margin - radius, viewport_size.y - margin - radius)
	var centers: Dictionary = {}
	if profile in ["raph", "raphael"]:
		centers = {"move_left": left_center + Vector2(-radius * 0.55, 0), "move_right": left_center + Vector2(radius * 0.95, 0)}
	elif profile in ["yuri", "uriel"]:
		var lane_stack: Vector2 = Vector2(margin + radius, viewport_size.y - margin - radius * 2.2)
		var action_center: Vector2 = Vector2(viewport_size.x - margin - radius * 2.4, viewport_size.y - margin - radius * 1.7)
		centers = {"move_up": lane_stack + Vector2(0, -radius * 1.2), "move_down": lane_stack + Vector2(0, radius * 1.2), "jump": action_center + Vector2(-radius * 1.15, radius * 0.35), "duck": action_center + Vector2(radius * 1.15, radius * 0.95), "attack": action_center + Vector2(radius * 1.15, -radius * 0.85)}
	elif profile in ["gabe", "gabriel"]:
		var action_center: Vector2 = Vector2(viewport_size.x - margin - radius * 2.0, viewport_size.y - margin - radius)
		centers = {"move_left": left_center + Vector2(-radius * 0.55, 0), "move_right": left_center + Vector2(radius * 0.95, 0), "jump": action_center + Vector2(-radius * 1.17, 0), "attack": action_center + Vector2(radius * 1.17, 0)}
	elif profile in ["mike", "michael"]:
		var dpad_center: Vector2 = Vector2(margin + radius * 1.55, viewport_size.y - margin - radius * 1.55)
		var action_center: Vector2 = Vector2(viewport_size.x - margin - radius * 2.0, viewport_size.y - margin - radius * 1.7)
		centers = {
			"move_up": dpad_center + Vector2(0, -radius * 1.12),
			"move_down": dpad_center + Vector2(0, radius * 1.12),
			"move_left": dpad_center + Vector2(-radius * 1.12, 0),
			"move_right": dpad_center + Vector2(radius * 1.12, 0),
			"jump": action_center + Vector2(-radius * 1.2, radius * 0.72),
			"attack": action_center + Vector2(radius * 1.2, radius * 0.72),
			"projectile": action_center + Vector2(0, -radius * 1.05),
		}
	else:
		centers = {"move_left": left_center + Vector2(-radius * 0.55, 0), "move_right": left_center + Vector2(radius * 0.95, 0), "jump": right_center + Vector2(-radius * 0.8, 0), "attack": right_center + Vector2(radius * 0.05, -radius * 0.9), "projectile": right_center + Vector2(-radius * 0.1, -radius * 1.9), "duck": right_center + Vector2(radius * 0.05, 0)}
	for button: TouchScreenButton in _buttons:
		var center: Vector2 = centers.get(button.action, right_center)
		button.position = center
		var shape: CircleShape2D = button.shape as CircleShape2D
		shape.radius = radius * 0.76 if button.action in ["move_left", "move_right", "move_up", "move_down"] else radius
		var face: Polygon2D = get_node("Face_%s" % button.action) as Polygon2D
		face.position = center
		face.polygon = _make_circle(shape.radius)
		var label: Label = get_node("Label_%s" % button.action) as Label
		label.position = center - Vector2(radius, 20.0)
		label.size = Vector2(radius * 2.0, 40.0)


func _process(_delta: float) -> void:
	for action_name: String in _just_pressed_actions.keys():
		_just_pressed_actions[action_name] = false


func _on_touch_pressed(action_name: String) -> void:
	_just_pressed_actions[action_name] = true


func is_action_pressed(action_name: String) -> bool:
	for button: TouchScreenButton in _buttons:
		if button.action == action_name and button.is_pressed():
			return true
	return false


func is_action_just_pressed(action_name: String) -> bool:
	var pressed: bool = bool(_just_pressed_actions.get(action_name, false))
	_just_pressed_actions[action_name] = false
	return pressed


func get_control_actions() -> PackedStringArray:
	var actions: PackedStringArray = PackedStringArray()
	for button: TouchScreenButton in _buttons:
		actions.append(button.action)
	return actions
