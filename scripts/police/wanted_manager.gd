class_name WantedManager
extends Node3D

signal busted_triggered
signal escaped_police

const PoliceUnit = preload("res://scripts/npcs/police_unit.gd")
const POLICE_SCENE: PackedScene = preload("res://scenes/npcs/police_unit.tscn")

@export var max_units: int = 6
@export var escape_duration: float = 12.0

var _pool: Array[PoliceUnit] = []
var _target: Node3D = null
var _escape_timer: float = 0.0
var _vehicle_swapped_hidden: bool = false


func _ready() -> void:
	for i: int in range(max_units):
		var pu: PoliceUnit = POLICE_SCENE.instantiate() as PoliceUnit
		add_child(pu)
		pu.deactivate()
		pu.player_busted.connect(_on_player_busted)
		_pool.append(pu)


func set_target(target_node: Node3D) -> void:
	_target = target_node


func report_crime(witness_count: int, severity: int = 1) -> bool:
	if witness_count <= 0:
		return false
	var next_lvl: int = mini(3, GameState.wanted_level + maxi(1, severity))
	GameState.set_wanted(next_lvl)
	_escape_timer = 0.0
	_sync_police_count()
	return true


func notify_vehicle_changed() -> void:
	if GameState.wanted_level > 0 and not any_police_has_los():
		_vehicle_swapped_hidden = true


func clear_wanted() -> void:
	GameState.set_wanted(0)
	_escape_timer = 0.0
	_vehicle_swapped_hidden = false
	for pu: PoliceUnit in _pool:
		pu.deactivate()


func any_police_has_los() -> bool:
	for pu: PoliceUnit in _pool:
		if pu.is_active and pu.has_los:
			return true
	return false


func get_active_police_count() -> int:
	var c: int = 0
	for pu: PoliceUnit in _pool:
		if pu.is_active:
			c += 1
	return c


func _process(delta: float) -> void:
	if GameState.wanted_level <= 0 or _target == null:
		return

	_sync_police_count()
	if any_police_has_los():
		_escape_timer = 0.0
	else:
		var rate: float = 2.0 if _vehicle_swapped_hidden else 1.0
		_escape_timer += delta * rate
		if _escape_timer >= escape_duration:
			clear_wanted()
			escaped_police.emit()


func _sync_police_count() -> void:
	if _target == null:
		return
	var desired: int = GameState.wanted_level * 2
	var active: int = get_active_police_count()
	var idx: int = 0
	while active < desired and idx < _pool.size():
		var pu: PoliceUnit = _pool[idx]
		idx += 1
		if not pu.is_active:
			var angle: float = randf_range(0.0, TAU)
			var pos: Vector3 = _target.global_position + Vector3(cos(angle) * 32.0, 0.1, sin(angle) * 32.0)
			var as_veh: bool = GameState.wanted_level >= 2 and (idx % 2 == 0)
			pu.activate(pos, _target, as_veh)
			active += 1


func _on_player_busted() -> void:
	if GameState.wanted_level <= 0:
		return
	var penalty: int = 100 * GameState.wanted_level
	GameState.apply_penalty(penalty)
	clear_wanted()
	busted_triggered.emit()
