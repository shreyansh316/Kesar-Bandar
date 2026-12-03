extends CharacterBody3D

@export var walk_speed: float = 4.6
@export var sprint_speed: float = 7.6
@export var acceleration: float = 22.0
@export var deceleration: float = 26.0
@export var air_control: float = 0.45
@export var turn_speed: float = 12.0
@export var jump_velocity: float = 6.2
@export var gravity_scale: float = 1.6

@onready var visual_root: Node3D = $VisualRoot

var _touch_move: Vector2 = Vector2.ZERO
var _is_sprinting: bool = false
var _jump_queued: bool = false
var _camera_yaw: float = 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity") as float


func set_move_input(direction: Vector2) -> void:
	_touch_move = direction


func set_sprint(active: bool) -> void:
	_is_sprinting = active


func request_jump() -> void:
	_jump_queued = true


func set_camera_yaw(yaw: float) -> void:
	_camera_yaw = yaw


func trigger_action() -> void:
	_pulse_visual(1.08)


func trigger_attack() -> void:
	_pulse_visual(1.16)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * gravity_scale * delta
	elif _jump_queued:
		velocity.y = jump_velocity
	_jump_queued = false

	var move_2d: Vector2 = _get_combined_move_input()
	var sprinting: bool = _is_sprinting or Input.is_key_pressed(KEY_SHIFT)
	var target_speed: float = sprint_speed if sprinting else walk_speed

	var move_dir: Vector3 = Vector3.ZERO
	if move_2d.length_squared() > 0.001:
		var local_dir: Vector3 = Vector3(move_2d.x, 0.0, move_2d.y)
		move_dir = local_dir.rotated(Vector3.UP, _camera_yaw).normalized()

	var control_factor: float = 1.0 if is_on_floor() else air_control
	var target_vx: float = move_dir.x * target_speed * move_2d.length()
	var target_vz: float = move_dir.z * target_speed * move_2d.length()
	var rate: float = (acceleration if move_dir != Vector3.ZERO else deceleration) * control_factor

	velocity.x = move_toward(velocity.x, target_vx, rate * delta)
	velocity.z = move_toward(velocity.z, target_vz, rate * delta)

	if move_dir.length_squared() > 0.01:
		var target_yaw: float = atan2(-move_dir.x, -move_dir.z)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))

	move_and_slide()


func _get_combined_move_input() -> Vector2:
	if _touch_move.length_squared() > 0.0001:
		return _touch_move.limit_length(1.0)

	var kb: Vector2 = Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		kb.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		kb.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		kb.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		kb.y += 1.0
	if Input.is_key_pressed(KEY_SPACE) and is_on_floor():
		_jump_queued = true
	return kb.limit_length(1.0)


func _pulse_visual(scale_peak: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(visual_root, "scale", Vector3.ONE * scale_peak, 0.08)
	tween.tween_property(visual_root, "scale", Vector3.ONE, 0.12)
