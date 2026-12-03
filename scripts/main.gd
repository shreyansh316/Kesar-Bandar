extends Node3D

const Area1District = preload("res://scripts/world/area1_district.gd")
const PedestrianManager = preload("res://scripts/npcs/pedestrian_manager.gd")
const TrafficManager = preload("res://scripts/vehicles/traffic_manager.gd")
const WantedManager = preload("res://scripts/police/wanted_manager.gd")
const MissionManager = preload("res://scripts/missions/mission_manager.gd")
const DialogueManager = preload("res://scripts/ui/dialogue_manager.gd")
const SideActivities = preload("res://scripts/world/side_activities.gd")
const WeatherAtmosphere = preload("res://scripts/world/weather_atmosphere.gd")
const GameMenus = preload("res://scripts/ui/game_menus.gd")
const BenchmarkRunner = preload("res://scripts/tools/benchmark_runner.gd")
const BugNoteLogger = preload("res://scripts/tools/bug_note_logger.gd")

@onready var ravi: CharacterBody3D = $Ravi
@onready var follow_camera: Node3D = $FollowCamera
@onready var mobile_hud: CanvasLayer = $MobileHUD
@onready var area1: Area1District = $Area1District
@onready var ped_mgr: PedestrianManager = $PedestrianManager
@onready var traffic_mgr: TrafficManager = $TrafficManager
@onready var wanted_mgr: WantedManager = $WantedManager
@onready var mission_mgr: MissionManager = $MissionManager
@onready var dialogue_mgr: DialogueManager = $DialogueManager
@onready var side_act: SideActivities = $SideActivities
@onready var weather: WeatherAtmosphere = $WeatherAtmosphere
@onready var game_menus: GameMenus = $GameMenus
@onready var bench_runner: BenchmarkRunner = $BenchmarkRunner
@onready var bench_focus: Marker3D = $BenchmarkFocus

var _active_vehicle: RaycastVehicle = null


func _ready() -> void:
	GameState.load_game()
	_apply_quality_setting(GameState.quality_level)
	ravi.global_position = area1.get_spawn_point()
	area1.set_focus_target(ravi)
	ped_mgr.set_focus_target(ravi)
	traffic_mgr.set_focus_target(ravi)
	wanted_mgr.set_target(ravi)
	mission_mgr.set_player_ref(ravi)
	weather.set_follow_target(ravi)
	follow_camera.set_target(ravi)

	GameState.money_changed.connect(mobile_hud.update_money)
	GameState.wanted_changed.connect(mobile_hud.update_wanted)
	mobile_hud.update_money(GameState.money)
	mobile_hud.update_wanted(GameState.wanted_level)
	wanted_mgr.busted_triggered.connect(_on_ravi_busted)
	wanted_mgr.escaped_police.connect(func() -> void: mobile_hud.show_feedback("ESCAPED POLICE"))
	mission_mgr.mission_started.connect(func(title: String) -> void: mobile_hud.show_feedback("MISSION: " + title))
	mission_mgr.objective_updated.connect(mobile_hud.update_mission_text)
	mission_mgr.mission_completed.connect(func(_id: String, rew: int) -> void: mobile_hud.show_feedback("PASSED +₹%d" % rew))
	mission_mgr.mission_failed.connect(func(_id: String, r: String) -> void: mobile_hud.show_feedback("FAILED: " + r))
	for node: Node in get_tree().get_nodes_in_group("vehicles"):
		if node is RaycastVehicle:
			var veh: RaycastVehicle = node
			veh.crash_occurred.connect(func(_spd: float) -> void: ped_mgr.notify_threat(veh.global_position))

	mobile_hud.move_input_changed.connect(ravi.set_move_input)
	mobile_hud.look_dragged.connect(follow_camera.apply_look_delta)
	mobile_hud.jump_pressed.connect(ravi.request_jump)
	mobile_hud.sprint_changed.connect(ravi.set_sprint)
	mobile_hud.action_pressed.connect(_on_action_pressed)
	mobile_hud.attack_pressed.connect(ravi.trigger_attack)
	mobile_hud.weapon_switch_pressed.connect(ravi.cycle_weapon)
	mobile_hud.exit_vehicle_pressed.connect(_exit_active_vehicle)
	mobile_hud.horn_pressed.connect(_on_horn_pressed)
	mobile_hud.camera_toggle_pressed.connect(follow_camera.toggle_vehicle_distance)
	mobile_hud.menu_pressed.connect(game_menus.toggle_menu)
	mobile_hud.bug_note_pressed.connect(_on_bug_note_pressed)
	game_menus.quality_changed.connect(_apply_quality_setting)
	game_menus.new_game_requested.connect(_on_new_game_requested)
	game_menus.benchmark_requested.connect(_on_benchmark_requested)
	bench_runner.benchmark_finished.connect(_on_benchmark_finished)
	game_menus.set_tuning_stats(($Taxi as RaycastVehicle).stats)

	ravi.health_changed.connect(mobile_hud.update_health)
	ravi.weapon_changed.connect(mobile_hud.update_weapon)
	ravi.gunfire_fired.connect(func(pos: Vector3) -> void:
		var witnesses: int = ped_mgr.notify_threat(pos)
		wanted_mgr.report_crime(witnesses, 1)
	)
	ravi.died.connect(_on_ravi_died)


