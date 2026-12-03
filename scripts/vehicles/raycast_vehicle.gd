class_name RaycastVehicle
extends RigidBody3D

signal crash_occurred(impact_speed: float)

@export var stats: VehicleStats
@export var enter_radius: float = 3.5
@export var wheel_radius: float = 0.34

@onready var wheel_fl: RayCast3D = $Wheels/WheelFL
@onready var wheel_fr: RayCast3D = $Wheels/WheelFR
@onready var wheel_rl: RayCast3D = $Wheels/WheelRL
@onready var wheel_rr: RayCast3D = $Wheels/WheelRR
@onready var wheel_meshes: Array[Node3D] = [
	$Visual/WheelMeshFL,
	$Visual/WheelMeshFR,
	$Visual/WheelMeshRL,
	$Visual/WheelMeshRR
]
@onready var visual_root: Node3D = $Visual
@onready var engine_player: AudioStreamPlayer3D = $Audio/EnginePlayer
@onready var skid_player: AudioStreamPlayer3D = $Audio/SkidPlayer
@onready var crash_player: AudioStreamPlayer3D = $Audio/CrashPlayer
@onready var horn_player: AudioStreamPlayer3D = $Audio/HornPlayer

var _wheels: Array[RayCast3D] = []
var _prev_compressions: Array[float] = [0.0, 0.0, 0.0, 0.0]

var _steer_input: float = 0.0
var _throttle_input: float = 0.0
var _brake_input: float = 0.0
var _handbrake: bool = false
var _current_steer: float = 0.0

var _is_occupied: bool = false
var _overturned_timer: float = 0.0
var _crash_cooldown: float = 0.0
var _prev_speed: float = 0.0
var _wheel_spin: float = 0.0


func _ready() -> void:
	add_to_group("vehicles")
	if stats == null:
		stats = VehicleStats.new()

	mass = stats.mass
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0.0, stats.center_of_mass_y, 0.0)
	contact_monitor = true
	max_contacts_reported = 4
	body_entered.connect(_on_body_entered)

	_wheels = [wheel_fl, wheel_fr, wheel_rl, wheel_rr]
	var ray_len: float = stats.suspension_rest_length + wheel_radius
	for w: RayCast3D in _wheels:
		w.target_position = Vector3(0.0, -ray_len, 0.0)
		w.enabled = true


func set_occupied(occupied: bool) -> void:
	_is_occupied = occupied
	if not occupied:
		clear_inputs()
		if skid_player.playing:
			skid_player.stop()
		if engine_player.playing:
			engine_player.stop()
	else:
		if not engine_player.playing and engine_player.stream != null:
			engine_player.play()


func is_occupied() -> bool:
	return _is_occupied


func can_enter(from_pos: Vector3) -> bool:
	return (not _is_occupied) and global_position.distance_to(from_pos) <= enter_radius


func set_driving_inputs(steer: float, throttle: float, brake: float, handbrake: bool) -> void:
	_steer_input = clampf(steer, -1.0, 1.0)
	_throttle_input = clampf(throttle, 0.0, 1.0)
	_brake_input = clampf(brake, 0.0, 1.0)
	_handbrake = handbrake


func clear_inputs() -> void:
	_steer_input = 0.0
	_throttle_input = 0.0
	_brake_input = 0.0
	_handbrake = false


func honk() -> void:
	if horn_player.stream != null:
		horn_player.play()


