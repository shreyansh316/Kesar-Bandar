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
var _checkpoint_idx: int = 0
var _checkpoint_player_pos: Vector3 = Vector3.ZERO
var _time_left: float = 0.0
var _obj_progress: float = 0.0
var _player_ref: Node3D = null
var _dialogue_ref: Node = null
var _wanted_ref: Node = null
var _marker_mesh: MeshInstance3D = null
var _chase_target: MeshInstance3D = null
var _chase_pos: Vector3 = Vector3.ZERO
var _chase_goal: Vector3 = Vector3.ZERO


func _ready() -> void:
	_load_missions()
	_create_marker_visual()
	_update_marker_position()


func set_player_ref(node: Node3D) -> void:
	_player_ref = node


func set_dialogue_manager(dm: Node) -> void:
	_dialogue_ref = dm


func set_wanted_manager(wm: Node) -> void:
	_wanted_ref = wm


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
	return _begin_mission_at(mission_id, 0, true)


func retry_last_mission() -> bool:
	if _last_mission_id.is_empty():
		return false
	return start_mission(_last_mission_id)


func retry_from_checkpoint() -> bool:
	if _last_mission_id.is_empty():
		return false
	var ok: bool = _begin_mission_at(_last_mission_id, _checkpoint_idx, false)
	if ok and _player_ref != null and _checkpoint_idx > 0:
		_player_ref.global_position = _checkpoint_player_pos
	return ok


func _begin_mission_at(mission_id: String, start_idx: int, reset_checkpoint: bool) -> bool:
	for m: Dictionary in _missions:
		if str(m.get("id", "")) == mission_id:
			_clear_chase_target()
			_active_mission = m
			_last_mission_id = mission_id
			var objectives: Array = m.get("objectives", [])
			_objective_idx = clampi(start_idx, 0, maxi(0, objectives.size() - 1))
			if reset_checkpoint:
				_checkpoint_idx = 0
				_checkpoint_player_pos = _arr_to_vec3(m.get("start_pos", [0, 0, 0]))
			_time_left = float(m.get("time_limit", 0.0))
			_obj_progress = 0.0
			_setup_current_objective()
			mission_started.emit(str(m.get("title", mission_id)))
			_emit_current_objective()
			_update_marker_position()
			if reset_checkpoint:
				_trigger_intro_dialogue(m)
				_trigger_wanted_pressure(m)
			return true
	return false


func fail_active_mission(reason: String) -> void:
	if _active_mission.is_empty():
		return
	var mid: String = get_active_mission_id()
	_clear_chase_target()
	_active_mission = {}
	_obj_progress = 0.0
	_update_marker_position()
	objective_updated.emit("FAILED: %s" % reason)
	mission_failed.emit(mid, reason)


func skip_active_mission() -> void:
	if _active_mission.is_empty():
		return
	_complete_active_mission()


func _process(delta: float) -> void:
	if get_tree() != null and get_tree().paused:
		return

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

	var objectives: Array = _active_mission.get("objectives", [])
	if _objective_idx >= objectives.size():
		return
	var obj: Dictionary = objectives[_objective_idx]
	var obj_type: String = str(obj.get("type", "reach"))
	var target_pos: Vector3 = _arr_to_vec3(obj.get("pos", [0, 0, 0]))
	var radius: float = float(obj.get("radius", 4.0))

	match obj_type:
		"chase":
			var speed: float = float(obj.get("speed", 9.0))
			var escape_dist: float = float(obj.get("escape_dist", 95.0))
			var to_goal: Vector3 = _chase_goal - _chase_pos
			to_goal.y = 0.0
			if to_goal.length() > 0.5:
				_chase_pos += to_goal.normalized() * minf(speed * delta, to_goal.length())
			if _chase_target != null:
				_chase_target.global_position = _chase_pos + Vector3(0.0, 0.8, 0.0)
			var dist_to_thief: float = _player_ref.global_position.distance_to(_chase_pos)
			if dist_to_thief > escape_dist:
				fail_active_mission("Thief Escaped")
				return
			if dist_to_thief <= radius or _player_ref.global_position.distance_to(_chase_goal) <= radius:
				_advance_objective(objectives)
		"survive":
			var duration: float = float(obj.get("duration", 4.0))
			if _player_ref.global_position.distance_to(target_pos) <= radius:
				_obj_progress += delta
				if _obj_progress >= duration:
					_advance_objective(objectives)
		"sabotage":
			var hold_time: float = float(obj.get("hold_time", 1.2))
			if _player_ref.global_position.distance_to(target_pos) <= radius:
				_obj_progress += delta
				if _obj_progress >= hold_time:
					_advance_objective(objectives)
			else:
				_obj_progress = maxf(0.0, _obj_progress - delta * 0.5)
		_:
			if _player_ref.global_position.distance_to(target_pos) <= radius:
				_advance_objective(objectives)

	if limit > 0.0 and not _active_mission.is_empty():
		_emit_current_objective()


