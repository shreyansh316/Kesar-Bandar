class_name PedestrianManager
extends Node3D

const PEDESTRIAN_SCENE: PackedScene = preload("res://scenes/npcs/pedestrian.tscn")

enum Quality { LOW = 12, MEDIUM = 20, HIGH = 30 }

@export var max_pool_size: int = 30
@export var active_cap: int = Quality.MEDIUM
@export var spawn_min_dist: float = 16.0
@export var spawn_max_dist: float = 75.0
@export var despawn_dist: float = 95.0
@export var threat_radius: float = 28.0

var _pool: Array[Pedestrian] = []
var _focus_target: Node3D = null
var _spawn_timer: float = 0.0


func _ready() -> void:
	for i: int in range(max_pool_size):
		var ped: Pedestrian = PEDESTRIAN_SCENE.instantiate() as Pedestrian
		add_child(ped)
		ped.deactivate()
		_pool.append(ped)


func set_focus_target(target: Node3D) -> void:
	_focus_target = target


func set_quality_cap(cap: int) -> void:
	active_cap = clampi(cap, 0, max_pool_size)
	_enforce_cap()


func get_active_count() -> int:
	var count: int = 0
	for ped: Pedestrian in _pool:
		if ped.is_pooled_active:
			count += 1
	return count


func notify_threat(threat_pos: Vector3) -> int:
	var alerted: int = 0
	for ped: Pedestrian in _pool:
		if ped.is_pooled_active and ped.state != Pedestrian.State.DEAD:
			if ped.global_position.distance_to(threat_pos) <= threat_radius:
				ped.react_to_threat(threat_pos)
				alerted += 1
	return alerted


func _process(delta: float) -> void:
	if _focus_target == null:
		return
	_spawn_timer += delta
	if _spawn_timer < 0.4:
		return
	_spawn_timer = 0.0

	var focus_pos: Vector3 = _focus_target.global_position
	var active_count: int = 0
	for ped: Pedestrian in _pool:
		if ped.is_pooled_active:
			if ped.global_position.distance_to(focus_pos) > despawn_dist:
				ped.deactivate()
			else:
				active_count += 1

	var nav_map: RID = get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(nav_map) == 0:
		return

	while active_count < active_cap:
		var spawned: bool = _try_spawn_one(focus_pos, nav_map)
		if not spawned:
			break
		active_count += 1


func _try_spawn_one(focus_pos: Vector3, nav_map: RID) -> bool:
	for ped: Pedestrian in _pool:
		if not ped.is_pooled_active:
			var nav_pos: Vector3 = Vector3.ZERO
			var found_clear: bool = false
			for _attempt: int in range(6):
				var angle: float = randf_range(0.0, TAU)
				var dist: float = randf_range(spawn_min_dist, spawn_max_dist)
				var raw: Vector3 = focus_pos + Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)
				nav_pos = NavigationServer3D.map_get_closest_point(nav_map, raw)
				var too_close: bool = false
				for other: Pedestrian in _pool:
					if other.is_pooled_active and other.global_position.distance_squared_to(nav_pos) < 4.0:
						too_close = true
						break
				if not too_close:
					found_clear = true
					break
			if not found_clear and nav_pos == Vector3.ZERO:
				nav_pos = NavigationServer3D.map_get_closest_point(nav_map, focus_pos + Vector3(spawn_min_dist, 0.0, 0.0))
			var role_idx: int = randi() % 5
			ped.activate(nav_pos, randi() % 16, role_idx as Pedestrian.BehaviorRole)
			return true
	return false


func _enforce_cap() -> void:
	var active: int = 0
	for ped: Pedestrian in _pool:
		if ped.is_pooled_active:
			active += 1
			if active > active_cap:
				ped.deactivate()
