class_name WeatherAtmosphere
extends Node3D

@export var time_of_day: float = 17.5 # 24h clock (evening coastal light)
@export var cycle_speed_hours_per_sec: float = 0.03
@export var sun_light_path: NodePath
@export var world_env_path: NodePath

var is_raining: bool = false

var _sun: DirectionalLight3D = null
var _env: WorldEnvironment = null
var _rain_particles: CPUParticles3D = null
var _follow_target: Node3D = null


func _ready() -> void:
	if not sun_light_path.is_empty():
		_sun = get_node_or_null(sun_light_path) as DirectionalLight3D
	if not world_env_path.is_empty():
		_env = get_node_or_null(world_env_path) as WorldEnvironment
	_create_rain_particles()
	_apply_time_of_day()


func set_follow_target(target: Node3D) -> void:
	_follow_target = target


func set_rain(active: bool) -> void:
	is_raining = active
	if _rain_particles != null:
		_rain_particles.emitting = active
	AudioManager.set_rain_active(active)


func _process(delta: float) -> void:
	time_of_day = fmod(time_of_day + delta * cycle_speed_hours_per_sec, 24.0)
	_apply_time_of_day()
	if _follow_target != null and _rain_particles != null:
		_rain_particles.global_position = _follow_target.global_position + Vector3(0.0, 9.0, 0.0)


func _apply_time_of_day() -> void:
	var day_angle: float = ((time_of_day - 6.0) / 24.0) * TAU
	var sun_elev: float = sin(day_angle)
	var is_day: bool = sun_elev > -0.05

	if _sun != null:
		_sun.rotation.x = -clampf(sun_elev * 1.2, -0.4, 1.35)
		_sun.light_energy = clampf(0.25 + maxf(0.0, sun_elev) * 1.0, 0.25, 1.25)
		_sun.light_color = Color(1.0, 0.92, 0.8) if is_day else Color(0.55, 0.65, 0.92)

	if _env != null and _env.environment != null:
		var fog_col: Color
		if sun_elev > 0.35:
			fog_col = Color(0.68, 0.82, 0.94) # Crisp bright day
		elif is_day:
			fog_col = Color(0.92, 0.68, 0.45) # Warm golden coastal evening
		else:
			fog_col = Color(0.09, 0.13, 0.24) # Deep coastal night
		if is_raining:
			fog_col = fog_col.lerp(Color(0.32, 0.38, 0.46), 0.55)
		_env.environment.fog_light_color = fog_col
		if _env.environment.sky != null and _env.environment.sky.sky_material is ProceduralSkyMaterial:
			var sky_mat: ProceduralSkyMaterial = _env.environment.sky.sky_material as ProceduralSkyMaterial
			sky_mat.sky_horizon_color = fog_col
			sky_mat.sky_top_color = Color(0.22, 0.52, 0.85) if sun_elev > 0.35 else (Color(0.24, 0.45, 0.72) if is_day else Color(0.04, 0.06, 0.14))


func _create_rain_particles() -> void:
	_rain_particles = CPUParticles3D.new()
	_rain_particles.amount = 140
	_rain_particles.lifetime = 0.9
	_rain_particles.emitting = false
	_rain_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain_particles.emission_box_extents = Vector3(14.0, 1.0, 14.0)
	_rain_particles.direction = Vector3(0.1, -1.0, 0.0)
	_rain_particles.initial_velocity_min = 14.0
	_rain_particles.initial_velocity_max = 18.0
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3(0.03, 0.45, 0.03)
	_rain_particles.mesh = mesh
	add_child(_rain_particles)
