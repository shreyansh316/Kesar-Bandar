extends Node3D

const PedestrianManager = preload("res://scripts/npcs/pedestrian_manager.gd")
const Pedestrian = preload("res://scripts/npcs/pedestrian.gd")
const NamedCharacterScene = preload("res://scenes/npcs/named_character.tscn")

@onready var ped_mgr: PedestrianManager = $PedestrianManager
@onready var focus_target: Marker3D = $FocusTarget

var _all_ok: bool = true
var _stage: int = 0
var _frames: int = 0
var _start_positions: Dictionary = {}


func _ready() -> void:
	print("[STEP E TEST] Starting Max-NPC (30) stress, NamedCharacter & adversarial tests...")
	ped_mgr.set_focus_target(focus_target)
	ped_mgr.set_quality_cap(PedestrianManager.Quality.HIGH) # 30 active NPCs

	# 1. NamedCharacter distinct looks & dialogue emotions
	var char_names: Array[String] = ["Salim", "Meena", "Pandit", "Dattu", "Inspector Sawant"]
	var colors: Dictionary = {}
	var named_ok: bool = true
	for cname: String in char_names:
		var nc: Node = NamedCharacterScene.instantiate()
		nc.set("character_name", cname)
		add_child(nc)
		var ocol: Color = nc.get("outfit_color")
		colors[ocol] = true
		nc.call("play_talk", 1.0, "urgent")
		nc.call("_process", 0.05)
		if not bool(nc.get("is_talking")):
			named_ok = false
		nc.queue_free()
	if colors.size() < 5:
		named_ok = false
	_report("NamedCharacter Distinct Looks & Emotions", named_ok)


func _physics_process(delta: float) -> void:
	_frames += 1
	match _stage:
		0:
			var nav_map: RID = get_world_3d().navigation_map
			if NavigationServer3D.map_get_iteration_id(nav_map) == 0:
				return
			ped_mgr._process(0.5)
			var active: int = ped_mgr.get_active_count()
			for ped: Pedestrian in ped_mgr._pool:
				if ped.is_pooled_active:
					_start_positions[ped] = ped.global_position
			_report("Max-NPC (30) Spawn (active=%d)" % active, active == 30)
			_stage = 1
			_frames = 0
		1:
			if _frames >= 45:
				var out_of_bounds: int = 0
				var nan_count: int = 0
				for ped: Pedestrian in ped_mgr._pool:
					if ped.is_pooled_active:
						if not is_finite(ped.global_position.x) or not is_finite(ped.global_position.z):
							nan_count += 1
						if ped.global_position.y < -2.0:
							out_of_bounds += 1
				_report("Max-NPC (30) Stability (No NaN/Fall)", nan_count == 0 and out_of_bounds == 0)

				# Adversarial 1: Rapid Threat Spam at 30 NPCs
				for _i: int in range(5):
					ped_mgr.notify_threat(focus_target.global_position + Vector3(15.0, 0.0, 0.0))
				var react_ok: bool = true
				for ped: Pedestrian in ped_mgr._pool:
					if ped.is_pooled_active and not is_finite(ped.global_position.x):
						react_ok = false
				_report("Adversarial 1 (Threat Spam at 30 NPCs)", react_ok)

				# Adversarial 2: Zero-Space / Tight-Spawn Fallback
				ped_mgr.set_quality_cap(0)
				ped_mgr.spawn_min_dist = 0.1
				ped_mgr.spawn_max_dist = 0.5
				ped_mgr.set_quality_cap(10)
				ped_mgr._process(0.5)
				_report("Adversarial 2 (Tight-Spawn Fallback)", ped_mgr.get_active_count() == 10)

				# Adversarial 3: Dead NPC Threat & Double-Damage
				var target_ped: Pedestrian = null
				for ped: Pedestrian in ped_mgr._pool:
					if ped.is_pooled_active:
						target_ped = ped
						break
				var died_ref: Array[int] = [0]
				if target_ped != null:
					target_ped.died.connect(func(_p: Node3D) -> void: died_ref[0] += 1)
					target_ped.take_damage(999.0)
					target_ped.react_to_threat(Vector3.ZERO)
					target_ped.take_damage(50.0)
				var dead_ok: bool = target_ped != null and (died_ref[0] == 1) and target_ped.state == Pedestrian.State.DEAD
				_report("Adversarial 3 (Dead NPC Threat & Double-Damage)", dead_ok)

				_stage = 2
				print("[STEP E TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "SOME FAILED"))
				call_deferred("_finish")


func _report(label: String, ok: bool) -> void:
	if not ok:
		_all_ok = false
	print("[STEP E TEST] %s: %s" % [label, "PASS" if ok else "FAIL"])


func _finish() -> void:
	await get_tree().create_timer(0.1).timeout
	get_tree().quit(0 if _all_ok else 1)
