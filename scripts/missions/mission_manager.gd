class_name MissionManager
extends Node3D

signal mission_started(title: String)
signal objective_updated(text: String)
signal mission_completed(mission_id: String, reward: int)
signal mission_failed(mission_id: String, reason: String)

@export var missions_json_path: String = "res://data/missions/missions.json"

var _missions: Array[Dictionary] = []
var _active_mission: Dictionary = {}
var _last_mission_id: String = ""
var _objective_idx: int = 0
var _time_left: float = 0.0
var _player_ref: Node3D = null
var _marker_mesh: MeshInstance3D = null


func _ready() -> void:
	_load_missions()
	_create_marker_visual()
	_update_marker_position()


func set_player_ref(node: Node3D) -> void:
	_player_ref = node


func get_missions() -> Array[Dictionary]:
	return _missions


func get_active_mission_id() -> String:
	return str(_active_mission.get("id", ""))


func start_next_available_mission() -> bool:
	for m: Dictionary in _missions:
		var mid: String = str(m.get("id", ""))
		if not GameState.completed_missions.has(mid):
			return start_mission(mid)
	return false


func start_mission(mission_id: String) -> bool:
	for m: Dictionary in _missions:
		if str(m.get("id", "")) == mission_id:
			_active_mission = m
			_last_mission_id = mission_id
			_objective_idx = 0
			_time_left = float(m.get("time_limit", 0.0))
			mission_started.emit(str(m.get("title", mission_id)))
			_emit_current_objective()
			_update_marker_position()
			return true
	return false


func retry_last_mission() -> bool:
	if _last_mission_id.is_empty():
		return false
	return start_mission(_last_mission_id)


func fail_active_mission(reason: String) -> void:
	if _active_mission.is_empty():
		return
	var mid: String = get_active_mission_id()
	_active_mission = {}
	_update_marker_position()
	objective_updated.emit("FAILED: %s" % reason)
	mission_failed.emit(mid, reason)


func skip_active_mission() -> void:
	if _active_mission.is_empty():
		return
	_complete_active_mission()


func _process(delta: float) -> void:
	if _marker_mesh != null and _marker_mesh.visible:
		_marker_mesh.rotate_y(1.8 * delta)

	if _active_mission.is_empty() or _player_ref == null:
		return

	var limit: float = float(_active_mission.get("time_limit", 0.0))
	if limit > 0.0:
		_time_left -= delta
		if _time_left <= 0.0:
			fail_active_mission("Time Up")
			return
		_emit_current_objective()

	var objectives: Array = _active_mission.get("objectives", [])
	if _objective_idx >= objectives.size():
		return
	var obj: Dictionary = objectives[_objective_idx]
	var target_pos: Vector3 = _arr_to_vec3(obj.get("pos", [0, 0, 0]))
	var radius: float = float(obj.get("radius", 4.0))
	if _player_ref.global_position.distance_to(target_pos) <= radius:
		_objective_idx += 1
		if _objective_idx >= objectives.size():
			_complete_active_mission()
		else:
			_emit_current_objective()
			_update_marker_position()


func _complete_active_mission() -> void:
	var mid: String = get_active_mission_id()
	var reward: int = int(_active_mission.get("reward_money", 0))
	GameState.add_money(reward)
	GameState.mark_mission_completed(mid)
	GameState.save_game()
	_active_mission = {}
	_update_marker_position()
	objective_updated.emit("Mission Passed! +₹%d" % reward)
	mission_completed.emit(mid, reward)


func _emit_current_objective() -> void:
	var objectives: Array = _active_mission.get("objectives", [])
	if _objective_idx >= objectives.size():
		return
	var prompt: String = str(objectives[_objective_idx].get("prompt", ""))
	var limit: float = float(_active_mission.get("time_limit", 0.0))
	if limit > 0.0:
		objective_updated.emit("%s (%.0fs)" % [prompt, maxf(0.0, _time_left)])
	else:
		objective_updated.emit(prompt)


func _update_marker_position() -> void:
	if _marker_mesh == null:
		return
	if not _active_mission.is_empty():
		var objectives: Array = _active_mission.get("objectives", [])
		if _objective_idx < objectives.size():
			_marker_mesh.global_position = _arr_to_vec3(objectives[_objective_idx].get("pos", [0, 0, 0])) + Vector3(0, 1.5, 0)
			_marker_mesh.visible = true
			return
	# Show next available mission start marker
	for m: Dictionary in _missions:
		var mid: String = str(m.get("id", ""))
		if not GameState.completed_missions.has(mid):
			_marker_mesh.global_position = _arr_to_vec3(m.get("start_pos", [0, 0, 0])) + Vector3(0, 1.5, 0)
			_marker_mesh.visible = true
			return
	_marker_mesh.visible = false


func _load_missions() -> void:
	_missions.clear()
	if not FileAccess.file_exists(missions_json_path):
		return
	var f: FileAccess = FileAccess.open(missions_json_path, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for m: Variant in (parsed as Dictionary).get("missions", []):
			if m is Dictionary:
				_missions.append(m as Dictionary)


func _create_marker_visual() -> void:
	_marker_mesh = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 0.75
	cyl.bottom_radius = 0.75
	cyl.height = 3.0
	_marker_mesh.mesh = cyl
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.68, 0.12, 0.65)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_marker_mesh.material_override = mat
	add_child(_marker_mesh)


func _arr_to_vec3(arr: Array) -> Vector3:
	if arr.size() < 3:
		return Vector3.ZERO
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