func find_safe_exit_position() -> Vector3:
	var local_candidates: Array[Vector3] = [
		Vector3(-2.1, 0.25, 0.0),
		Vector3(2.1, 0.25, 0.0),
		Vector3(0.0, 0.25, 3.2),
		Vector3(0.0, 0.25, -3.2),
		Vector3(0.0, 2.2, 0.0)
	]
	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var capsule: CapsuleShape3D = CapsuleShape3D.new()
	capsule.radius = 0.36
	capsule.height = 1.75

	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.collision_mask = 1 | 4
	query.exclude = [get_rid()]

	var yaw_basis: Basis = Basis(Vector3.UP, global_rotation.y)
	for offset: Vector3 in local_candidates:
		var candidate_feet: Vector3 = global_position + yaw_basis * offset
		query.transform = Transform3D(Basis.IDENTITY, candidate_feet + Vector3(0.0, 0.9, 0.0))
		var hits: Array[Dictionary] = space_state.intersect_shape(query, 1)
		if hits.is_empty():
			return candidate_feet

	return global_position + Vector3(0.0, 2.4, 0.0)


func _physics_process(delta: float) -> void:
	if _crash_cooldown > 0.0:
		_crash_cooldown -= delta

	var grounded_count: int = 0
	var compressions: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var up_dir: Vector3 = global_transform.basis.y.normalized()

	for i: int in range(4):
		var ray: RayCast3D = _wheels[i]
		ray.force_raycast_update()
		if ray.is_colliding():
			grounded_count += 1
			var hit_point: Vector3 = ray.get_collision_point()
			var dist: float = ray.global_position.distance_to(hit_point)
			var spring_len: float = maxf(0.0, dist - wheel_radius)
			var compression: float = clampf(stats.suspension_rest_length - spring_len, 0.0, stats.suspension_rest_length)
			compressions[i] = compression

			var vel_up: float = (compression - _prev_compressions[i]) / maxf(delta, 0.001)
			var spring_force: float = (compression * stats.suspension_stiffness + vel_up * stats.suspension_damping) * (mass * 0.25)
			spring_force = maxf(0.0, spring_force)

			var offset: Vector3 = ray.global_position - global_position
			apply_force(up_dir * spring_force, offset)
			wheel_meshes[i].position.y = -(spring_len)
		else:
			wheel_meshes[i].position.y = -stats.suspension_rest_length
		_prev_compressions[i] = compressions[i]

	# Anti-roll bar on front and rear axles to prevent curb flipping
	if grounded_count >= 2:
		_apply_anti_roll(0, 1, compressions, up_dir)
		_apply_anti_roll(2, 3, compressions, up_dir)

	var forward: Vector3 = -global_transform.basis.z.normalized()
	var right: Vector3 = global_transform.basis.x.normalized()
	var forward_speed: float = linear_velocity.dot(forward)
	var lateral_speed: float = linear_velocity.dot(right)

	var speed_ratio: float = clampf(absf(forward_speed) / maxf(stats.top_speed, 1.0), 0.0, 1.0)
	var steer_limit_scale: float = lerpf(1.0, stats.high_speed_steer_scale, speed_ratio * speed_ratio)
	_current_steer = move_toward(
		_current_steer,
		_steer_input * deg_to_rad(stats.steering_angle_deg) * steer_limit_scale,
		stats.steering_speed * delta
	)

	if grounded_count >= 2:
		# Drive & brake
		if _throttle_input > 0.01 and forward_speed < stats.top_speed:
			apply_central_force(forward * (_throttle_input * stats.acceleration * mass))
		if _brake_input > 0.01:
			if forward_speed > 0.8:
				apply_central_force(-forward * (_brake_input * stats.brake_force * mass))
			elif forward_speed > -stats.reverse_speed:
				apply_central_force(-forward * (_brake_input * stats.acceleration * 0.7 * mass))

		# Steering torque
		var speed_factor: float = clampf(absf(forward_speed) / 4.5, 0.0, 1.0)
		var dir_sign: float = 1.0 if forward_speed >= -0.2 else -1.0
		var yaw_torque: float = -_current_steer * dir_sign * speed_factor * mass * stats.turn_torque_multiplier
		apply_torque(Vector3.UP * yaw_torque)

		# Lateral grip (handbrake lowers grip for arcade slides)
		var grip: float = stats.handbrake_grip if _handbrake else stats.lateral_grip
		apply_central_force(-right * (lateral_speed * grip * mass))

		# Handbrake longitudinal drag & clean slide recovery damping
		if _handbrake and absf(forward_speed) > 0.4:
			apply_central_force(-forward * (signf(forward_speed) * stats.brake_force * 0.45 * mass))
		if absf(_steer_input) < 0.05 and absf(angular_velocity.y) > 0.05:
			angular_velocity.y = move_toward(angular_velocity.y, 0.0, 4.5 * delta)

		# Rest stability: eliminate micro-jitter when parked
		if _throttle_input < 0.01 and _brake_input < 0.01 and linear_velocity.length() < 0.25 and angular_velocity.length() < 0.25:
			linear_velocity.x *= 0.75
			linear_velocity.z *= 0.75
			angular_velocity *= 0.75

	# Visual wheel steering & spin
	wheel_meshes[0].rotation.y = -_current_steer
	wheel_meshes[1].rotation.y = -_current_steer
	_wheel_spin += (forward_speed / maxf(wheel_radius, 0.1)) * delta
	for m: Node3D in wheel_meshes:
		m.rotation.x = -_wheel_spin

	if stats.lean_angle_deg > 0.01:
		var lean_factor: float = clampf(absf(forward_speed) / 8.0, 0.0, 1.0)
		var target_lean: float = -_steer_input * deg_to_rad(stats.lean_angle_deg) * lean_factor
		visual_root.rotation.z = lerpf(visual_root.rotation.z, target_lean, clampf(8.0 * delta, 0.0, 1.0))

	_update_auto_right(delta)
	_update_audio(grounded_count, absf(forward_speed), absf(lateral_speed))
	_prev_speed = linear_velocity.length()


