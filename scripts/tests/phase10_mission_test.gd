extends Node3D

const MissionManager = preload("res://scripts/missions/mission_manager.gd")

@onready var mission_mgr: MissionManager = $MissionManager
@onready var player_marker: Marker3D = $PlayerMarker

var _all_ok: bool = true
var _step: int = 0
var _timer: float = 0.0
var _failed_seen: bool = false


func _ready() -> void:
	GameState.money = 500
	GameState.completed_missions.clear()
	mission_mgr.set_player_ref(player_marker)
	mission_mgr.mission_failed.connect(func(_id: String, _r: String) -> void: _failed_seen = true)
	print("[PHASE 10 TEST] Starting mission system verification...")


func _process(delta: float) -> void:
	_timer += delta
	match _step:
		0:
			var loaded_ok: bool = mission_mgr.get_missions().size() >= 3
			var started_ok: bool = mission_mgr.start_mission("m01_welcome_home")
			player_marker.global_position = Vector3(0.0, 0.1, 35.0)
			_step = 1
			if not (loaded_ok and started_ok):
				_all_ok = false
			print("[PHASE 10 TEST] Load & Start M01: %s" % ("PASS" if (loaded_ok and started_ok) else "FAIL"))
		1:
			if _timer >= 0.05:
				player_marker.global_position = Vector3(-9.0, 0.1, 18.0)
				_step = 2
				_timer = 0.0
		2:
			if _timer >= 0.05:
				var m1_ok: bool = GameState.completed_missions.has("m01_welcome_home") and GameState.money == 750
				if not m1_ok:
					_all_ok = false
				print("[PHASE 10 TEST] Complete M01 & Reward: %s (money=%d)" % ["PASS" if m1_ok else "FAIL", GameState.money])
				# Start M02 with short timer to test fail + retry
				mission_mgr.start_mission("m02_first_fare")
				mission_mgr._time_left = 0.2
				_timer = 0.0
				_step = 3
		3:
			if _timer >= 0.4:
				var fail_ok: bool = _failed_seen and mission_mgr.get_active_mission_id().is_empty()
				var retry_ok: bool = mission_mgr.retry_last_mission() and mission_mgr.get_active_mission_id() == "m02_first_fare"
				if not (fail_ok and retry_ok):
					_all_ok = false
				print("[PHASE 10 TEST] Timer Fail & Retry M02: %s" % ("PASS" if (fail_ok and retry_ok) else "FAIL"))
				# Complete M02 and M03
				player_marker.global_position = Vector3(155.0, 0.1, -35.0)
				_step = 4
		4:
			player_marker.global_position = Vector3(0.0, 0.1, -235.0)
			_step = 5
		5:
			var m2_ok: bool = GameState.completed_missions.has("m02_first_fare")
			mission_mgr.start_mission("m03_hafta")
			player_marker.global_position = Vector3(152.0, 0.1, -80.0)
			_step = 6
			if not m2_ok:
				_all_ok = false
		6:
			player_marker.global_position = Vector3(152.0, 0.1, -15.0)
			_step = 7
		7:
			var m3_ok: bool = GameState.completed_missions.has("m03_hafta")
			var save_ok: bool = GameState.load_game() and GameState.completed_missions.has("m03_hafta")
			if not (m3_ok and save_ok):
				_all_ok = false
			print("[PHASE 10 TEST] M02 & M03 + Save/Load: %s (completed=%d)" % ["PASS" if (m3_ok and save_ok) else "FAIL", GameState.completed_missions.size()])
			print("[PHASE 10 TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "FAILED"))
			get_tree().quit(0 if _all_ok else 1)
