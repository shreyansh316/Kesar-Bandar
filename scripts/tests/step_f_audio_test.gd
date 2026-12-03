extends Node3D

var _all_ok: bool = true


func _ready() -> void:
	print("[STEP F TEST] Starting Audio & Voice Audit verification...")

	# 1. Per-vehicle engine pitch profiles
	var auto_p: float = AudioManager.get_vehicle_engine_pitch("auto_rickshaw", 0.5)
	var taxi_p: float = AudioManager.get_vehicle_engine_pitch("taxi", 0.5)
	var truck_p: float = AudioManager.get_vehicle_engine_pitch("truck", 0.5)
	var pitch_ok: bool = auto_p > taxi_p and taxi_p > truck_p
	_report("Vehicle Engine Pitch Profiles (auto=%.2f > taxi=%.2f > truck=%.2f)" % [auto_p, taxi_p, truck_p], pitch_ok)

	# 2. Surface footsteps & crash SFX
	var puddle_p: float = AudioManager.play_footstep_sfx("puddle")
	var sand_p: float = AudioManager.play_footstep_sfx("sand")
	AudioManager.play_crash_sfx(0.8)
	_report("Surface Footsteps & Crash SFX (puddle=%.2f > sand=%.2f)" % [puddle_p, sand_p], puddle_p > sand_p)

	# 3. Missing voice_id audit
	var missing: Array[String] = AudioManager.audit_missing_voice_files()
	print("[STEP F VOICE AUDIT] Missing voice .ogg files (%d): %s" % [missing.size(), ", ".join(missing)])
	_report("Voice Audit Reports All 16 Placeholder Lines", missing.size() == 16)

	# 4. Adversarial 1: Extreme volume & pitch clamping
	AudioManager.set_bus_volume("SFX", -5.0)
	var low_v: float = AudioManager.get_bus_volume("SFX")
	AudioManager.set_bus_volume("SFX", 99.0)
	var high_v: float = AudioManager.get_bus_volume("SFX")
	var clamp_p_low: float = AudioManager.get_vehicle_engine_pitch("taxi", -2.0)
	var clamp_p_high: float = AudioManager.get_vehicle_engine_pitch("taxi", 99.0)
	var clamp_ok: bool = is_equal_approx(low_v, 0.0) and is_equal_approx(high_v, 1.0) and is_finite(clamp_p_low) and is_finite(clamp_p_high)
	_report("Adversarial 1 (Extreme Volume & Pitch Clamping)", clamp_ok)

	# 5. Adversarial 2: Unknown vehicle / bus / surface fallback
	AudioManager.set_bus_volume("NonExistentBus", 0.5)
	var unk_v_p: float = AudioManager.get_vehicle_engine_pitch("spaceship", 0.5)
	var unk_s_p: float = AudioManager.play_footstep_sfx("lava")
	_report("Adversarial 2 (Unknown Vehicle/Bus/Surface Fallback)", is_finite(unk_v_p) and is_finite(unk_s_p))

	# 6. Adversarial 3: Rapid radio & rain spam
	for _i: int in range(20):
		AudioManager.cycle_radio_station()
		AudioManager.set_rain_active(_i % 2 == 0)
	AudioManager.stop_all_audio()
	_report("Adversarial 3 (Rapid Radio & Rain Spam)", true)

	print("[STEP F TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "SOME FAILED"))
	call_deferred("_finish")


func _report(label: String, ok: bool) -> void:
	if not ok:
		_all_ok = false
	print("[STEP F TEST] %s: %s" % [label, "PASS" if ok else "FAIL"])


func _finish() -> void:
	await get_tree().create_timer(0.1).timeout
	get_tree().quit(0 if _all_ok else 1)
