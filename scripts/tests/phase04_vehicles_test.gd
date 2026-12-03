extends Node3D

const VEHICLE_SPECS: Array[Dictionary] = [
	{"name": "Motorcycle", "path": "res://scenes/vehicles/motorcycle.tscn", "min_speed": 12.0, "expect_lean": true},
	{"name": "Scooter", "path": "res://scenes/vehicles/scooter.tscn", "min_speed": 12.0, "expect_lean": true},
	{"name": "Truck", "path": "res://scenes/vehicles/truck.tscn", "min_speed": 12.0, "expect_lean": false},
	{"name": "Bus", "path": "res://scenes/vehicles/bus.tscn", "min_speed": 12.0, "expect_lean": false},
	{"name": "CycleRickshaw", "path": "res://scenes/vehicles/cycle_rickshaw.tscn", "min_speed": 7.5, "expect_lean": false},
]

var _veh_index: int = 0
var _phase: int = 0
var _timer: float = 0.0
var _start_yaw: float = 0.0
var _crash_detected: bool = false
var _max_lean: float = 0.0
var _all_passed: bool = true
var _veh: RaycastVehicle = null


func _ready() -> void:
	_spawn_next_vehicle()


func _spawn_next_vehicle() -> void:
	if _veh != null:
		_veh.set_occupied(false)
		_veh.queue_free()
		_veh = null

	if _veh_index >= VEHICLE_SPECS.size():
		print("[PHASE 04 TEST] RESULT: %s" % ("ALL PASSED" if _all_passed else "FAILED"))
		_phase = 99
		_timer = 0.0
		return

	var spec: Dictionary = VEHICLE_SPECS[_veh_index]
	var packed: PackedScene = load(spec["path"] as String) as PackedScene
	_veh = packed.instantiate() as RaycastVehicle
	add_child(_veh)
	_place(Vector3(0.0, 0.25, 0.0), 0.0)
	_veh.set_occupied(true)
	_crash_detected = false
	_veh.crash_occurred.connect(func(_spd: float) -> void: _crash_detected = true)
	_phase = 0
	_timer = 0.0
	print("[PHASE 04 TEST] --- Testing %s ---" % (spec["name"] as String))


func _physics_process(delta: float) -> void:
	_timer += delta
	if _phase == 99:
		if _timer >= 0.15:
			get_tree().quit(0 if _all_passed else 1)
		return
	if _veh == null:
		return

	var spec: Dictionary = VEHICLE_SPECS[_veh_index]
	var vname: String = spec["name"] as String
	var min_spd: float = spec["min_speed"] as float
	var expect_lean: bool = spec["expect_lean"] as bool

	match _phase:
		0: # Rest stability & no sinking
			_veh.set_driving_inputs(0.0, 0.0, 0.0, false)
			if _timer >= 1.0:
				var spd: float = _veh.linear_velocity.length()
				var ok: bool = spd < 0.08 and _veh.global_position.y > -0.2 and _veh.global_position.y < 0.5
				_record(vname, "Rest Stability", ok, "speed=%.3f y=%.3f" % [spd, _veh.global_position.y])
				_phase += 1
				_timer = 0.0

		1: # Straight acceleration
			_veh.set_driving_inputs(0.0, 1.0, 0.0, false)
			if _timer >= 2.0:
				var spd: float = _veh.linear_velocity.length()
				var up_y: float = _veh.global_transform.basis.y.dot(Vector3.UP)
				_record(vname, "Straight Accel", spd >= min_spd and up_y > 0.8, "speed=%.2f up_y=%.2f" % [spd, up_y])
				_place(Vector3(0.0, 0.25, 25.0), 0.0)
				_veh.linear_velocity = Vector3(0.0, 0.0, -min_spd)
				_start_yaw = _veh.global_rotation.y
				_max_lean = 0.0
				_phase += 1
				_timer = 0.0

		2: # Tight turn & handbrake (+ lean check for 2-wheelers)
			_veh.set_driving_inputs(1.0, 0.8, 0.0, false if expect_lean else true)
			_max_lean = maxf(_max_lean, absf(_veh.visual_root.rotation.z))
			if _timer >= 1.2:
				var yaw_diff: float = absf(rad_to_deg(angle_difference(_start_yaw, _veh.global_rotation.y)))
				var up_y: float = _veh.global_transform.basis.y.dot(Vector3.UP)
				var lean_ok: bool = (not expect_lean) or _max_lean > 0.1
				_record(vname, "Turn & Lean", yaw_diff > 28.0 and up_y > 0.6 and lean_ok, "yaw=%.1fdeg max_lean=%.2f" % [yaw_diff, _max_lean])
				_place(Vector3(-8.0, 0.25, 10.0), 0.0)
				_phase += 1
				_timer = 0.0

		3: # Curb hit
			_veh.set_driving_inputs(0.0, 1.0, 0.0, false)
			if _timer >= 1.8:
				var up_y: float = _veh.global_transform.basis.y.dot(Vector3.UP)
				_record(vname, "Curb Hit", up_y > 0.65, "up_y=%.2f" % up_y)
				_place(Vector3(8.0, 0.25, 16.0), 0.0)
				_phase += 1
				_timer = 0.0

		4: # Ramp jump
			_veh.set_driving_inputs(0.0, 1.0, 0.0, false)
			if _timer >= 2.6:
				var up_y: float = _veh.global_transform.basis.y.dot(Vector3.UP)
				_record(vname, "Ramp Jump", up_y > 0.6 and _veh.global_position.y > -0.2, "up_y=%.2f y=%.2f" % [up_y, _veh.global_position.y])
				_crash_detected = false
				_place(Vector3(0.0, 0.25, -27.0), 0.0)
				_phase += 1
				_timer = 0.0

		5: # Wall hit
			_veh.set_driving_inputs(0.0, 1.0, 0.0, false)
			if _timer >= 2.2:
				_record(vname, "Wall Crash", _crash_detected and _veh.global_position.z > -41.5, "crash=%s z=%.2f" % [str(_crash_detected), _veh.global_position.z])
				_place(Vector3(0.0, 1.4, 0.0), 0.0)
				_veh.global_rotation.z = PI
				_phase += 1
				_timer = 0.0

		6: # Auto-right
			_veh.set_driving_inputs(0.0, 0.0, 0.0, false)
			if _timer >= 3.0:
				var up_y: float = _veh.global_transform.basis.y.dot(Vector3.UP)
				_record(vname, "Auto-Right", up_y > 0.8, "up_y=%.2f" % up_y)
				_place(Vector3(-1.3, 0.25, -38.0), PI * 0.5)
				_phase += 1
				_timer = 0.0

		7: # Safe exit
			var exit_pos: Vector3 = _veh.find_safe_exit_position()
			var ok: bool = exit_pos.z > -39.2 or exit_pos.y > 1.5
			_record(vname, "Safe Exit", ok, "exit=%s" % str(exit_pos))
			_veh_index += 1
			_spawn_next_vehicle()


func _place(pos: Vector3, yaw: float) -> void:
	_veh.global_position = pos
	_veh.global_rotation = Vector3(0.0, yaw, 0.0)
	_veh.linear_velocity = Vector3.ZERO
	_veh.angular_velocity = Vector3.ZERO


func _record(vname: String, test_name: String, passed: bool, details: String) -> void:
	if not passed:
		_all_passed = false
	print("[%s] %s: %s (%s)" % [vname, test_name, "PASS" if passed else "FAIL", details])
