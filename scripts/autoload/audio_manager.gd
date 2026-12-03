extends Node

const BUS_NAMES: Array[String] = ["Master", "Music", "SFX", "Voice", "Ambient"]
const RADIO_STATIONS: Array[String] = ["Off", "Kesar FM 92.4", "Bandar Retro 101"]

const VEHICLE_AUDIO_PROFILES: Dictionary = {
	"taxi": {"base_pitch": 0.88, "max_pitch": 1.85, "volume_db": -6.0},
	"auto_rickshaw": {"base_pitch": 1.38, "max_pitch": 2.35, "volume_db": -5.0},
	"motorcycle": {"base_pitch": 1.25, "max_pitch": 2.45, "volume_db": -5.5},
	"scooter": {"base_pitch": 1.32, "max_pitch": 2.15, "volume_db": -6.5},
	"truck": {"base_pitch": 0.62, "max_pitch": 1.18, "volume_db": -4.0},
	"bus": {"base_pitch": 0.58, "max_pitch": 1.10, "volume_db": -4.5},
	"cycle_rickshaw": {"base_pitch": 1.05, "max_pitch": 1.45, "volume_db": -24.0}
}

const SURFACE_FOOTSTEP_PITCH: Dictionary = {
	"asphalt": 1.0,
	"puddle": 1.35,
	"sand": 0.78,
	"wood": 0.92
}

var current_station_idx: int = 0
var bus_volumes: Dictionary = {"Master": 1.0, "Music": 0.8, "SFX": 0.9, "Voice": 1.0, "Ambient": 0.75}

var _ambient_player: AudioStreamPlayer = null
var _rain_player: AudioStreamPlayer = null
var _radio_player: AudioStreamPlayer = null
var _sfx_player: AudioStreamPlayer = null


func _ready() -> void:
	_ensure_buses()
	_setup_players()


func _ensure_buses() -> void:
	for bname: String in BUS_NAMES:
		if AudioServer.get_bus_index(bname) == -1:
			AudioServer.add_bus()
			var idx: int = AudioServer.get_bus_count() - 1
			AudioServer.set_bus_name(idx, bname)
			AudioServer.set_bus_send(idx, "Master")
		set_bus_volume(bname, float(bus_volumes.get(bname, 1.0)))


func set_bus_volume(bus_name: String, linear_val: float) -> void:
	var clamped: float = clampf(linear_val, 0.0, 1.0)
	bus_volumes[bus_name] = clamped
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx != -1:
		AudioServer.set_bus_mute(idx, clamped <= 0.001)
		AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(clamped, 0.001)))


func get_bus_volume(bus_name: String) -> float:
	return float(bus_volumes.get(bus_name, 1.0))


func cycle_radio_station() -> String:
	current_station_idx = (current_station_idx + 1) % RADIO_STATIONS.size()
	var station: String = RADIO_STATIONS[current_station_idx]
	if current_station_idx == 0:
		_radio_player.stop()
	else:
		_radio_player.pitch_scale = 1.0 if current_station_idx == 1 else 0.86
		if not _radio_player.playing:
			_radio_player.play()
	return station


func set_rain_active(active: bool) -> void:
	if active and not _rain_player.playing:
		_rain_player.play()
	elif not active and _rain_player.playing:
		_rain_player.stop()


func get_vehicle_engine_pitch(vehicle_type: String, speed_ratio: float) -> float:
	var profile: Dictionary = VEHICLE_AUDIO_PROFILES.get(vehicle_type, VEHICLE_AUDIO_PROFILES["taxi"])
	var t: float = clampf(speed_ratio, 0.0, 1.0)
	return lerpf(float(profile["base_pitch"]), float(profile["max_pitch"]), t)


func play_crash_sfx(intensity: float = 0.7) -> void:
	if _sfx_player == null:
		return
	var clamped: float = clampf(intensity, 0.1, 1.0)
	_sfx_player.stream = load("res://assets/audio/crash_hit.wav") as AudioStream
	_sfx_player.pitch_scale = randf_range(0.85, 1.20)
	_sfx_player.volume_db = lerpf(-16.0, -2.0, clamped)
	_sfx_player.play()


func play_footstep_sfx(surface: String = "asphalt") -> float:
	var pitch: float = float(SURFACE_FOOTSTEP_PITCH.get(surface, 1.0)) * randf_range(0.95, 1.05)
	if _sfx_player != null:
		_sfx_player.stream = load("res://assets/audio/melee_hit.wav") as AudioStream
		_sfx_player.pitch_scale = pitch
		_sfx_player.volume_db = -18.0
		_sfx_player.play()
	return pitch


func stop_all_audio() -> void:
	if _ambient_player != null:
		_ambient_player.stop()
	if _rain_player != null:
		_rain_player.stop()
	if _radio_player != null:
		_radio_player.stop()
	if _sfx_player != null:
		_sfx_player.stop()


func audit_missing_voice_files(dialogue_json_path: String = "res://data/dialogue/intro_dialogue.json") -> Array[String]:
	var missing: Array[String] = []
	if not FileAccess.file_exists(dialogue_json_path):
		return missing
	var f: FileAccess = FileAccess.open(dialogue_json_path, FileAccess.READ)
	if f == null:
		return missing
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		var seqs: Dictionary = (parsed as Dictionary).get("sequences", {})
		for seq_id: Variant in seqs.keys():
			var lines: Variant = seqs[seq_id]
			if lines is Array:
				for line: Variant in lines:
					if line is Dictionary:
						var vid: String = str((line as Dictionary).get("voice_id", ""))
						if not vid.is_empty():
							var ogg_path: String = "res://assets/audio/voice/%s.ogg" % vid
							if not ResourceLoader.exists(ogg_path):
								missing.append(vid)
	return missing


func _setup_players() -> void:
	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.bus = "Ambient"
	_ambient_player.stream = load("res://assets/audio/ambient_city.wav") as AudioStream
	_ambient_player.volume_db = -14.0
	add_child(_ambient_player)

	_rain_player = AudioStreamPlayer.new()
	_rain_player.bus = "Ambient"
	_rain_player.stream = load("res://assets/audio/rain_loop.wav") as AudioStream
	_rain_player.volume_db = -10.0
	add_child(_rain_player)

	_radio_player = AudioStreamPlayer.new()
	_radio_player.bus = "Music"
	_radio_player.stream = load("res://assets/audio/radio_90s.wav") as AudioStream
	_radio_player.volume_db = -10.0
	add_child(_radio_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.bus = "SFX"
	add_child(_sfx_player)
