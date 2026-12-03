extends Node

signal money_changed(new_amount: int)
signal wanted_changed(new_level: int)

var money: int = 500
var wanted_level: int = 0
var quality_level: int = 1 # 0=Low, 1=Medium, 2=High
var subtitles_enabled: bool = true
var auto_steer_assist: bool = false
var completed_missions: Array[String] = []

const SAVE_PATH: String = "user://kesar_bandar_save.json"


func mark_mission_completed(mission_id: String) -> void:
	if not completed_missions.has(mission_id):
		completed_missions.append(mission_id)


func save_game() -> bool:
	var data: Dictionary = {
		"money": money,
		"quality_level": quality_level,
		"subtitles_enabled": subtitles_enabled,
		"auto_steer_assist": auto_steer_assist,
		"completed_missions": completed_missions,
	}
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, "  "))
	return true


func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		return false
	var data: Dictionary = parsed
	money = int(data.get("money", 500))
	quality_level = int(data.get("quality_level", 1))
	subtitles_enabled = bool(data.get("subtitles_enabled", true))
	auto_steer_assist = bool(data.get("auto_steer_assist", false))
	completed_missions.clear()
	for m: Variant in data.get("completed_missions", []):
		completed_missions.append(str(m))
	money_changed.emit(money)
	return true


func add_money(amount: int) -> void:
	money = maxi(0, money + amount)
	money_changed.emit(money)


func apply_penalty(amount: int) -> int:
	var deducted: int = mini(money, maxi(0, amount))
	money -= deducted
	money_changed.emit(money)
	return deducted


func set_wanted(level: int) -> void:
	var clamped: int = clampi(level, 0, 3)
	if clamped != wanted_level:
		wanted_level = clamped
		wanted_changed.emit(wanted_level)
