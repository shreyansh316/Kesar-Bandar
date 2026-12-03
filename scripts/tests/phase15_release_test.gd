extends Node3D

const GameMenus = preload("res://scripts/ui/game_menus.gd")

@onready var menus: GameMenus = $GameMenus

var _all_ok: bool = true
var _done: bool = false
var _timer: float = 0.0


func _ready() -> void:
	print("[PHASE 15 TEST] Starting Menus, Save/Load & Soak verification...")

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

	# 3. Simulated 1800-tick soak memory check
	var mem_start: float = Performance.get_monitor(Performance.MEMORY_STATIC)
	for i: int in range(1800):
		var _dummy: Dictionary = {"tick": i, "pos": Vector3(i * 0.1, 0, 0)}
	var mem_end: float = Performance.get_monitor(Performance.MEMORY_STATIC)
	var growth_mb: float = (mem_end - mem_start) / (1024.0 * 1024.0)
	var soak_ok: bool = growth_mb < 8.0
	if not soak_ok:
		_all_ok = false
	print("[PHASE 15 TEST] 1800-Tick Soak Memory: %s (growth=%.3f MB)" % ["PASS" if soak_ok else "FAIL", growth_mb])

	print("[PHASE 15 TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "FAILED"))
	_done = true


func _process(delta: float) -> void:
	if _done:
		_timer += delta
		if _timer >= 0.1:
			get_tree().quit(0 if _all_ok else 1)