func _advance_objective(objectives: Array) -> void:
	_clear_chase_target()
	_obj_progress = 0.0
	_objective_idx += 1
	if _objective_idx >= objectives.size():
		_complete_active_mission()
	else:
		var next_obj: Dictionary = objectives[_objective_idx]
		if bool(next_obj.get("checkpoint", false)) or _objective_idx > _checkpoint_idx:
			_checkpoint_idx = _objective_idx
			if _player_ref != null:
				_checkpoint_player_pos = _player_ref.global_position
		_setup_current_objective()
		_emit_current_objective()
		_update_marker_position()


func _complete_active_mission() -> void:
	var mid: String = get_active_mission_id()
	var reward: int = int(_active_mission.get("reward_money", 0))
	_clear_chase_target()
	GameState.add_money(reward)
	GameState.mark_mission_completed(mid)
	GameState.save_game()
	_active_mission = {}
	_obj_progress = 0.0
	_update_marker_position()
	objective_updated.emit("Mission Passed! +₹%d" % reward)
	mission_completed.emit(mid, reward)


func _setup_current_objective() -> void:
	_clear_chase_target()
	if _active_mission.is_empty():
		return
	var objectives: Array = _active_mission.get("objectives", [])
	if _objective_idx >= objectives.size():
		return
	var obj: Dictionary = objectives[_objective_idx]
	if str(obj.get("type", "reach")) == "chase":
		_chase_pos = _arr_to_vec3(obj.get("start", [150.0, 0.1, -75.0]))
		_chase_goal = _arr_to_vec3(obj.get("pos", [160.0, 0.1, -140.0]))
		_chase_target = MeshInstance3D.new()
		var box: BoxMesh = BoxMesh.new()
		box.size = Vector3(1.4, 1.5, 2.5)
		_chase_target.mesh = box
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = Color(0.95, 0.78, 0.12, 1.0)
		_chase_target.material_override = mat
		add_child(_chase_target)
		_chase_target.global_position = _chase_pos + Vector3(0.0, 0.8, 0.0)


func _clear_chase_target() -> void:
	if _chase_target != null and is_instance_valid(_chase_target):
		_chase_target.queue_free()
	_chase_target = null


func _trigger_intro_dialogue(m: Dictionary) -> void:
	if _dialogue_ref == null or not _dialogue_ref.has_method("play_sequence"):
		return
	var seq_id: String = str(m.get("intro_sequence", ""))
	if seq_id.is_empty():
		var mid: String = str(m.get("id", ""))
		if not mid.is_empty():
			seq_id = mid.split("_")[0] + "_intro"
	if not seq_id.is_empty():
		_dialogue_ref.call("play_sequence", seq_id)


func _trigger_wanted_pressure(m: Dictionary) -> void:
	var pressure: int = int(m.get("wanted_pressure", 0))
	if pressure > 0 and _wanted_ref != null and _wanted_ref.has_method("report_crime"):
		_wanted_ref.call("report_crime", pressure, pressure)


func get_checkpoint_index() -> int:
	return _checkpoint_idx


func get_objective_index() -> int:
	return _objective_idx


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
