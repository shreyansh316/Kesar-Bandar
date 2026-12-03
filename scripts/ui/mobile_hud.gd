extends CanvasLayer

const KesarJoystick = preload("res://scripts/ui/virtual_joystick.gd")
const KesarTouchButton = preload("res://scripts/ui/touch_button.gd")

signal move_input_changed(direction: Vector2)
signal look_dragged(delta: Vector2)
signal jump_pressed
signal sprint_changed(active: bool)
signal action_pressed
signal attack_pressed

@export var look_zone_start_ratio: float = 0.38
@export var perf_update_interval: float = 0.25

@onready var joystick: KesarJoystick = $VirtualJoystick
@onready var jump_button: KesarTouchButton = $Buttons/JumpButton
@onready var sprint_button: KesarTouchButton = $Buttons/SprintButton
@onready var action_button: KesarTouchButton = $Buttons/ActionButton
@onready var attack_button: KesarTouchButton = $Buttons/AttackButton
@onready var perf_label: Label = $PerfLabel
@onready var feedback_label: Label = $FeedbackLabel

var _look_touch_index: int = -1
var _perf_timer: float = 0.0
var _feedback_timer: float = 0.0


func _ready() -> void:
	joystick.direction_changed.connect(_on_joystick_direction_changed)
	jump_button.pressed.connect(_on_jump_pressed)
	sprint_button.pressed.connect(_on_sprint_pressed)
	sprint_button.released.connect(_on_sprint_released)
	action_button.pressed.connect(_on_action_pressed)
	attack_button.pressed.connect(_on_attack_pressed)

	perf_label.visible = OS.is_debug_build()
	feedback_label.text = ""


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_EXIT_TREE:
		_look_touch_index = -1


func _process(delta: float) -> void:
	if perf_label.visible:
		_perf_timer += delta
		if _perf_timer >= perf_update_interval:
			_perf_timer = 0.0
			var fps: float = Engine.get_frames_per_second()
			var frame_ms: float = (1000.0 / fps) if fps > 0.0 else 0.0
			perf_label.text = "FPS: %d | Frame: %.1f ms" % [int(fps), frame_ms]

	if _feedback_timer > 0.0:
		_feedback_timer -= delta
		if _feedback_timer <= 0.0:
			feedback_label.text = ""


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event
		if touch_event.pressed:
			var min_x: float = get_viewport().get_visible_rect().size.x * look_zone_start_ratio
			if _look_touch_index == -1 and touch_event.position.x >= min_x:
				_look_touch_index = touch_event.index
				get_viewport().set_input_as_handled()
		elif touch_event.index == _look_touch_index:
			_look_touch_index = -1
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var drag_event: InputEventScreenDrag = event
		if drag_event.index == _look_touch_index:
			look_dragged.emit(drag_event.relative)
			get_viewport().set_input_as_handled()


func show_feedback(message: String) -> void:
	feedback_label.text = message
	_feedback_timer = 1.2


func _on_joystick_direction_changed(direction: Vector2) -> void:
	move_input_changed.emit(direction)


func _on_jump_pressed() -> void:
	jump_pressed.emit()
	show_feedback("JUMP")


func _on_sprint_pressed() -> void:
	sprint_changed.emit(true)


func _on_sprint_released() -> void:
	sprint_changed.emit(false)


func _on_action_pressed() -> void:
	action_pressed.emit()
	show_feedback("ACTION")


func _on_attack_pressed() -> void:
	attack_pressed.emit()
	show_feedback("ATTACK")
