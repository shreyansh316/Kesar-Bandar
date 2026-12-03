extends Node3D

const Area1District = preload("res://scripts/world/area1_district.gd")
const WeatherAtmosphere = preload("res://scripts/world/weather_atmosphere.gd")

@onready var area1: Area1District = $Area1District
@onready var wx: WeatherAtmosphere = $WeatherAtmosphere
@onready var cam: Camera3D = $Camera3D

var _shots: Array[Dictionary] = []
var _idx: int = 0
var _wait_frames: int = 0


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/screenshots"))
	var markers: Dictionary = area1.get_district_markers()
	var times: Array[Dictionary] = [
		{"tag": "day", "hour": 12.0},
		{"tag": "evening", "hour": 17.75},
		{"tag": "night", "hour": 22.0},
	]
	for dname: String in ["chawl_lane", "market_gali", "seafront", "station_road", "rajhans_talkies"]:
		var base_pos: Vector3 = markers[dname] as Vector3
		var cam_offset: Vector3 = Vector3(-22.0, 6.5, 16.0) if dname == "rajhans_talkies" else Vector3(0.0, 7.5, 22.0)
		for t: Dictionary in times:
			_shots.append({
				"file": "res://docs/screenshots/%s_%s.png" % [dname, t["tag"] as String],
				"pos": base_pos + cam_offset,
				"look": base_pos + Vector3(0.0, 2.5, 0.0),
				"hour": float(t["hour"]),
				"focus": base_pos
			})
	_apply_shot(0)


func _apply_shot(i: int) -> void:
	var s: Dictionary = _shots[i]
	wx.time_of_day = float(s["hour"])
	wx._apply_time_of_day()
	$FocusMarker.global_position = s["focus"] as Vector3
	area1.set_focus_target($FocusMarker)
	area1._process(0.5)
	cam.global_position = s["pos"] as Vector3
	cam.look_at(s["look"] as Vector3, Vector3.UP)
	_wait_frames = 0


func _process(_delta: float) -> void:
	_wait_frames += 1
	if _wait_frames < 3:
		return

	var s: Dictionary = _shots[_idx]
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = ProjectSettings.globalize_path(s["file"] as String)
	img.save_png(path)

	if _idx == 0:
		var tris: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		var calls: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		print("[STEP C PERF] Chawl Day | DrawCalls=%d | Primitives=%d" % [calls, tris])

	_idx += 1
	if _idx >= _shots.size():
		print("[STEP C SCREENSHOTS] Saved %d screenshots to docs/screenshots/" % _shots.size())
		get_tree().quit(0)
	else:
		_apply_shot(_idx)
