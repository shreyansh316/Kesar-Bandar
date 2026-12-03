class_name BenchmarkRunner
extends Node

signal benchmark_finished(summary_text: String)

const OUTPUT_PATH: String = "user://benchmark_result.txt"

@export var segment_duration: float = 3.0

var is_running: bool = false
var _waypoints: Array[Vector3] = []
var _wp_idx: int = 0
var _seg_timer: float = 0.0
var _frame_times_ms: PackedFloat32Array = PackedFloat32Array()
var _cam: Camera3D = null
var _focus_node: Node3D = null
var _prev_cam_current: Camera3D = null


func start_benchmark(waypoints: Array[Vector3], focus_node: Node3D) -> void:
	if is_running or waypoints.is_empty():
		return
	_waypoints = waypoints
	_focus_node = focus_node
	_wp_idx = 0
	_seg_timer = 0.0
	_frame_times_ms.clear()
	is_running = true

	_prev_cam_current = get_viewport().get_camera_3d()
	_cam = Camera3D.new()
	_cam.fov = 68.0
	_cam.far = 220.0
	add_child(_cam)
	_cam.current = true
	_position_camera(_waypoints[0])


func stop_and_summarize() -> String:
	is_running = false
	if _cam != null:
		_cam.queue_free()
		_cam = null
	if _prev_cam_current != null and is_instance_valid(_prev_cam_current):
		_prev_cam_current.current = true

	var summary: String = _compute_summary()
	var f: FileAccess = FileAccess.open(OUTPUT_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(summary)
	benchmark_finished.emit(summary)
	return summary


func _process(delta: float) -> void:
	if not is_running:
		return
	var clamped_ms: float = clampf(delta * 1000.0, 0.1, 2000.0)
	_frame_times_ms.append(clamped_ms)

	_seg_timer += delta
	if _seg_timer >= segment_duration:
		_seg_timer = 0.0
		_wp_idx += 1
		if _wp_idx >= _waypoints.size():
			stop_and_summarize()
			return
	_position_camera(_waypoints[_wp_idx])


func _position_camera(target_pos: Vector3) -> void:
	if _focus_node != null:
		_focus_node.global_position = target_pos
	if _cam != null:
		_cam.global_position = target_pos + Vector3(0.0, 9.0, 14.0)
		_cam.look_at(target_pos + Vector3(0.0, 1.5, 0.0), Vector3.UP)


func _compute_summary() -> String:
	var n: int = _frame_times_ms.size()
	var avg_ms: float = 16.67
	var worst_ms: float = 16.67
	var p99_ms: float = 16.67

	if n > 0:
		var sorted: Array[float] = []
		var total: float = 0.0
		for v: float in _frame_times_ms:
			sorted.append(v)
			total += v
		sorted.sort()
		avg_ms = total / float(n)
		worst_ms = sorted[n - 1]
		var idx_99: int = clampi(int(ceil(float(n) * 0.99)) - 1, 0, n - 1)
		p99_ms = sorted[idx_99]

	var avg_fps: float = 1000.0 / maxf(avg_ms, 0.01)
	var low1_fps: float = 1000.0 / maxf(p99_ms, 0.01)
	var mem_mb: float = Performance.get_monitor(Performance.MEMORY_STATIC) / (1024.0 * 1024.0)

	var mem_info: Dictionary = OS.get_memory_info()
	var ram_mb: int = int(mem_info.get("physical", 0) / (1024 * 1024))
	var q_names: Array[String] = ["Low", "Medium", "High"]
	var q_str: String = q_names[clampi(GameState.quality_level, 0, 2)]
	var renderer: String = str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "mobile"))

	var lines: PackedStringArray = PackedStringArray([
		"=== KESAR BANDAR BENCHMARK ===",
		"Device: %s | RAM: %d MB" % [OS.get_model_name(), ram_mb],
		"GPU: %s" % RenderingServer.get_video_adapter_name(),
		"Renderer: %s | Quality: %s" % [renderer, q_str],
		"Frames: %d | Avg FPS: %.1f | 1%% Low FPS: %.1f" % [n, avg_fps, low1_fps],
		"Worst Frame: %.1f ms | Static Mem: %.2f MB" % [worst_ms, mem_mb],
	])
	return "\n".join(lines)
