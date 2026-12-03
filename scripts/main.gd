extends Node3D

const Area1District = preload("res://scripts/world/area1_district.gd")
const PedestrianManager = preload("res://scripts/npcs/pedestrian_manager.gd")
const TrafficManager = preload("res://scripts/vehicles/traffic_manager.gd")

@onready var ravi: CharacterBody3D = $Ravi
@onready var follow_camera: Node3D = $FollowCamera
@onready var mobile_hud: CanvasLayer = $MobileHUD
@onready var area1: Area1District = $Area1District
@onready var ped_mgr: PedestrianManager = $PedestrianManager
@onready var traffic_mgr: TrafficManager = $TrafficManager

var _active_vehicle: RaycastVehicle = null


func _ready() -> void:
	ravi.global_position = area1.get_spawn_point()
	area1.set_focus_target(ravi)
	ped_mgr.set_focus_target(ravi)
	traffic_mgr.set_focus_target(ravi)
	traffic_mgr.set_focus_target(ravi)
	follow_camera.set_target(ravi)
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

	ravi.health_changed.connect(mobile_hud.update_health)
	ravi.weapon_changed.connect(mobile_hud.update_weapon)
	ravi.gunfire_fired.connect(func(pos: Vector3) -> void: ped_mgr.notify_threat(pos))
	ravi.died.connect(_on_ravi_died)


func _physics_process(_delta: float) -> void:
	if _active_vehicle == null:
		ravi.set_camera_yaw(follow_camera.get_yaw())
	else:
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
	if _active_vehicle == null:
		var nearest: RaycastVehicle = _find_nearest_enterable_vehicle()
		if nearest != null:
			_enter_vehicle(nearest)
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
	area1.set_focus_target(vehicle)
	ped_mgr.set_focus_target(vehicle)
	traffic_mgr.set_focus_target(vehicle)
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
	follow_camera.set_target(ravi)
	follow_camera.set_vehicle_mode(false)
	mobile_hud.set_driving_mode(false)
	mobile_hud.show_feedback("EXIT")


func _on_horn_pressed() -> void:
	if _active_vehicle != null:
		_active_vehicle.honk()


func _on_ravi_died() -> void:
	mobile_hud.show_feedback("WASTED — RESPAWNING")
	get_tree().create_timer(1.5).timeout.connect(func() -> void:
		if _active_vehicle != null:
			_exit_active_vehicle()
		ravi.respawn(area1.get_spawn_point())
	)
