class_name TrafficVehicle
extends CharacterBody3D

signal stuck_respawn_requested(vehicle: Node3D)

@export var cruise_speed: float = 10.5
@export var yield_distance: float = 7.5
@export var stop_distance: float = 4.0
@export var stuck_timeout: float = 4.5

@onready var front_sensor: RayCast3D = $FrontSensor
@onready var horn_player: AudioStreamPlayer3D = $HornPlayer
@onready var body_mesh: MeshInstance3D = $Visual/Body
@onready var col_shape: CollisionShape3D = $CollisionShape3D

var is_pooled_active: bool = false
var is_honking_recently: bool = false

var _waypoints: PackedVector3Array = PackedVector3Array()
var _wp_index: int = 0
var _horn_cooldown: float = 0.0
var _stuck_timer: float = 0.0
var _last_progress_pos: Vector3 = Vector3.ZERO
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity") as float

static var _cached_mats: Array[StandardMaterial3D] = []

const VARIANT_COLORS: Array[Color] = [
	Color(0.95, 0.76, 0.12, 1.0), # Taxi/Auto yellow
	Color(0.8, 0.14, 0.14, 1.0),  # Bus red
	Color(0.95, 0.5, 0.1, 1.0),   # Truck saffron
	Color(0.9, 0.86, 0.72, 1.0),  # Cream
]


func _ready() -> void:
	add_to_group("traffic_vehicles")
	if _cached_mats.is_empty():
		for col: Color in VARIANT_COLORS:
			var m: StandardMaterial3D = StandardMaterial3D.new()
			m.albedo_color = col
			_cached_mats.append(m)


func activate(waypoints: PackedVector3Array, start_idx: int, variant: int) -> void:
	_waypoints = waypoints
	_wp_index = start_idx % max(1, waypoints.size())
	is_pooled_active = true
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	col_shape.disabled = false

	global_position = _waypoints[_wp_index] + Vector3(0.0, 0.15, 0.0)
	var next_wp: Vector3 = _waypoints[(_wp_index + 1) % _waypoints.size()]
	var dir: Vector3 = (next_wp - global_position)
	dir.y = 0.0
	if dir.length_squared() > 0.01:
		rotation.y = atan2(-dir.x, -dir.z)

	_last_progress_pos = global_position
	_stuck_timer = 0.0
	_horn_cooldown = 0.0
	is_honking_recently = false

	if not _cached_mats.is_empty():
		body_mesh.set_surface_override_material(0, _cached_mats[variant % _cached_mats.size()])


func deactivate() -> void:
	is_pooled_active = false
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	col_shape.disabled = true


func _physics_process(delta: float) -> void:
	if not is_pooled_active or _waypoints.is_empty():
		return

	if _horn_cooldown > 0.0:
		_horn_cooldown -= delta
		if _horn_cooldown <= 0.0:
			is_honking_recently = false

	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	var target: Vector3 = _waypoints[_wp_index]
	var to_target: Vector3 = target - global_position
	to_target.y = 0.0
	if to_target.length() < 3.2:
		_wp_index = (_wp_index + 1) % _waypoints.size()
		target = _waypoints[_wp_index]
		to_target = target - global_position
		to_target.y = 0.0

	var target_speed: float = cruise_speed
	front_sensor.force_raycast_update()
	if front_sensor.is_colliding():
		var hit_dist: float = global_position.distance_to(front_sensor.get_collision_point())
		if hit_dist <= stop_distance:
			target_speed = 0.0
			_trigger_horn()
		elif hit_dist <= yield_distance:
			target_speed = cruise_speed * 0.35

	var desired_dir: Vector3 = to_target.normalized() if to_target.length_squared() > 0.01 else -global_transform.basis.z
	if desired_dir.length_squared() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(-desired_dir.x, -desired_dir.z), clampf(5.0 * delta, 0.0, 1.0))

	var desired_vel: Vector3 = desired_dir * target_speed
	velocity.x = move_toward(velocity.x, desired_vel.x, 14.0 * delta)
	velocity.z = move_toward(velocity.z, desired_vel.z, 14.0 * delta)
	move_and_slide()

	if global_position.distance_to(_last_progress_pos) > 0.35:
		_last_progress_pos = global_position
		_stuck_timer = 0.0
	else:
		_stuck_timer += delta
		if _stuck_timer >= stuck_timeout:
			_stuck_timer = 0.0
			stuck_respawn_requested.emit(self)


func _trigger_horn() -> void:
	if _horn_cooldown <= 0.0:
		_horn_cooldown = 2.5
		is_honking_recently = true
		if horn_player.stream != null:
			horn_player.play()
