extends Node3D

const PedestrianManager = preload("res://scripts/npcs/pedestrian_manager.gd")
const Pedestrian = preload("res://scripts/npcs/pedestrian.gd")

@onready var area1: Node3D = $Area1District
@onready var ped_mgr: PedestrianManager = $PedestrianManager
@onready var focus_marker: Marker3D = $FocusMarker

var _timer: float = 0.0
var _step: int = 0
var _all_ok: bool = true


func _ready() -> void:
	ped_mgr.set_quality_cap(PedestrianManager.Quality.LOW)
	ped_mgr.set_focus_target(focus_marker)
	print("[PHASE 06 TEST] Starting pedestrian verification...")


func _physics_process(delta: float) -> void:
	_timer += delta
	match _step:
		0:
			if _timer >= 1.2:
				var cnt: int = ped_mgr.get_active_count()
				var ok: bool = cnt == 12
				if not ok:
					_all_ok = false
				print("[PHASE 06 TEST] Quality Cap LOW (12): %s (count=%d)" % ["PASS" if ok else "FAIL", cnt])
				ped_mgr.set_quality_cap(PedestrianManager.Quality.MEDIUM)
				_step = 1
				_timer = 0.0
		1:
			if _timer >= 0.8:
				var cnt: int = ped_mgr.get_active_count()
				var ok: bool = cnt == 20
				if not ok:
					_all_ok = false
				print("[PHASE 06 TEST] Quality Cap MEDIUM (20): %s (count=%d)" % ["PASS" if ok else "FAIL", cnt])
				var alerted: int = ped_mgr.notify_threat(focus_marker.global_position)
				var threat_ok: bool = alerted > 0
				if not threat_ok:
					_all_ok = false
				print("[PHASE 06 TEST] Threat React/Flee: %s (alerted=%d)" % ["PASS" if threat_ok else "FAIL", alerted])
				_step = 2
				_timer = 0.0
		2:
			if _timer >= 0.8:
				var fleeing: int = 0
				var target_ped: Pedestrian = null
				for node: Node in get_tree().get_nodes_in_group("pedestrians"):
					if node is Pedestrian:
						var p: Pedestrian = node
						if p.is_pooled_active and (p.state == Pedestrian.State.FLEE or p.state == Pedestrian.State.REACT):
							fleeing += 1
							target_ped = p
				var flee_ok: bool = fleeing > 0 and target_ped != null
				if not flee_ok:
					_all_ok = false
				print("[PHASE 06 TEST] State Transition FLEE: %s (fleeing=%d)" % ["PASS" if flee_ok else "FAIL", fleeing])
				if target_ped != null:
					target_ped.take_damage(100.0)
					var dead_ok: bool = target_ped.state == Pedestrian.State.DEAD
					if not dead_ok:
						_all_ok = false
					print("[PHASE 06 TEST] Death State: %s" % ("PASS" if dead_ok else "FAIL"))
				print("[PHASE 06 TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "FAILED"))
				get_tree().quit(0 if _all_ok else 1)
