extends Node3D

const VEHICLE_LIST: Array[Dictionary] = [
	{"name": "Taxi", "path": "res://scenes/vehicles/taxi.tscn"},
	{"name": "AutoRickshaw", "path": "res://scenes/vehicles/auto_rickshaw.tscn"},
	{"name": "Motorcycle", "path": "res://scenes/vehicles/motorcycle.tscn"},
	{"name": "Scooter", "path": "res://scenes/vehicles/scooter.tscn"},
	{"name": "Truck", "path": "res://scenes/vehicles/truck.tscn"},
	{"name": "Bus", "path": "res://scenes/vehicles/bus.tscn"},
	{"name": "CycleRickshaw", "path": "res://scenes/vehicles/cycle_rickshaw.tscn"},
]

var _idx: int = 0
var _phase: int = 0
var _timer: float = 0.0
var _veh: RaycastVehicle = null
var _all_ok: bool = true

var _accel_time: float = 0.0
var _turn_radius: float = 0.0
var _slide_rec_time: float = 0.0
var _brake_dist: float = 0.0
var _brake_start_pos: Vector3 = Vector3.ZERO
var _turn_start_yaw: float = 0.0
var _spam_min_up_y: float = 1.0


func _ready() -> void:
	print("[STEP B TEST] Measuring driving feel metrics for all 7 vehicles...")
	_spawn_next()


func _spawn_next() -> void:
	if _veh != null:
		_veh.set_occupied(false)
		_veh.queue_free()
		_veh = null

	if _idx >= VEHICLE_LIST.size():
		_phase = 50
		_timer = 0.0
		_run_adversarial_attacks()
		return

	var spec: Dictionary = VEHICLE_LIST[_idx]
	var packed: PackedScene = load(spec["path"] as String) as PackedScene
	_veh = packed.instantiate() as RaycastVehicle
	add_child(_veh)
	_reset_veh(Vector3(0, 0.25, 0), 0.0)
	_veh.set_occupied(true)
	_phase = 0
	_timer = 0.0
	_accel_time = -1.0
	_turn_radius = 0.0
	_slide_rec_time = -1.0
	_brake_dist = 0.0