func _physics_process(delta: float) -> void:
	if _active_vehicle == null:
		ravi.set_camera_yaw(follow_camera.get_yaw())
	else:
		side_act.check_stunt_jump(_active_vehicle, delta)
		var steer: float = mobile_hud.get_drive_steer()
		var throttle: float = mobile_hud.get_drive_throttle()
		var brake: float = mobile_hud.get_drive_brake()
		var handbrake: bool = mobile_hud.get_drive_handbrake()

		# PC keyboard fallback
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			steer -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			steer += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			throttle = 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			brake = 1.0
		if Input.is_key_pressed(KEY_SPACE):
			handbrake = true

		if GameState.auto_steer_assist and absf(steer) < 0.05 and throttle > 0.1:
			var yaw_err: float = angle_difference(_active_vehicle.global_rotation.y, follow_camera.get_yaw())
			steer = clampf(-yaw_err * 1.4, -0.5, 0.5)

		_active_vehicle.set_driving_inputs(clampf(steer, -1.0, 1.0), throttle, brake, handbrake)


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key_event: InputEventKey = event
		if key_event.keycode == KEY_E:
			if _active_vehicle == null:
				_on_action_pressed()
			else:
				_exit_active_vehicle()
		elif key_event.keycode == KEY_H:
			_on_horn_pressed()
		elif key_event.keycode == KEY_C:
			follow_camera.toggle_vehicle_distance()


func _on_action_pressed() -> void:
	if dialogue_mgr.is_playing():
		dialogue_mgr.advance_line()
		return
	if _active_vehicle == null:
		var nearest: RaycastVehicle = _find_nearest_enterable_vehicle()
		if nearest != null:
			_enter_vehicle(nearest)
			return
		if side_act.try_buy_food(ravi):
			return
		if mission_mgr.get_active_mission_id().is_empty():
			if mission_mgr.start_next_available_mission():
				return
	ravi.trigger_action()
	mobile_hud.show_feedback("ACTION")


func _find_nearest_enterable_vehicle() -> RaycastVehicle:
	var best: RaycastVehicle = null
	var best_dist: float = INF
	for node: Node in get_tree().get_nodes_in_group("vehicles"):
		if node is RaycastVehicle:
			var veh: RaycastVehicle = node
			if veh.can_enter(ravi.global_position):
				var d: float = veh.global_position.distance_to(ravi.global_position)
				if d < best_dist:
					best_dist = d
					best = veh
	return best


func _enter_vehicle(vehicle: RaycastVehicle) -> void:
	_active_vehicle = vehicle
	ravi.set_move_input(Vector2.ZERO)
	ravi.set_sprint(false)
	ravi.visible = false
	ravi.set_physics_process(false)
	ravi.process_mode = Node.PROCESS_MODE_DISABLED

	vehicle.set_occupied(true)
	game_menus.set_tuning_stats(vehicle.stats)
	wanted_mgr.notify_vehicle_changed()
	area1.set_focus_target(vehicle)
	ped_mgr.set_focus_target(vehicle)
	traffic_mgr.set_focus_target(vehicle)
	mission_mgr.set_player_ref(vehicle)
	follow_camera.set_target(vehicle)
	follow_camera.set_vehicle_mode(true)
	mobile_hud.set_driving_mode(true)
	var label: String = vehicle.stats.vehicle_name.to_upper() if vehicle.stats != null else "VEHICLE"
	mobile_hud.show_feedback(label)


