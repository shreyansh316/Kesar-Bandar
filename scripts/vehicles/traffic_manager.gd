class_name TrafficManager
extends Node3D

const TrafficVehicle = preload("res://scripts/vehicles/traffic_vehicle.gd")
const TRAFFIC_SCENE: PackedScene = preload("res://scenes/vehicles/traffic_vehicle.tscn")

@export var max_pool_size: int = 12
@export var active_cap: int = 8
@export var spawn_min_dist: float = 26.0
@export var spawn_max_dist: float = 135.0
@export var despawn_dist: float = 165.0

var _pool: Array[TrafficVehicle] = []
var _lanes: Array[PackedVector3Array] = []
var _focus_target: Node3D = null
var _spawn_timer: float = 0.0


func _ready() -> void:
	_build_area1_lanes()
	for i: int in range(max_pool_size):
		var tv: TrafficVehicle = TRAFFIC_SCENE.instantiate() as TrafficVehicle
		add_child(tv)
		tv.deactivate()
		tv.stuck_respawn_requested.connect(_on_vehicle_stuck)
		_pool.append(tv)


func set_focus_target(target: Node3D) -> void:
	_focus_target = target


func set_active_cap(cap: int) -> void:
	active_cap = clampi(cap, 0, max_pool_size)


func get_active_count() -> int:
	var c: int = 0
	for tv: TrafficVehicle in _pool:
		if tv.is_pooled_active:
			c += 1
	return c


func _build_area1_lanes() -> void:
	# Loop 1: Main arterial rectangle (Chawl -> Station -> Cinema -> Market -> Chawl)
	_lanes.append(PackedVector3Array([
		Vector3(-3.5, 0, 120),
		Vector3(-3.5, 0, -240),
		Vector3(160, 0, -240),
		Vector3(160, 0, 0),
		Vector3(3.5, 0, 0),
		Vector3(3.5, 0, 120),
	]))
	# Loop 2: Seafront - Chawl - Station loop
	_lanes.append(PackedVector3Array([
		Vector3(-220, 0, 140),
		Vector3(-220, 0, -240),
		Vector3(3.5, 0, -240),
		Vector3(3.5, 0, 0),
		Vector3(-220, 0, 0),
	]))


func _process(delta: float) -> void:
	if _focus_target == null:
		return
	_spawn_timer += delta
	if _spawn_timer < 0.6:
		return
	_spawn_timer = 0.0

	var focus_pos: Vector3 = _focus_target.global_position
	var active_count: int = 0
	for tv: TrafficVehicle in _pool:
		if tv.is_pooled_active:
			if tv.global_position.distance_to(focus_pos) > despawn_dist:
				tv.deactivate()
			else:
				active_count += 1

	while active_count < active_cap:
		if not _try_spawn_one(focus_pos):
			break
		active_count += 1


func _try_spawn_one(focus_pos: Vector3) -> bool:
	for tv: TrafficVehicle in _pool:
		if not tv.is_pooled_active:
			var lane: PackedVector3Array = _lanes[randi() % _lanes.size()]
			var wp_idx: int = randi() % lane.size()
			var pos: Vector3 = lane[wp_idx]
			var dist: float = pos.distance_to(focus_pos)
			if dist < spawn_min_dist or dist > spawn_max_dist:
				pos = focus_pos + Vector3(randf_range(spawn_min_dist, 65.0) * (1.0 if randf() > 0.5 else -1.0), 0.0, 0.0)
				lane = PackedVector3Array([pos, pos + Vector3(0, 0, -90), pos + Vector3(45, 0, -90), pos + Vector3(45, 0, 0)])
				wp_idx = 0
			tv.activate(lane, wp_idx, randi() % 4)
			return true
	return false


func _on_vehicle_stuck(vehicle: Node3D) -> void:
	if vehicle is TrafficVehicle:
		var tv: TrafficVehicle = vehicle
		tv.deactivate()
