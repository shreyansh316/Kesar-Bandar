extends CanvasLayer

const KesarJoystick = preload("res://scripts/ui/virtual_joystick.gd")
const KesarTouchButton = preload("res://scripts/ui/touch_button.gd")

signal move_input_changed(direction: Vector2)
signal look_dragged(delta: Vector2)
signal jump_pressed
signal sprint_changed(active: bool)
signal action_pressed
signal attack_pressed
signal weapon_switch_pressed
signal exit_vehicle_pressed
signal horn_pressed
signal camera_toggle_pressed
signal menu_pressed
signal bug_note_pressed

@export var look_zone_start_ratio: float = 0.38
@export var perf_update_interval: float = 0.25

@onready var joystick: KesarJoystick = $VirtualJoystick
@onready var on_foot_buttons: Control = $Buttons
@onready var jump_button: KesarTouchButton = $Buttons/JumpButton
@onready var sprint_button: KesarTouchButton = $Buttons/SprintButton
@onready var action_button: KesarTouchButton = $Buttons/ActionButton
@onready var attack_button: KesarTouchButton = $Buttons/AttackButton
@onready var weapon_button: KesarTouchButton = $Buttons/WeaponButton

@onready var driving_controls: Control = $DrivingControls
@onready var steer_left_btn: KesarTouchButton = $DrivingControls/SteerLeftButton
@onready var steer_right_btn: KesarTouchButton = $DrivingControls/SteerRightButton
@onready var gas_btn: KesarTouchButton = $DrivingControls/GasButton
@onready var brake_btn: KesarTouchButton = $DrivingControls/BrakeButton
@onready var handbrake_btn: KesarTouchButton = $DrivingControls/HandbrakeButton
@onready var exit_btn: KesarTouchButton = $DrivingControls/ExitButton
@onready var horn_btn: KesarTouchButton = $DrivingControls/HornButton
@onready var cam_btn: KesarTouchButton = $DrivingControls/CamButton
@onready var menu_btn: KesarTouchButton = $MenuButton
@onready var bug_btn: KesarTouchButton = $BugButton

@onready var perf_label: Label = $PerfLabel
@onready var stats_label: Label = $StatsLabel
@onready var mission_label: Label = $MissionLabel
@onready var feedback_label: Label = $FeedbackLabel

var _look_touch_index: int = -1
var _perf_timer: float = 0.0
var _feedback_timer: float = 0.0
var _driving_mode: bool = false


func _ready() -> void:
	joystick.direction_changed.connect(_on_joystick_direction_changed)
	jump_button.pressed.connect(_on_jump_pressed)
	sprint_button.pressed.connect(_on_sprint_pressed)
	sprint_button.released.connect(_on_sprint_released)
	action_button.pressed.connect(_on_action_pressed)
	attack_button.pressed.connect(_on_attack_pressed)
	weapon_button.pressed.connect(func() -> void: weapon_switch_pressed.emit())

	exit_btn.pressed.connect(func() -> void: exit_vehicle_pressed.emit())
	horn_btn.pressed.connect(func() -> void: horn_pressed.emit())
	cam_btn.pressed.connect(func() -> void: camera_toggle_pressed.emit())
	menu_btn.pressed.connect(func() -> void: menu_pressed.emit())
	bug_btn.visible = OS.is_debug_build()
	bug_btn.pressed.connect(func() -> void: bug_note_pressed.emit())

	driving_controls.visible = false
	perf_label.visible = OS.is_debug_build()
	feedback_label.text = ""


func set_driving_mode(enabled: bool) -> void:
	_driving_mode = enabled
	_look_touch_index = -1
	joystick.visible = not enabled
	on_foot_buttons.visible = not enabled
	driving_controls.visible = enabled


func get_drive_steer() -> float:
	var steer: float = 0.0
	if steer_left_btn.is_button_pressed():
		steer -= 1.0
	if steer_right_btn.is_button_pressed():
		steer += 1.0
	return steer


func get_drive_throttle() -> float:
	return 1.0 if gas_btn.is_button_pressed() else 0.0


func get_drive_brake() -> float:
	return 1.0 if brake_btn.is_button_pressed() else 0.0


func get_drive_handbrake() -> bool:
	return handbrake_btn.is_button_pressed()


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


var _hp_text: String = "HP: 100/100"
var _wpn_text: String = "Fists"
var _money_text: String = "₹500"
var _wanted_text: String = ""


func update_health(current: float, max_val: float) -> void:
	_hp_text = "HP: %d/%d" % [int(current), int(max_val)]
	_refresh_stats_label()


func update_weapon(weapon_name: String, ammo: int, is_gun: bool) -> void:
	_wpn_text = "%s (%d)" % [weapon_name, ammo] if is_gun else weapon_name
	_refresh_stats_label()


func update_money(amount: int) -> void:
	_money_text = "₹%d" % amount
	_refresh_stats_label()


func update_wanted(level: int) -> void:
	_wanted_text = " | *".repeat(level) if level > 0 else ""
	_refresh_stats_label()


func _refresh_stats_label() -> void:
	stats_label.text = "%s | %s | %s%s" % [_hp_text, _wpn_text, _money_text, _wanted_text]


func update_mission_text(text: String) -> void:
	mission_label.text = text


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


func _on_attack_pressed() -> void:
	attack_pressed.emit()
	show_feedback("ATTACK")
