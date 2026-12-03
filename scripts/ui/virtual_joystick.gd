class_name KesarJoystick
extends Control

signal direction_changed(direction: Vector2)

@export var max_radius: float = 88.0
@export var dead_zone: float = 0.15
@export var knob_radius: float = 34.0
@export var base_color: Color = Color(0.1, 0.12, 0.18, 0.45)
@export var ring_color: Color = Color(0.95, 0.85, 0.65, 0.55)
@export var knob_color: Color = Color(0.95, 0.55, 0.12, 0.88)

var _touch_index: int = -1
var _knob_offset: Vector2 = Vector2.ZERO
var _output: Vector2 = Vector2.ZERO


func get_output() -> Vector2:
	return _output


func reset_touch() -> void:
	_touch_index = -1
	_knob_offset = Vector2.ZERO
	if _output != Vector2.ZERO:
		_output = Vector2.ZERO
		direction_changed.emit(_output)
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_EXIT_TREE:
		reset_touch()
	elif what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		reset_touch()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return

	if event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event
		if touch_event.pressed:
			if _touch_index == -1 and get_global_rect().has_point(touch_event.position):
				_touch_index = touch_event.index
				_update_from_screen_pos(touch_event.position)
				get_viewport().set_input_as_handled()
		elif touch_event.index == _touch_index:
			reset_touch()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag_event: InputEventScreenDrag = event
		if drag_event.index == _touch_index:
			_update_from_screen_pos(drag_event.position)
			get_viewport().set_input_as_handled()


func _update_from_screen_pos(screen_pos: Vector2) -> void:
	var center: Vector2 = global_position + size * 0.5
	var delta: Vector2 = screen_pos - center
	var dist: float = delta.length()
	if dist > max_radius:
		delta = delta.normalized() * max_radius
	_knob_offset = delta

	var normalized_mag: float = clampf(dist / max_radius, 0.0, 1.0)
	var new_output: Vector2 = Vector2.ZERO
	if normalized_mag > dead_zone:
		var rescaled: float = (normalized_mag - dead_zone) / (1.0 - dead_zone)
		new_output = delta.normalized() * clampf(rescaled, 0.0, 1.0)

	if new_output != _output:
		_output = new_output
		direction_changed.emit(_output)
	queue_redraw()


func _draw() -> void:
	var center: Vector2 = size * 0.5
	draw_circle(center, max_radius, base_color)
	draw_arc(center, max_radius, 0.0, TAU, 48, ring_color, 3.0, true)
	draw_arc(center, max_radius * dead_zone, 0.0, TAU, 32, Color(ring_color.r, ring_color.g, ring_color.b, 0.25), 1.5, true)
	draw_circle(center + _knob_offset, knob_radius, knob_color)
