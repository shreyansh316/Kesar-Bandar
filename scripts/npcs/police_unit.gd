class_name PoliceUnit
extends CharacterBody3D

signal player_busted

@export var foot_speed: float = 4.5
@export var vehicle_speed: float = 13.5
@export var max_health: float = 60.0

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var los_ray: RayCast3D = $LOSRay
@onready var body_mesh: MeshInstance3D = $Visual/Body
@onready var col_shape: CollisionShape3D = $CollisionShape3D

var is_vehicle_unit: bool = false
var is_active: bool = false
var health: float = 60.0
var last_known_pos: Vector3 = Vector3.ZERO
var has_los: bool = false

var _target: Node3D = null
var _attack_cooldown: float = 0.0
var _bust_timer: float = 0.0
var _stuck_timer: float = 0.0
var _last_progress_pos: Vector3 = Vector3.ZERO
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity") as float


func _ready() -> void:
	add_to_group("police")


func activate(pos: Vector3, target_node: Node3D, as_vehicle: bool) -> void:
	is_active = true
	is_vehicle_unit = as_vehicle
	_target = target_node
	health = max_health * (2.0 if as_vehicle else 1.0)
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	col_shape.disabled = false
	global_position = pos
	last_known_pos = target_node.global_position if target_node != null else pos
	_last_progress_pos = pos
	_stuck_timer = 0.0
	_bust_timer = 0.0

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.25, 0.55, 1.0) if as_vehicle else Color(0.62, 0.52, 0.34, 1.0) # Khaki officer / Blue-white jeep
	body_mesh.set_surface_override_material(0, mat)
	body_mesh.scale = Vector3(1.8, 1.1, 2.8) if as_vehicle else Vector3.ONE
	nav_agent.max_speed = vehicle_speed if as_vehicle else foot_speed


func deactivate() -> void:
	is_active = false
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	col_shape.disabled = true


func take_damage(amount: float) -> void:
	if not is_active:
		return
	health -= amount
	if health <= 0.0:
		deactivate()


func _physics_process(delta: float) -> void:
	if not is_active or _target == null:
		return
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta

	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	var dist: float = global_position.distance_to(_target.global_position)
	has_los = _check_los(_target.global_position)
	if has_los or dist <= 16.0:
		last_known_pos = _target.global_position

	nav_agent.target_position = last_known_pos
	var next_pos: Vector3 = nav_agent.get_next_path_position()
	var dir: Vector3 = next_pos - global_position
	dir.y = 0.0
	var spd: float = vehicle_speed if is_vehicle_unit else foot_speed
	if dir.length_squared() > 0.04:
		var n: Vector3 = dir.normalized()
		velocity.x = n.x * spd
		velocity.z = n.z * spd
		rotation.y = lerp_angle(rotation.y, atan2(-n.x, -n.z), 0.2)
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	move_and_slide()

	# Attack or Bust when close
	if dist <= 2.3:
		_bust_timer += delta
		if _bust_timer >= 1.4:
			_bust_timer = 0.0
			player_busted.emit()
	else:
		_bust_timer = maxf(0.0, _bust_timer - delta)

	if has_los and dist <= 14.0 and _attack_cooldown <= 0.0:
		_attack_cooldown = 1.6
		if _target.has_method("take_damage"):
			_target.call("take_damage", 8.0)

	# Stuck recovery
	if global_position.distance_to(_last_progress_pos) > 0.35:
		_last_progress_pos = global_position
		_stuck_timer = 0.0
	else:
		_stuck_timer += delta
		if _stuck_timer >= 3.0:
			_stuck_timer = 0.0
			global_position += Vector3(randf_range(-3.0, 3.0), 0.2, randf_range(-3.0, 3.0))


func _check_los(target_pos: Vector3) -> bool:
	var origin: Vector3 = global_position + Vector3(0.0, 1.3, 0.0)
	var dest: Vector3 = target_pos + Vector3(0.0, 1.1, 0.0)
	if origin.distance_to(dest) > 45.0:
		return false
	los_ray.global_position = origin
	los_ray.target_position = los_ray.to_local(dest)
	los_ray.force_raycast_update()
	return not los_ray.is_colliding()
