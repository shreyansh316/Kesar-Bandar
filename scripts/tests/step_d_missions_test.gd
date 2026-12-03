extends Node3D

const MissionManager = preload("res://scripts/missions/mission_manager.gd")
const DialogueManager = preload("res://scripts/ui/dialogue_manager.gd")

@onready var mm: MissionManager = $MissionManager
@onready var dm: DialogueManager = $DialogueManager
@onready var bot: Marker3D = $BotPlayer

var _all_ok: bool = true
var _last_fail_reason: String = ""


func _ready() -> void:
	print("[STEP D TEST] Starting Missions 4-8 bot playthrough & adversarial tests...")
	mm.set_player_ref(bot)
	mm.set_dialogue_manager(dm)
	mm.mission_failed.connect(func(_id: String, reason: String) -> void: _last_fail_reason = reason)

	# 1. Verify all 8 mission intro dialogue sequences load & play
	var seq_ok: bool = true
	for i: int in range(1, 9):
		var sid: String = "m0%d_intro" % i
		if not dm.play_sequence(sid) or not dm.is_playing():
			seq_ok = false
			print("[STEP D TEST] Missing/failed dialogue sequence: %s" % sid)
	_report("All 8 Mission Intro Dialogues", seq_ok)

	# 2. Bot playthrough of Missions 4-8
	GameState.completed_missions.clear()
	GameState.money = 0
	var bot_ok: bool = true

	# M04: Auto Chase (chase + reach)
	bot.global_position = Vector3(146.0, 0.1, -65.0)
	if not mm.start_mission("m04_auto_chase"):
		bot_ok = false
	for _t: int in range(20):
		bot.global_position = bot.global_position.move_toward(Vector3(160.0, 0.1, -140.0), 4.0)
		mm._process(0.1)
	bot.global_position = Vector3(170.0, 0.1, -205.0)
	mm._process(0.1)
	if not GameState.completed_missions.has("m04_auto_chase"):
		bot_ok = false
		print("[STEP D TEST] M04 bot playthrough failed")

	# M05: Cassette Run
	mm.start_mission("m05_cassette_run")
	bot.global_position = Vector3(-220.0, 0.1, -20.0)
	mm._process(0.1)
	bot.global_position = Vector3(0.0, 0.1, 10.0)
	mm._process(0.1)
	if not GameState.completed_missions.has("m05_cassette_run"):
		bot_ok = false
		print("[STEP D TEST] M05 bot playthrough failed")

	# M06: Cricket Night (survive 4.0s + reach)
	mm.start_mission("m06_cricket_night")
	bot.global_position = Vector3(45.0, 0.1, -150.0)
	for _t: int in range(45):
		mm._process(0.1)
	bot.global_position = Vector3(55.0, 0.1, -165.0)
	mm._process(0.1)
	if not GameState.completed_missions.has("m06_cricket_night"):
		bot_ok = false
		print("[STEP D TEST] M06 bot playthrough failed")

	# M07: Poster Wall (sabotage 1.2s + reach)
	mm.start_mission("m07_poster_wall")
	bot.global_position = Vector3(-208.0, 0.1, -40.0)
	for _t: int in range(15):
		mm._process(0.1)
	bot.global_position = Vector3(170.0, 0.1, -210.0)
	mm._process(0.1)
	if not GameState.completed_missions.has("m07_poster_wall"):
		bot_ok = false
		print("[STEP D TEST] M07 bot playthrough failed")

	# M08: Station Showdown (survive 3.5s + sabotage 1.2s)
	mm.start_mission("m08_station_showdown")
	bot.global_position = Vector3(0.0, 0.1, -265.0)
	for _t: int in range(40):
		mm._process(0.1)
	bot.global_position = Vector3(45.0, 0.1, -268.0)
	for _t: int in range(15):
		mm._process(0.1)
	if not GameState.completed_missions.has("m08_station_showdown"):
		bot_ok = false
		print("[STEP D TEST] M08 bot playthrough failed")

	_report("Missions 4-8 Bot Playthrough", bot_ok)

	# 3. Adversarial 1: Thief escape failure + checkpoint retry
	_last_fail_reason = ""
	mm.start_mission("m04_auto_chase")
	bot.global_position = Vector3(0.0, 0.1, 200.0) # Far away (> 95m from thief)
	mm._process(0.1)
	var escape_ok: bool = (_last_fail_reason == "Thief Escaped") and mm.get_active_mission_id() == ""
	# Also verify checkpoint retry on objective 1
	mm.start_mission("m07_poster_wall")
	bot.global_position = Vector3(-208.0, 0.1, -40.0)
	for _t: int in range(15):
		mm._process(0.1)
	var cp_idx: int = mm.get_checkpoint_index()
	mm.fail_active_mission("Test Fail")
	var retry_cp_ok: bool = mm.retry_from_checkpoint() and mm.get_objective_index() == 1 and cp_idx == 1
	_report("Adversarial 1 (Thief Escape & Checkpoint Retry)", escape_ok and retry_cp_ok)

	# 4. Adversarial 2: Rapid state spam (no crash, no double reward)
	var money_before: int = GameState.money
	mm.start_mission("m02_first_fare")
	mm.fail_active_mission("Spam1")
	mm.retry_from_checkpoint()
	mm.skip_active_mission()
	mm.skip_active_mission() # Extra skip when inactive must do nothing
	var spam_ok: bool = (GameState.money == money_before + 450) and mm.get_active_mission_id() == ""
	_report("Adversarial 2 (Rapid State Spam)", spam_ok)

	# 5. Adversarial 3: Invalid mission + Pause freezes timer
	var invalid_ok: bool = not mm.start_mission("does_not_exist")
	mm.start_mission("m02_first_fare")
	var t_before: float = mm._time_left
	get_tree().paused = true
	mm._process(10.0)
	get_tree().paused = false
	var pause_ok: bool = is_equal_approx(mm._time_left, t_before)
	_report("Adversarial 3 (Invalid Mission & Pause Timer Freeze)", invalid_ok and pause_ok)

	print("[STEP D TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "SOME FAILED"))
	call_deferred("_finish")


func _report(label: String, ok: bool) -> void:
	if not ok:
		_all_ok = false
	print("[STEP D TEST] %s: %s" % [label, "PASS" if ok else "FAIL"])


func _finish() -> void:
	await get_tree().create_timer(0.1).timeout
	get_tree().quit(0 if _all_ok else 1)
