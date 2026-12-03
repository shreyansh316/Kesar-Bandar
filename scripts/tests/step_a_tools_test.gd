extends Node3D

const BenchmarkRunner = preload("res://scripts/tools/benchmark_runner.gd")
const BugNoteLogger = preload("res://scripts/tools/bug_note_logger.gd")
const GameMenus = preload("res://scripts/ui/game_menus.gd")
const VehicleStats = preload("res://scripts/vehicles/vehicle_stats.gd")

@onready var bench: BenchmarkRunner = $BenchmarkRunner
@onready var menus: GameMenus = $GameMenus
@onready var focus: Marker3D = $FocusMarker

var _all_ok: bool = true
var _done: bool = false
var _timer: float = 0.0


func _ready() -> void:
	print("[STEP A TEST] Starting adversarial phone-tools tests...")

	# Attack 1: Empty waypoints + extreme frame spike (0.5s) + early stop
	bench.start_benchmark([], focus)
	var empty_ok: bool = not bench.is_running
	var pts: Array[Vector3] = [Vector3.ZERO, Vector3(10, 0, 0), Vector3(20, 0, 0), Vector3(30, 0, 0), Vector3(40, 0, 0)]
	bench.start_benchmark(pts, focus)
	bench._process(0.5) # 2 FPS spike
	bench._process(0.001)
	var summary: String = bench.stop_and_summarize()
	var file_ok: bool = FileAccess.file_exists(BenchmarkRunner.OUTPUT_PATH)
	var bench_ok: bool = empty_ok and file_ok and summary.contains("Device:") and summary.contains("1% Low FPS:") and (not summary.contains("inf")) and (not summary.contains("nan"))
	if not bench_ok:
		_all_ok = false
	print("[STEP A TEST] Attack 1 (Benchmark Spike & Empty): %s" % ("PASS" if bench_ok else "FAIL"))

	# Attack 2: Rapid 5x BugNote spam with empty vehicle/mission
	if FileAccess.file_exists(BugNoteLogger.BUG_NOTES_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(BugNoteLogger.BUG_NOTES_PATH))
	for i: int in range(5):
		BugNoteLogger.append_note(Vector3(i * 10.0, 0.1, -i), "", "", 59.5)
	var f: FileAccess = FileAccess.open(BugNoteLogger.BUG_NOTES_PATH, FileAccess.READ)
	var lines: PackedStringArray = f.get_as_text().strip_edges().split("\n") if f != null else PackedStringArray()
	var bug_ok: bool = lines.size() == 5 and lines[0].contains("veh=OnFoot") and lines[0].contains("mission=None")
	if not bug_ok:
		_all_ok = false
	print("[STEP A TEST] Attack 2 (5x BugNote Spam): %s (lines=%d)" % ["PASS" if bug_ok else "FAIL", lines.size()])

	# Attack 3: Extreme out-of-range tuning values + app pause
	var stats: VehicleStats = VehicleStats.new()
	menus.set_tuning_stats(stats)
	menus.apply_tuning_values(-50.0, 999.0, 0.0, 500.0)
	var clamp_ok: bool = stats.lateral_grip == 2.0 and stats.steering_speed == 20.0 and stats.suspension_stiffness == 15.0 and stats.top_speed == 42.0
	if not clamp_ok:
		_all_ok = false
	print("[STEP A TEST] Attack 3 (Extreme Tuning Clamps): %s (grip=%.1f steer=%.1f susp=%.1f spd=%.1f)" % [
		"PASS" if clamp_ok else "FAIL",
		stats.lateral_grip, stats.steering_speed, stats.suspension_stiffness, stats.top_speed
	])

	print("[STEP A TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "FAILED"))
	_done = true


func _process(delta: float) -> void:
	if _done:
		_timer += delta
		if _timer >= 0.1:
			get_tree().quit(0 if _all_ok else 1)
