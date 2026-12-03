extends Node3D

@export var target_path: NodePath
@export var pivot_offset: Vector3 = Vector3(0.0, 1.45, 0.0)
@export var follow_smoothness: float = 14.0
@export var touch_sensitivity: float = 0.0055
@export var min_pitch_deg: float = -35.0
@export var max_pitch_deg: float = 60.0
@export var default_pitch_deg: float = -14.0

@onready var yaw_pivot: Node3D = $YawPivot
@onready var pitch_pivot: Node3D = $YawPivot/PitchPivot
@onready var spring_arm: SpringArm3D = $YawPivot/PitchPivot/SpringArm3D

var _target: Node3D
var _yaw: float = 0.0
var _pitch: float = 0.0


func _ready() -> void:
	_pitch = deg_to_rad(default_pitch_deg)
	_apply_rotation()
	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node3D
	if _target != null:
		global_position = _target.global_position + pivot_offset


func set_target(target_node: Node3D) -> void:
	_target = target_node
	if _target != null:
		global_position = _target.global_position + pivot_offset


func get_yaw() -> float:
	return _yaw


func apply_look_delta(delta: Vector2) -> void:
	_yaw -= delta.x * touch_sensitivity
	_pitch = clampf(
		_pitch - delta.y * touch_sensitivity,
		deg_to_rad(min_pitch_deg),
		deg_to_rad(max_pitch_deg)
	)
	_apply_rotation()


func _physics_process(delta: float) -> void:
	if _target == null:
		return
	var desired_pos: Vector3 = _target.global_position + pivot_offset
	var weight: float = 1.0 - exp(-follow_smoothness * delta)
	global_position = global_position.lerp(desired_pos, weight)


func _apply_rotation() -> void:
	yaw_pivot.rotation.y = _yaw
	pitch_pivot.rotation.x = _pitch