func _apply_anti_roll(left_idx: int, right_idx: int, compressions: Array[float], up_dir: Vector3) -> void:
	var diff: float = compressions[left_idx] - compressions[right_idx]
	var force_mag: float = diff * stats.anti_roll_stiffness * (mass * 0.25)
	if absf(force_mag) < 0.01:
		return
	var left_offset: Vector3 = _wheels[left_idx].global_position - global_position
	var right_offset: Vector3 = _wheels[right_idx].global_position - global_position
	apply_force(-up_dir * force_mag, left_offset)
	apply_force(up_dir * force_mag, right_offset)


func _update_auto_right(delta: float) -> void:
	var upright_dot: float = global_transform.basis.y.dot(Vector3.UP)
	if upright_dot < 0.35 and linear_velocity.length() < 2.5:
		_overturned_timer += delta
		if _overturned_timer >= stats.auto_right_delay:
			_overturned_timer = 0.0
			var yaw_only: float = global_rotation.y
			global_rotation = Vector3(0.0, yaw_only, 0.0)
			global_position.y += 0.85
			linear_velocity = Vector3.ZERO
			angular_velocity = Vector3.ZERO
	else:
		_overturned_timer = 0.0


func _update_audio(grounded_count: int, speed: float, lat_speed: float) -> void:
	if _is_occupied and engine_player.stream != null:
		if not engine_player.playing:
			engine_player.play()
		var ratio: float = clampf(speed / maxf(stats.top_speed, 1.0), 0.0, 1.0)
		engine_player.pitch_scale = lerpf(0.78, 2.05, ratio)

	var is_skidding: bool = _is_occupied and grounded_count >= 2 and (lat_speed > 4.2 or (_handbrake and speed > 3.5))
	if is_skidding:
		if not skid_player.playing and skid_player.stream != null:
			skid_player.play()
	elif skid_player.playing:
		skid_player.stop()


func _on_body_entered(_body: Node) -> void:
	if _crash_cooldown <= 0.0 and _prev_speed > 3.5:
		_crash_cooldown = 0.25
		crash_occurred.emit(_prev_speed)
		if crash_player.stream != null:
			crash_player.play()
