extends Node

const BUS_NAMES: Array[String] = ["Master", "Music", "SFX", "Voice", "Ambient"]
const RADIO_STATIONS: Array[String] = ["Off", "Kesar FM 92.4", "Bandar Retro 101"]

var current_station_idx: int = 0
var bus_volumes: Dictionary = {"Master": 1.0, "Music": 0.8, "SFX": 0.9, "Voice": 1.0, "Ambient": 0.75}

var _ambient_player: AudioStreamPlayer = null
var _rain_player: AudioStreamPlayer = null
var _radio_player: AudioStreamPlayer = null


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