func _exit_active_vehicle() -> void:
	if _active_vehicle == null:
		return
	var exit_pos: Vector3 = _active_vehicle.find_safe_exit_position()
	_active_vehicle.set_occupied(false)
	_active_vehicle = null

	ravi.global_position = exit_pos
	ravi.velocity = Vector3.ZERO
	ravi.process_mode = Node.PROCESS_MODE_INHERIT
	ravi.set_physics_process(true)
	ravi.visible = true
	area1.set_focus_target(ravi)
	ped_mgr.set_focus_target(ravi)
	traffic_mgr.set_focus_target(ravi)
	wanted_mgr.set_target(ravi)
	mission_mgr.set_player_ref(ravi)
	weather.set_follow_target(ravi)
	follow_camera.set_target(ravi)
	wanted_mgr.busted_triggered.connect(_on_ravi_busted)
	wanted_mgr.escaped_police.connect(func() -> void: mobile_hud.show_feedback("ESCAPED POLICE"))
	follow_camera.set_vehicle_mode(false)
	mobile_hud.set_driving_mode(false)
	mobile_hud.show_feedback("EXIT")


func _on_horn_pressed() -> void:
	if _active_vehicle != null:
		_active_vehicle.honk()


func _on_ravi_died() -> void:
	var penalty: int = GameState.apply_penalty(100)
	wanted_mgr.clear_wanted()
	mobile_hud.show_feedback("WASTED (-₹%d)" % penalty)
	get_tree().create_timer(1.5).timeout.connect(func() -> void:
		if _active_vehicle != null:
			_exit_active_vehicle()
		ravi.respawn(area1.get_spawn_point())
	)


func _on_ravi_busted() -> void:
	mobile_hud.show_feedback("BUSTED — RESPAWNING")
	if _active_vehicle != null:
		_exit_active_vehicle()
	ravi.respawn(area1.get_spawn_point())


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		GameState.save_game()


func _apply_quality_setting(level: int) -> void:
	var ped_caps: Array[int] = [12, 20, 30]
	var trf_caps: Array[int] = [6, 8, 12]
	var idx: int = clampi(level, 0, 2)
	ped_mgr.set_quality_cap(ped_caps[idx])
	traffic_mgr.set_active_cap(trf_caps[idx])


func _on_new_game_requested() -> void:
	GameState.money = 500
	GameState.completed_missions.clear()
	GameState.set_wanted(0)
	GameState.save_game()
	if _active_vehicle != null:
		_exit_active_vehicle()
	ravi.respawn(area1.get_spawn_point())


func _on_bug_note_pressed() -> void:
	var pos: Vector3 = _active_vehicle.global_position if _active_vehicle != null else ravi.global_position
	var veh_name: String = _active_vehicle.stats.vehicle_name if (_active_vehicle != null and _active_vehicle.stats != null) else "OnFoot"
	var mid: String = mission_mgr.get_active_mission_id()
	BugNoteLogger.append_note(pos, veh_name, mid, Engine.get_frames_per_second())
	mobile_hud.show_feedback("BUG NOTE SAVED")


func _on_benchmark_requested() -> void:
	var markers: Dictionary = area1.get_district_markers()
	var pts: Array[Vector3] = []
	for key: String in ["chawl_lane", "market_gali", "seafront", "station_road", "rajhans_talkies"]:
		if markers.has(key):
			pts.append(markers[key] as Vector3)
	area1.set_focus_target(bench_focus)
	ped_mgr.set_focus_target(bench_focus)
	traffic_mgr.set_focus_target(bench_focus)
	wanted_mgr.set_target(bench_focus)
	wanted_mgr.report_crime(2, 1)
	bench_runner.start_benchmark(pts, bench_focus)


func _on_benchmark_finished(summary_text: String) -> void:
	var target: Node3D = _active_vehicle if _active_vehicle != null else ravi
	area1.set_focus_target(target)
	ped_mgr.set_focus_target(target)
	traffic_mgr.set_focus_target(target)
	wanted_mgr.set_target(target)
	wanted_mgr.clear_wanted()
	game_menus.show_benchmark_summary(summary_text)
