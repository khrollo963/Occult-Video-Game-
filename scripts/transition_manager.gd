extends CanvasLayer

var _overlay: ColorRect
var _busy := false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_overlay = ColorRect.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.color = Color(0.05, 0.02, 0.12, 0.0)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay)


func change_scene(path: String, fade_duration: float = 0.35) -> void:
	if _busy:
		return
	if not ResourceLoader.exists(path):
		push_error("Scene transition target does not exist: %s" % path)
		return
	_busy = true
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var duration: float = maxf(fade_duration, 0.0)
	if duration == 0.0:
		_overlay.color.a = 1.0
	else:
		var fade_out: Tween = create_tween()
		fade_out.tween_property(_overlay, "color:a", 1.0, duration * 0.5)
		await fade_out.finished
	var change_error: Error = get_tree().change_scene_to_file(path)
	if change_error != OK:
		push_error("Could not change scene to '%s' (error %d)." % [path, change_error])
		await _fade_back_in(duration)
		return
	await get_tree().process_frame
	await _fade_back_in(duration)
	get_tree().paused = false


func _fade_back_in(duration: float) -> void:
	if duration == 0.0:
		_overlay.color.a = 0.0
		_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_busy = false
		return
	var fade_in: Tween = create_tween()
	fade_in.tween_property(_overlay, "color:a", 0.0, duration * 0.5)
	await fade_in.finished
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
