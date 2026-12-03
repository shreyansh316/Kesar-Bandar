extends Node3D

const TrafficVehicle = preload("res://scripts/vehicles/traffic_vehicle.gd")

@onready var tv: TrafficVehicle = $TrafficVehicle
@onready var blocker: StaticBody3D = $Blocker

var _timer: float = 0.0
var _step: int = 0
var _stuck_fired: bool = false
var _all_ok: bool = true


func _ready() -> void:
	tv.stuck_respawn_requested.connect(func(_v: Node3D) -> void: _stuck_fired = true)
	var lane: PackedVector3Array = PackedVector3Array([
		Vector3(0, 0, 30),
		Vector3(0, 0, -60),
		Vector3(20, 0, -60),
		Vector3(20, 0, 30),
	])
	tv.activate(lane, 0, 0)
	print("[PHASE 07 TEST] Starting traffic verification...")


func _physics_process(delta: float) -> void:
	_timer += delta
	match _step:
		0: # Driving forward cleanly
			if _timer >= 1.2:
				var moved_ok: bool = tv.global_position.z < 24.0
				if not moved_ok:
					_all_ok = false
				print("[PHASE 07 TEST] Lane Driving: %s (z=%.2f)" % ["PASS" if moved_ok else "FAIL", tv.global_position.z])
				# Place blocker 4.5m ahead of traffic vehicle
				blocker.global_position = tv.global_position + Vector3(0, 0.8, -4.5)
				_step = 1
				_timer = 0.0
		1: # Yielding & honking before blocker
			if _timer >= 1.5:
				var yielded_ok: bool = tv.velocity.length() < 1.5 and tv.is_honking_recently
				if not yielded_ok:
					_all_ok = false
				print("[PHASE 07 TEST] Yield & Horn: %s (spd=%.2f horn=%s)" % ["PASS" if yielded_ok else "FAIL", tv.velocity.length(), str(tv.is_honking_recently)])
				_step = 2
				_timer = 0.0
		2: # Stuck-detection & anti-deadlock signal
			if _stuck_fired or _timer >= 5.2:
				if not _stuck_fired:
					_all_ok = false
				print("[PHASE 07 TEST] Anti-Deadlock Stuck Respawn: %s" % ("PASS" if _stuck_fired else "FAIL"))
				print("[PHASE 07 TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "FAILED"))
				get_tree().quit(0 if _all_ok else 1)
