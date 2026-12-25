class_name MobileControls
extends CanvasLayer

const BUTTON_RADIUS := 72.0
const EDGE_MARGIN := 42.0
const BUTTON_FONT_SIZE := 26

var _buttons: Array[TouchScreenButton] = []
var _labels: Array[Label] = []
var _layout_viewport_size: Vector2 = Vector2.ZERO
var _just_pressed_actions: Dictionary = {}


func _ready() -> void:
	layer = 20
	visible = true
	_build_controls()
	get_viewport().size_changed.connect(_layout_controls)
	_layout_controls()


func _build_controls() -> void:
	_add_action_button("move_left", "◀", Vector2.ZERO, Color(0.18, 0.5, 0.82, 0.78))
	_add_action_button("move_right", "▶", Vector2.ZERO, Color(0.18, 0.5, 0.82, 0.78))
	_add_action_button("jump", "JUMP", Vector2.ZERO, Color(0.2, 0.72, 0.38, 0.85))
	_add_action_button("duck", "DUCK", Vector2.ZERO, Color(0.9, 0.52, 0.12, 0.85))
	_add_action_button("attack", "ATK", Vector2.ZERO, Color(0.78, 0.22, 0.25, 0.85))
	_add_action_button("lane_left", "LANE ◀", Vector2.ZERO, Color(0.62, 0.38, 0.16, 0.88))
	_add_action_button("lane_right", "LANE ▶", Vector2.ZERO, Color(0.62, 0.38, 0.16, 0.88))


func _add_action_button(action_name: String, caption: String, button_position: Vector2, color: Color) -> void:
	var button: TouchScreenButton = TouchScreenButton.new()
	button.name = "Touch_%s" % action_name
	button.action = action_name
	button.passby_press = true
	button.position = button_position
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
	face.position = button_position
	add_child(face)

	var label: Label = Label.new()
	label.name = "Label_%s" % action_name
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = button_position - Vector2(BUTTON_RADIUS, 18.0)
	label.size = Vector2(BUTTON_RADIUS * 2.0, 36.0)
	label.add_theme_font_size_override("font_size", BUTTON_FONT_SIZE if caption.length() <= 4 else 22)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	_labels.append(label)
	face.set_meta("touch_button", button)
	label.set_meta("touch_button", button)


func _make_circle(radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for index: int in 32:
		var angle: float = TAU * float(index) / 32.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points


func _layout_controls() -> void:
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	_layout_viewport_size = viewport_size
	var radius: float = minf(BUTTON_RADIUS, minf(viewport_size.x * 0.11, viewport_size.y * 0.12))
	var margin: float = minf(EDGE_MARGIN, minf(viewport_size.x, viewport_size.y) * 0.06)
	var left_center: Vector2 = Vector2(margin + radius, viewport_size.y - margin - radius)
	var jump_center: Vector2 = Vector2(viewport_size.x - margin - radius * 3.3, viewport_size.y - margin - radius * 0.95)
	var duck_center: Vector2 = Vector2(viewport_size.x - margin - radius * 0.95, viewport_size.y - margin - radius * 0.95)
	var attack_center: Vector2 = Vector2(viewport_size.x - margin - radius * 1.9, viewport_size.y - margin - radius * 2.9)
	var positions: Array[Vector2] = [
		left_center + Vector2(-radius * 1.05, 0.0),
		left_center + Vector2(radius * 1.05, 0.0),
		jump_center,
		duck_center,
		attack_center,
		Vector2(margin + radius, viewport_size.y - margin - radius * 3.0),
		Vector2(margin + radius * 3.0, viewport_size.y - margin - radius * 3.0),
	]
	for index: int in _buttons.size():
		var center: Vector2 = positions[index]
		var is_direction: bool = index < 2 or index >= 5
		var button_radius: float = radius * (0.82 if is_direction else 1.0)
		_buttons[index].shape.radius = button_radius
		_buttons[index].position = center
		var face: Polygon2D = get_node("Face_%s" % _buttons[index].action)
		face.position = center
		face.scale = Vector2.ONE if not is_direction else Vector2(0.82, 0.82)
		face.polygon = _make_circle(button_radius)
		var label: Label = get_node("Label_%s" % _buttons[index].action)
		label.position = center - Vector2(button_radius, 22.0)
		label.size = Vector2(button_radius * 2.0, 44.0)
		label.z_index = 2
		face.z_index = 1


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
