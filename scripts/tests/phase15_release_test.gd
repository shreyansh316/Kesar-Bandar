extends Node3D

const GameMenus = preload("res://scripts/ui/game_menus.gd")
const Area1District = preload("res://scripts/world/area1_district.gd")
const PedestrianManager = preload("res://scripts/npcs/pedestrian_manager.gd")
const TrafficManager = preload("res://scripts/vehicles/traffic_manager.gd")
const WantedManager = preload("res://scripts/police/wanted_manager.gd")

@onready var menus: GameMenus = $GameMenus
@onready var area1: Area1District = $Area1District
@onready var ped_mgr: PedestrianManager = $PedestrianManager
@onready var traffic_mgr: TrafficManager = $TrafficManager
@onready var wanted_mgr: WantedManager = $WantedManager
@onready var focus_target: Marker3D = $FocusTarget

const TOTAL_SIM_TICKS: int = 36000 # 10.0 minutes at 60 Hz
const TICKS_PER_FRAME: int = 600
const SIM_DT: float = 1.0 / 60.0

var _all_ok: bool = true
var _stage: int = 0
var _sim_ticks: int = 0
var _sim_time: float = 0.0
var _wait_frames: int = 0

var _mem_start: float = 0.0
var _obj_start: int = 0
var _node_start: int = 0
var _orphan_start: int = 0


func _ready() -> void:
	print("[PHASE 15 TEST] Starting Menus, Save/Load & 10-Min Soak verification...")
	area1.set_focus_target(focus_target)
	ped_mgr.set_focus_target(focus_target)
	ped_mgr.set_quality_cap(PedestrianManager.Quality.MEDIUM)
	traffic_mgr.set_focus_target(focus_target)
	traffic_mgr.set_active_cap(8)
	wanted_mgr.set_target(focus_target)

	# 1. Menu & Settings state
	menus.open_menu()
	var open_ok: bool = menus.is_menu_open and get_tree().paused
	menus.cycle_quality()
	menus.toggle_subtitles()
	menus.close_menu()
	var close_ok: bool = (not menus.is_menu_open) and (not get_tree().paused)
	if not (open_ok and close_ok):
		_all_ok = false
	print("[PHASE 15 TEST] Pause/Settings Menu: %s" % ("PASS" if (open_ok and close_ok) else "FAIL"))

	# 2. Persistent Save/Load
	GameState.money = 1234
	GameState.mark_mission_completed("m01_welcome_home")
	var saved_q: int = GameState.quality_level
	var save_ok: bool = GameState.save_game()
	GameState.money = 0
	GameState.completed_missions.clear()
	var load_ok: bool = GameState.load_game() and GameState.money == 1234 and GameState.quality_level == saved_q and GameState.completed_missions.has("m01_welcome_home")
	if not (save_ok and load_ok):
		_all_ok = false
	print("[PHASE 15 TEST] Save/Load Persistence: %s (money=%d)" % ["PASS" if (save_ok and load_ok) else "FAIL", GameState.money])


func _process(_delta: float) -> void:
	match _stage:
		0:
			# Let managers spawn initial active NPCs & traffic
			_wait_frames += 1
			ped_mgr._process(0.5)
			traffic_mgr._process(0.7)
			if _wait_frames >= 3:
				wanted_mgr.report_crime(2, 1)
				_mem_start = Performance.get_monitor(Performance.MEMORY_STATIC)
				_obj_start = int(Performance.get_monitor(Performance.OBJECT_COUNT))
				_node_start = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
				_orphan_start = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
				print("[PHASE 15 SOAK START] mem=%.2f MB | objects=%d | nodes=%d | orphans=%d | npcs=%d | traffic=%d | police=%d" % [
					_mem_start / (1024.0 * 1024.0),
					_obj_start,
					_node_start,
					_orphan_start,
					ped_mgr.get_active_count(),
					traffic_mgr.get_active_count(),
					wanted_mgr.get_active_police_count()
				])
				_stage = 1
		1:
			for i: int in range(TICKS_PER_FRAME):
				if _sim_ticks >= TOTAL_SIM_TICKS:
					break
				_sim_ticks += 1
				_sim_time += SIM_DT
				var ang: float = _sim_time * 0.08
				focus_target.global_position = Vector3(cos(ang) * 110.0, 0.1, sin(ang) * 110.0)
				area1._process(SIM_DT)
				ped_mgr._process(SIM_DT)
				traffic_mgr._process(SIM_DT)
				wanted_mgr._process(SIM_DT)
				if _sim_ticks % 1800 == 0:
					ped_mgr.notify_threat(focus_target.global_position)
					wanted_mgr.report_crime(2, 1)
				elif _sim_ticks % 3000 == 0:
					wanted_mgr.clear_wanted()

			if _sim_ticks >= TOTAL_SIM_TICKS:
				_stage = 2
		2:
			var mem_end: float = Performance.get_monitor(Performance.MEMORY_STATIC)
			var obj_end: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))
			var node_end: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			var orphan_end: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
			var growth_mb: float = (mem_end - _mem_start) / (1024.0 * 1024.0)
			var obj_delta: int = obj_end - _obj_start

			print("[PHASE 15 SOAK END] sim=%.1fs (%d ticks) | mem=%.2f MB (delta=%.3f MB) | objects=%d (delta=%d) | nodes=%d | orphans=%d" % [
				_sim_time,
				_sim_ticks,
				mem_end / (1024.0 * 1024.0),
				growth_mb,
				obj_end,
				obj_delta,
				node_end,
				orphan_end
			])

			var soak_ok: bool = _sim_time >= 599.9 and growth_mb < 16.0 and orphan_end == 0 and obj_delta < 500
			if not soak_ok:
				_all_ok = false
			print("[PHASE 15 TEST] 10-Min Simulated Soak: %s" % ("PASS" if soak_ok else "FAIL"))
			print("[PHASE 15 TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "FAILED"))
			_stage = 3
		3:
			wanted_mgr.clear_wanted()
			_stage = 4
		4:
			get_tree().quit(0 if _all_ok else 1)