func _physics_process(delta: float) -> void:
	_timer += delta
	if _phase == 50:
		_veh.set_driving_inputs(1.0 if int(_timer / 0.15) % 2 == 0 else -1.0, 1.0, 0.0, false)
		_spam_min_up_y = minf(_spam_min_up_y, _veh.global_transform.basis.y.dot(Vector3.UP))
		if _timer >= 1.8:
			var spam_ok: bool = _spam_min_up_y > 0.75
			var default_off_ok: bool = (GameState.auto_steer_assist == false)
			if not (spam_ok and default_off_ok):
				_all_ok = false
			print("[STEP B TEST] Attack 1 (High-Speed Steer Spam): %s (min_up_y=%.2f)" % ["PASS" if spam_ok else "FAIL", _spam_min_up_y])
			print("[STEP B TEST] Attack 2 (Auto-Steer Default OFF): %s" % ("PASS" if default_off_ok else "FAIL"))
			_phase = 51
			_timer = 0.0
			_veh.set_driving_inputs(1.0, 0.8, 0.0, true)
		return
	elif _phase == 51:
		if _timer >= 0.6:
			_veh.set_driving_inputs(0.0, 0.6, 0.0, false)
			_phase = 52
			_timer = 0.0
		return
	elif _phase == 52:
		if _timer >= 1.0:
			var damp_ok: bool = absf(_veh.angular_velocity.y) < 0.6
			if not damp_ok:
				_all_ok = false
			print("[STEP B TEST] Attack 3 (Slide Release Spinout Damping): %s (ang_y=%.2f)" % ["PASS" if damp_ok else "FAIL", _veh.angular_velocity.y])
			print("[STEP B TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "FAILED"))
			_veh.set_occupied(false)
			_phase = 99
			_timer = 0.0
		return
	elif _phase == 99:
		if _timer >= 0.1:
			get_tree().quit(0 if _all_ok else 1)
		return

	if _veh == null:
		return
	var vname: String = VEHICLE_LIST[_idx]["name"] as String
	var target_80: float = _veh.stats.top_speed * 0.8

	match _phase:
		0: # 0 -> 80% top speed time
			_veh.set_driving_inputs(0.0, 1.0, 0.0, false)
			var spd: float = _veh.linear_velocity.length()
			if _accel_time < 0.0 and spd >= target_80:
				_accel_time = _timer
			if _accel_time >= 0.0 or _timer >= 4.0:
				if _accel_time < 0.0:
					_accel_time = _timer
				_reset_veh(Vector3(0, 0.25, 0), 0.0)
				_veh.linear_velocity = Vector3(0, 0, -target_80)
				_brake_start_pos = _veh.global_position
				_phase = 1
				_timer = 0.0

		1: # Braking distance from 80% top speed to < 0.5 m/s
			_veh.set_driving_inputs(0.0, 0.0, 1.0, false)
			if _veh.linear_velocity.length() <= 0.5 or _timer >= 4.0:
				_brake_dist = _veh.global_position.distance_to(_brake_start_pos)
				_reset_veh(Vector3(0, 0.25, 0), 0.0)
				_veh.linear_velocity = Vector3(0, 0, -minf(12.0, target_80))
				_turn_start_yaw = _veh.global_rotation.y
				_phase = 2
				_timer = 0.0

		2: # Turning circle diameter at cruise speed
			_veh.set_driving_inputs(1.0, 0.6, 0.0, false)
			if _timer >= 1.2:
				var yaw_rad: float = absf(angle_difference(_turn_start_yaw, _veh.global_rotation.y))
				var omega: float = maxf(yaw_rad / _timer, 0.05)
				var spd: float = _veh.linear_velocity.length()
				_turn_radius = spd / omega
				_phase = 3
				_timer = 0.0

		3: # Induce handbrake slide
			_veh.set_driving_inputs(1.0, 0.8, 0.0, true)
			if _timer >= 0.7:
				_phase = 4
				_timer = 0.0

		4: # Slide recovery time
			_veh.set_driving_inputs(0.0, 0.6, 0.0, false)
			var right: Vector3 = _veh.global_transform.basis.x.normalized()
			var lat_spd: float = absf(_veh.linear_velocity.dot(right))
			if lat_spd < 1.0 and absf(_veh.angular_velocity.y) < 0.4:
				_slide_rec_time = _timer
			elif _timer >= 3.0:
				_slide_rec_time = _timer
			if _slide_rec_time >= 0.0:
				var ok: bool = _accel_time < 3.5 and _brake_dist > 0.5 and _turn_radius < 45.0 and _slide_rec_time <= 2.5
				if not ok:
					_all_ok = false
				print("[FEEL] %-13s | 0-80%%=%.2fs | BrakeDist=%.1fm | TurnDiam=%.1fm | SlideRec=%.2fs | %s" % [
					vname, _accel_time, _brake_dist, _turn_radius * 2.0, _slide_rec_time, "PASS" if ok else "FAIL"
				])
				_idx += 1
				_spawn_next()


func _run_adversarial_attacks() -> void:
	var packed: PackedScene = load("res://scenes/vehicles/taxi.tscn") as PackedScene
	_veh = packed.instantiate() as RaycastVehicle
	add_child(_veh)
	_reset_veh(Vector3(0, 0.25, 0), 0.0)
	_veh.set_occupied(true)
	_veh.linear_velocity = Vector3(0, 0, -24.0)
	_spam_min_up_y = 1.0


func _reset_veh(pos: Vector3, yaw: float) -> void:
	_veh.global_position = pos
	_veh.global_rotation = Vector3(0, yaw, 0)
	_veh.linear_velocity = Vector3.ZERO
	_veh.angular_velocity = Vector3.ZERO
