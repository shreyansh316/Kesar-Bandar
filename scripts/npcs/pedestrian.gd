class_name Pedestrian
extends CharacterBody3D

signal died(ped: Node3D)

enum State { IDLE, WALK, RUN, REACT, TALK, FLEE, DEAD }
enum BehaviorRole { STROLLER, CHAI_STALL, BARGAINING, CHATTING_PAIR, HAWKER }

@export var walk_speed: float = 1.9
@export var run_speed: float = 4.4
@export var max_health: float = 40.0

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var visual: Node3D = $Visual
@onready var torso_mesh: MeshInstance3D = $Visual/Torso
@onready var left_leg: Node3D = $Visual/LeftLeg
@onready var right_leg: Node3D = $Visual/RightLeg
@onready var left_arm: Node3D = $Visual/LeftArm
@onready var right_arm: Node3D = $Visual/RightArm
@onready var col_shape: CollisionShape3D = $CollisionShape3D

var state: State = State.IDLE
var role: BehaviorRole = BehaviorRole.STROLLER
var health: float = 40.0
var is_pooled_active: bool = false

var _state_timer: float = 0.0
var _threat_pos: Vector3 = Vector3.ZERO
var _stuck_timer: float = 0.0
var _last_progress_pos: Vector3 = Vector3.ZERO
var _roam_origin: Vector3 = Vector3.ZERO
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity") as float

var _shirt_mat: StandardMaterial3D = null

const SHIRT_COLORS: Array[Color] = [
	Color(0.92, 0.48, 0.16, 1.0),
	Color(0.22, 0.62, 0.68, 1.0),
	Color(0.85, 0.78, 0.25, 1.0),
	Color(0.78, 0.24, 0.34, 1.0),
	Color(0.92, 0.9, 0.84, 1.0),
	Color(0.26, 0.34, 0.68, 1.0),
	Color(0.36, 0.54, 0.28, 1.0),
	Color(0.86, 0.42, 0.48, 1.0),
]


func _ready() -> void:
	add_to_group("pedestrians")
	nav_agent.velocity_computed.connect(_on_nav_velocity_computed)
	_shirt_mat = StandardMaterial3D.new()
	torso_mesh.set_surface_override_material(0, _shirt_mat)


func activate(spawn_pos: Vector3, variant_idx: int, assigned_role: BehaviorRole) -> void:
	is_pooled_active = true
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	col_shape.disabled = false
	visual.rotation = Vector3.ZERO
	health = max_health
	role = assigned_role
	global_position = spawn_pos
	_roam_origin = spawn_pos
	_last_progress_pos = spawn_pos
	_stuck_timer = 0.0

	if _shirt_mat != null:
		_shirt_mat.albedo_color = SHIRT_COLORS[variant_idx % SHIRT_COLORS.size()]

	if role == BehaviorRole.CHATTING_PAIR or role == BehaviorRole.BARGAINING:
		_enter_state(State.TALK, randf_range(2.5, 5.0))
	elif role == BehaviorRole.CHAI_STALL:
		_enter_state(State.IDLE, randf_range(2.0, 4.5))
	else:
		_pick_new_walk_target()


func deactivate() -> void:
	is_pooled_active = false
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	col_shape.disabled = true


func react_to_threat(threat_pos: Vector3) -> void:
	if not is_pooled_active or state == State.DEAD:
		return
	_threat_pos = threat_pos
	_enter_state(State.REACT, 0.45)


func take_damage(amount: float) -> void:
	if not is_pooled_active or state == State.DEAD:
		return
	health -= amount
	if health <= 0.0:
		_enter_state(State.DEAD, 4.0)
		col_shape.disabled = true
		visual.rotation.x = deg_to_rad(88.0)
		died.emit(self)
	else:
		react_to_threat(global_position + Vector3.FORWARD)


func _enter_state(new_state: State, duration: float) -> void:
	state = new_state
	_state_timer = duration
	match state:
		State.WALK:
			nav_agent.max_speed = walk_speed
		State.RUN, State.FLEE:
			nav_agent.max_speed = run_speed
		_:
			nav_agent.max_speed = 0.0


