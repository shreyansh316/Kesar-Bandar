extends Node3D

const WeatherAtmosphere = preload("res://scripts/world/weather_atmosphere.gd")

@onready var wx: WeatherAtmosphere = $WeatherAtmosphere


func _ready() -> void:
	print("[PHASE 14 TEST] Starting audio, radio & weather verification...")
	var all_ok: bool = true

	# 1. Audio buses
	var bus_ok: bool = true
	for bname: String in ["Master", "Music", "SFX", "Voice", "Ambient"]:
		if AudioServer.get_bus_index(bname) == -1:
			bus_ok = false
	AudioManager.set_bus_volume("Music", 0.5)
	if absf(AudioManager.get_bus_volume("Music") - 0.5) > 0.01:
		bus_ok = false
	if not bus_ok:
		all_ok = false
	print("[PHASE 14 TEST] 5 Audio Buses & Sliders: %s" % ("PASS" if bus_ok else "FAIL"))

	# 2. Fictional Radio
	var st1: String = AudioManager.cycle_radio_station()
	var st2: String = AudioManager.cycle_radio_station()
	var st0: String = AudioManager.cycle_radio_station()
	var radio_ok: bool = st1 == "Kesar FM 92.4" and st2 == "Bandar Retro 101" and st0 == "Off"
	if not radio_ok:
		all_ok = false
	print("[PHASE 14 TEST] Fictional Radio Cycle: %s (%s -> %s -> %s)" % ["PASS" if radio_ok else "FAIL", st1, st2, st0])

	# 3. Day/Night & Monsoon Rain
	var start_t: float = wx.time_of_day
	wx.cycle_speed_hours_per_sec = 2.0
	wx._process(1.0)
	wx.set_rain(true)
	var wx_ok: bool = wx.time_of_day != start_t and wx.is_raining
	wx.set_rain(false)
	if not wx_ok:
		all_ok = false
	print("[PHASE 14 TEST] Day/Night & Monsoon Rain: %s" % ("PASS" if wx_ok else "FAIL"))

	print("[PHASE 14 TEST] RESULT: %s" % ("ALL PASSED" if all_ok else "FAILED"))
	get_tree().quit(0 if all_ok else 1)
