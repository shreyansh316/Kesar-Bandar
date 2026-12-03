extends Node3D

@export var target_path: NodePath
@export var pivot_offset: Vector3 = Vector3(0.0, 1.45, 0.0)
@export var vehicle_pivot_offset: Vector3 = Vector3(0.0, 1.85, 0.0)
@export var on_foot_distance: float = 4.6
@export var vehicle_distances: PackedFloat32Array = PackedFloat32Array([6.4, 8.2])
@export var follow_smoothness: float = 14.0
@export var vehicle_auto_align_speed: float = 2.6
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
var _vehicle_mode: bool = false
var _vehicle_dist_index: int = 0
var _manual_orbit_cooldown: float = 0.0


func _ready() -> void:
	_pitch = deg_to_rad(default_pitch_deg)
	_apply_rotation()
	spring_arm.spring_length = on_foot_distance
	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node3D
	if _target != null:
		global_position = _target.global_position + pivot_offset


func set_target(target_node: Node3D) -> void:
	_target = target_node
	if _target != null:
		var off: Vector3 = vehicle_pivot_offset if _vehicle_mode else pivot_offset
		global_position = _target.global_position + off


func set_vehicle_mode(enabled: bool) -> void:
	_vehicle_mode = enabled
	_manual_orbit_cooldown = 0.0
	spring_arm.spring_length = vehicle_distances[_vehicle_dist_index] if enabled else on_foot_distance


func toggle_vehicle_distance() -> void:
	if not _vehicle_mode:
		return
	_vehicle_dist_index = (_vehicle_dist_index + 1) % vehicle_distances.size()
	spring_arm.spring_length = vehicle_distances[_vehicle_dist_index]


func get_yaw() -> float:
	return _yaw


func apply_look_delta(delta: Vector2) -> void:
	_manual_orbit_cooldown = 1.4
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
	var off: Vector3 = vehicle_pivot_offset if _vehicle_mode else pivot_offset
	var desired_pos: Vector3 = _target.global_position + off
	var dyn_smooth: float = follow_smoothness * (1.8 if _vehicle_mode else 1.0)
	var weight: float = 1.0 - exp(-dyn_smooth * delta)
	global_position = global_position.lerp(desired_pos, weight)

	if _vehicle_mode:
		if _manual_orbit_cooldown > 0.0:
			_manual_orbit_cooldown -= delta
		else:
			var target_yaw: float = _target.global_rotation.y
			_yaw = lerp_angle(_yaw, target_yaw, clampf(vehicle_auto_align_speed * delta, 0.0, 1.0))
			_pitch = lerpf(_pitch, deg_to_rad(default_pitch_deg), clampf(2.0 * delta, 0.0, 1.0))
			_apply_rotation()


func _apply_rotation() -> void:
	yaw_pivot.rotation.y = _yaw
	pitch_pivot.rotation.x = _pitch
