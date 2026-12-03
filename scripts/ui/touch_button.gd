class_name KesarTouchButton
extends Control

signal pressed
signal released

@export var label_text: String = "ACT"
@export var font_size: int = 20
@export var base_color: Color = Color(0.12, 0.14, 0.2, 0.55)
@export var pressed_color: Color = Color(0.95, 0.55, 0.12, 0.88)
@export var border_color: Color = Color(0.95, 0.85, 0.65, 0.65)

var _touch_index: int = -1
var _is_pressed: bool = false


func is_button_pressed() -> bool:
	return _is_pressed


func reset_touch() -> void:
	_touch_index = -1
	if _is_pressed:
		_is_pressed = false
		released.emit()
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
			if _touch_index == -1 and _is_point_inside_circle(touch_event.position):
				_touch_index = touch_event.index
				_is_pressed = true
				pressed.emit()
				queue_redraw()
				get_viewport().set_input_as_handled()
		elif touch_event.index == _touch_index:
			reset_touch()
			get_viewport().set_input_as_handled()


func _is_point_inside_circle(screen_pos: Vector2) -> bool:
	var center: Vector2 = global_position + size * 0.5
	var radius: float = minf(size.x, size.y) * 0.5
	return screen_pos.distance_to(center) <= radius


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y) * 0.5 - 2.0
	var fill: Color = pressed_color if _is_pressed else base_color
	draw_circle(center, radius, fill)
	draw_arc(center, radius, 0.0, TAU, 40, border_color, 3.0, true)

	var font: Font = ThemeDB.fallback_font
	var text_size: Vector2 = font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var text_pos: Vector2 = center - Vector2(text_size.x * 0.5, -font.get_ascent(font_size) * 0.35)
	draw_string(font, text_pos, label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)
