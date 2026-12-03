extends Node3D

@export var vehicle_path: NodePath = NodePath("Taxi")
@export var test_label: String = "TAXI TEST"

var taxi: RaycastVehicle

var _phase: int = 0
var _timer: float = 0.0
var _start_yaw: float = 0.0
var _crash_detected: bool = false
var _all_passed: bool = true


func _ready() -> void:
	taxi = get_node(vehicle_path) as RaycastVehicle
	taxi.set_occupied(true)
	taxi.crash_occurred.connect(func(_spd: float) -> void: _crash_detected = true)
	print("[%s] Starting automated course..." % test_label)


func _physics_process(delta: float) -> void:
	_timer += delta

	match _phase:
		0: # Test 1: Rest stability & no sinking
			taxi.set_driving_inputs(0.0, 0.0, 0.0, false)
			if _timer >= 1.0:
				var spd: float = taxi.linear_velocity.length()
				var ok: bool = spd < 0.08 and taxi.global_position.y > -0.2 and taxi.global_position.y < 0.5
				_record("Rest Stability & No Sinking", ok, "speed=%.3f y=%.3f" % [spd, taxi.global_position.y])
				_next_phase()

		1: # Test 2: Straight acceleration
			taxi.set_driving_inputs(0.0, 1.0, 0.0, false)
			if _timer >= 2.0:
				var spd: float = taxi.linear_velocity.length()
				var up_y: float = taxi.global_transform.basis.y.dot(Vector3.UP)
				_record("Straight Acceleration", spd >= 12.0 and up_y > 0.8, "speed=%.2f up_y=%.2f" % [spd, up_y])
				_place_taxi(Vector3(0.0, 0.25, 25.0), 0.0)
				taxi.linear_velocity = Vector3(0.0, 0.0, -16.0)
				_start_yaw = taxi.global_rotation.y
				_next_phase()

		2: # Test 3: Tight turn & handbrake slide
			taxi.set_driving_inputs(1.0, 0.8, 0.0, true)
			if _timer >= 1.2:
				var yaw_diff: float = absf(rad_to_deg(angle_difference(_start_yaw, taxi.global_rotation.y)))
				var up_y: float = taxi.global_transform.basis.y.dot(Vector3.UP)
				_record("Tight Turn & Handbrake", yaw_diff > 35.0 and up_y > 0.6, "yaw_delta=%.1fdeg up_y=%.2f" % [yaw_diff, up_y])
				_place_taxi(Vector3(-8.0, 0.25, 10.0), 0.0)
				_next_phase()

		3: # Test 4: Curb hit (0.2m raised curb)
			taxi.set_driving_inputs(0.0, 1.0, 0.0, false)
			if _timer >= 1.8:
				var up_y: float = taxi.global_transform.basis.y.dot(Vector3.UP)
				_record("Curb Hit (No Flip)", up_y > 0.65, "up_y=%.2f" % up_y)
				_place_taxi(Vector3(8.0, 0.25, 16.0), 0.0)
				_next_phase()

		4: # Test 5: Ramp jump & landing
			taxi.set_driving_inputs(0.0, 1.0, 0.0, false)
			if _timer >= 2.6:
				var up_y: float = taxi.global_transform.basis.y.dot(Vector3.UP)
				var y_pos: float = taxi.global_position.y
				_record("Ramp Jump & Landing", up_y > 0.6 and y_pos > -0.2, "up_y=%.2f y=%.2f" % [up_y, y_pos])
				_crash_detected = false
				_place_taxi(Vector3(0.0, 0.25, -22.0), 0.0)
				_next_phase()

		5: # Test 6: Wall hit & crash signal
			taxi.set_driving_inputs(0.0, 1.0, 0.0, false)
			if _timer >= 2.0:
				var z_pos: float = taxi.global_position.z
				_record("Wall Hit & Crash Event", _crash_detected and z_pos > -41.5, "crash=%s z=%.2f" % [str(_crash_detected), z_pos])
				# Flip taxi upside down for Test 7
				_place_taxi(Vector3(0.0, 1.2, 0.0), 0.0)
				taxi.global_rotation.z = PI
				_next_phase()

		6: # Test 7: Auto-right when overturned
			taxi.set_driving_inputs(0.0, 0.0, 0.0, false)
			if _timer >= 2.8:
				var up_y: float = taxi.global_transform.basis.y.dot(Vector3.UP)
				_record("Auto-Right Overturned", up_y > 0.8, "up_y=%.2f" % up_y)
				# Park right next to wall for Test 8 (safe exit)
				_place_taxi(Vector3(-1.3, 0.25, -38.5), PI * 0.5)
				_next_phase()

		7: # Test 8: Safe exit near wall
			var exit_pos: Vector3 = taxi.find_safe_exit_position()
			var ok: bool = exit_pos.z > -39.2 or exit_pos.y > 1.5
			_record("Safe Exit Near Wall", ok, "exit_pos=%s" % str(exit_pos))
			taxi.set_occupied(false)
			print("[%s] RESULT: %s" % [test_label, "ALL PASSED" if _all_passed else "FAILED"])
			_next_phase()

		8:
			if _timer >= 0.1:
				get_tree().quit(0 if _all_passed else 1)


func _next_phase() -> void:
	_phase += 1
	_timer = 0.0


func _place_taxi(pos: Vector3, yaw: float) -> void:
	taxi.global_position = pos
	taxi.global_rotation = Vector3(0.0, yaw, 0.0)
	taxi.linear_velocity = Vector3.ZERO
	taxi.angular_velocity = Vector3.ZERO


func _record(test_name: String, passed: bool, details: String) -> void:
	if not passed:
		_all_passed = false
	print("[%s] %s: %s (%s)" % [test_label, test_name, "PASS" if passed else "FAIL", details])
