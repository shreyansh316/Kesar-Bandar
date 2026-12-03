extends Node3D

const Pedestrian = preload("res://scripts/npcs/pedestrian.gd")

@onready var ravi: CharacterBody3D = $Ravi
@onready var ped: Pedestrian = $Pedestrian

var _all_ok: bool = true
var _gunfire_seen: bool = false
var _died_seen: bool = false
var _step: int = 0
var _timer: float = 0.0


func _ready() -> void:
	ravi.gunfire_fired.connect(func(_p: Vector3) -> void: _gunfire_seen = true)
	ravi.died.connect(func() -> void: _died_seen = true)
	ped.activate(Vector3(0, 0.1, -1.6), 0, Pedestrian.BehaviorRole.STROLLER)
	print("[PHASE 08 TEST] Starting combat verification...")


func _physics_process(delta: float) -> void:
	_timer += delta
	if _step == 0 and _timer >= 0.05:
		_step = 1
		var hit1: bool = ravi.trigger_attack()
		var melee_ok: bool = hit1 and ped.health < 40.0
		if not melee_ok:
			_all_ok = false
		print("[PHASE 08 TEST] Melee Hit: %s (ped_hp=%.1f)" % ["PASS" if melee_ok else "FAIL", ped.health])

		ravi.cycle_weapon()
		var bat_ok: bool = ravi.get_current_weapon().weapon_name == "Cricket Bat"
		ravi.cycle_weapon()
		var gun_ok: bool = ravi.get_current_weapon().weapon_name == "Country Pistol"
		if not (bat_ok and gun_ok):
			_all_ok = false
		print("[PHASE 08 TEST] Weapon Switch: %s (%s)" % ["PASS" if (bat_ok and gun_ok) else "FAIL", ravi.get_current_weapon().weapon_name])

		ped.global_position = Vector3(0, 0.1, -10.0)
		var ammo_before: int = ravi.get_current_ammo()
		ravi._attack_cooldown = 0.0
		ravi.trigger_attack()
		var ammo_after: int = ravi.get_current_ammo()
		var auto_aim_ok: bool = _gunfire_seen and ammo_after == ammo_before - 1 and ped.state == Pedestrian.State.DEAD
		if not auto_aim_ok:
			_all_ok = false
		print("[PHASE 08 TEST] Auto-Aim Gun & NPC Death: %s (ammo=%d->%d ped_state=%d)" % ["PASS" if auto_aim_ok else "FAIL", ammo_before, ammo_after, ped.state])

		ravi.take_damage(150.0)
		var dead_ok: bool = _died_seen and ravi.is_dead
		ravi.respawn(Vector3(0, 0.1, 5.0))
		var respawn_ok: bool = (not ravi.is_dead) and ravi.health == ravi.max_health
		if not (dead_ok and respawn_ok):
			_all_ok = false
		print("[PHASE 08 TEST] Player Death & Respawn: %s (hp=%.1f)" % ["PASS" if (dead_ok and respawn_ok) else "FAIL", ravi.health])
		print("[PHASE 08 TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "FAILED"))
		_timer = 0.0
	elif _step == 1 and _timer >= 0.3:
		get_tree().quit(0 if _all_ok else 1)
