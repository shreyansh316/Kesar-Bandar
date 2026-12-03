extends Node3D

const MissionManager = preload("res://scripts/missions/mission_manager.gd")
const SideActivities = preload("res://scripts/world/side_activities.gd")

@onready var mission_mgr: MissionManager = $MissionManager
@onready var side_act: SideActivities = $SideActivities
@onready var player_marker: Marker3D = $PlayerMarker

var _all_ok: bool = true


func _ready() -> void:
	GameState.money = 500
	GameState.completed_missions.clear()
	mission_mgr.set_player_ref(player_marker)
	print("[PHASE 12 TEST] Starting Missions 4-8 & Side Activities verification...")

	var total_missions: int = mission_mgr.get_missions().size()
	var count_ok: bool = total_missions >= 10
	if not count_ok:
		_all_ok = false
	print("[PHASE 12 TEST] Missions Loaded (8 story + 2 side): %s (count=%d)" % ["PASS" if count_ok else "FAIL", total_missions])

	# Verify QA skip works cleanly for Missions 4-8
	for mid: String in ["m04_auto_chase", "m05_cassette_run", "m06_cricket_night", "m07_poster_wall", "m08_station_showdown"]:
		mission_mgr.start_mission(mid)
		mission_mgr.skip_active_mission()
	var story_ok: bool = GameState.completed_missions.size() == 5
	if not story_ok:
		_all_ok = false
	print("[PHASE 12 TEST] Missions 4-8 QA Route/Skip: %s (completed=%d money=%d)" % ["PASS" if story_ok else "FAIL", GameState.completed_missions.size(), GameState.money])

	# Verify side activities: food stall, cricket mini-game
	player_marker.global_position = side_act.food_stall_pos
	var food_ok: bool = side_act.try_buy_food(player_marker)
	var cricket_ok: bool = side_act.play_cricket_swing(0.85) == 50
	if not (food_ok and cricket_ok):
		_all_ok = false
	print("[PHASE 12 TEST] Side Activities (Food + Cricket): %s" % ("PASS" if (food_ok and cricket_ok) else "FAIL"))
	print("[PHASE 12 TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "FAILED"))
	get_tree().quit(0 if _all_ok else 1)