func _pick_new_walk_target() -> void:
	var nav_map: RID = get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(nav_map) == 0:
		_enter_state(State.IDLE, 1.0)
		return
	var offset: Vector3 = Vector3(randf_range(-24.0, 24.0), 0.0, randf_range(-24.0, 24.0))
	var target: Vector3 = NavigationServer3D.map_get_closest_point(nav_map, _roam_origin + offset)
	nav_agent.target_position = target
	_enter_state(State.WALK, randf_range(5.0, 10.0))


func _pick_flee_target() -> void:
	var away: Vector3 = (global_position - _threat_pos)
	away.y = 0.0
	if away.length_squared() < 0.01:
		away = Vector3(1.0, 0.0, 0.0)
	var raw_target: Vector3 = global_position + away.normalized() * 28.0
	var nav_map: RID = get_world_3d().navigation_map
	nav_agent.target_position = NavigationServer3D.map_get_closest_point(nav_map, raw_target)
	_enter_state(State.FLEE, 5.0)


func _physics_process(delta: float) -> void:
	if not is_pooled_active:
		return

	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	_state_timer -= delta

	match state:
		State.IDLE, State.TALK:
			velocity.x = 0.0
			velocity.z = 0.0
			if _state_timer <= 0.0:
				_pick_new_walk_target()
		State.REACT:
			velocity.x = 0.0
			velocity.z = 0.0
			var look_dir: Vector3 = _threat_pos - global_position
			look_dir.y = 0.0
			if look_dir.length_squared() > 0.01:
				visual.rotation.y = atan2(-look_dir.x, -look_dir.z)
			if _state_timer <= 0.0:
				_pick_flee_target()
		State.WALK, State.RUN, State.FLEE:
			if nav_agent.is_navigation_finished() or _state_timer <= 0.0:
				if state == State.FLEE:
					_enter_state(State.IDLE, 2.0)
				else:
					_enter_state(State.IDLE if role != BehaviorRole.CHATTING_PAIR else State.TALK, randf_range(1.5, 3.5))
			else:
				var next_pos: Vector3 = nav_agent.get_next_path_position()
				var desired: Vector3 = (next_pos - global_position)
				desired.y = 0.0
				var spd: float = run_speed if (state == State.RUN or state == State.FLEE) else walk_speed
				var desired_vel: Vector3 = desired.normalized() * spd if desired.length_squared() > 0.01 else Vector3.ZERO
				nav_agent.set_velocity(desired_vel)
				_check_stuck(delta)
		State.DEAD:
			velocity.x = 0.0
			velocity.z = 0.0
			if _state_timer <= 0.0:
				deactivate()

	move_and_slide()
	var spd_2d: float = Vector2(velocity.x, velocity.z).length()
	if spd_2d > 0.25 and state != State.DEAD:
		var swing: float = sin(Time.get_ticks_msec() * 0.008) * 0.55
		left_leg.rotation.x = swing
		right_leg.rotation.x = -swing
	else:
		left_leg.rotation.x = 0.0
		right_leg.rotation.x = 0.0
	if state == State.REACT or state == State.FLEE:
		left_arm.rotation.x = -1.55
		right_arm.rotation.x = -1.55
	else:
		left_arm.rotation.x = -left_leg.rotation.x * 0.65
		right_arm.rotation.x = -right_leg.rotation.x * 0.65


func _on_nav_velocity_computed(safe_velocity: Vector3) -> void:
	if state == State.WALK or state == State.RUN or state == State.FLEE:
		velocity.x = safe_velocity.x
		velocity.z = safe_velocity.z
		if Vector2(safe_velocity.x, safe_velocity.z).length_squared() > 0.04:
			visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-safe_velocity.x, -safe_velocity.z), 0.2)


func _check_stuck(delta: float) -> void:
	if global_position.distance_to(_last_progress_pos) > 0.3:
		_last_progress_pos = global_position
		_stuck_timer = 0.0
	else:
		_stuck_timer += delta
		if _stuck_timer >= 2.2:
			_stuck_timer = 0.0
			_pick_new_walk_target()
