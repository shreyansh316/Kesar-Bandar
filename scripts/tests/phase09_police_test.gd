extends Node3D

const WantedManager = preload("res://scripts/police/wanted_manager.gd")

@onready var wanted_mgr: WantedManager = $WantedManager
@onready var target_marker: Marker3D = $TargetMarker
@onready var wall: StaticBody3D = $Wall

var _all_ok: bool = true
var _step: int = 0
var _timer: float = 0.0
var _escaped_seen: bool = false


func _ready() -> void:
	GameState.money = 500
	GameState.set_wanted(0)
	wanted_mgr.escape_duration = 2.0
	wanted_mgr.set_target(target_marker)
	wanted_mgr.escaped_police.connect(func() -> void: _escaped_seen = true)
	print("[PHASE 09 TEST] Starting police & wanted verification...")


func _physics_process(delta: float) -> void:
	_timer += delta
	match _step:
		0:
			if _timer >= 0.1:
				# 0 witnesses -> no wanted level
				var zero_wit: bool = not wanted_mgr.report_crime(0, 1)
				var wit_ok: bool = wanted_mgr.report_crime(2, 2) and GameState.wanted_level == 2
				var spawned_ok: bool = wanted_mgr.get_active_police_count() == 4
				if not (zero_wit and wit_ok and spawned_ok):
					_all_ok = false
				print("[PHASE 09 TEST] Witnesses & Wanted 2: %s (lvl=%d units=%d)" % ["PASS" if (zero_wit and wit_ok and spawned_ok) else "FAIL", GameState.wanted_level, wanted_mgr.get_active_police_count()])
				# Move target behind wall & notify vehicle swap to test escape
				target_marker.global_position = Vector3(0, 0.1, 80.0)
				wall.global_position = Vector3(0, 2, 70.0)
				wanted_mgr.notify_vehicle_changed()
				_step = 1
				_timer = 0.0
		1:
			if _escaped_seen or _timer >= 3.0:
				var esc_ok: bool = _escaped_seen and GameState.wanted_level == 0
				if not esc_ok:
					_all_ok = false
				print("[PHASE 09 TEST] Break LOS Escape: %s (lvl=%d)" % ["PASS" if esc_ok else "FAIL", GameState.wanted_level])
				# Test busted penalty
				wanted_mgr.report_crime(1, 2)
				var before_money: int = GameState.money
				wanted_mgr._on_player_busted()
				var bust_ok: bool = GameState.wanted_level == 0 and GameState.money < before_money
				if not bust_ok:
					_all_ok = false
				print("[PHASE 09 TEST] Busted Money Penalty: %s (money=%d->%d)" % ["PASS" if bust_ok else "FAIL", before_money, GameState.money])
				print("[PHASE 09 TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "FAILED"))
				get_tree().quit(0 if _all_ok else 1)
