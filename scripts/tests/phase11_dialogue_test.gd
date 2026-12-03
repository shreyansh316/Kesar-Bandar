extends Node3D

const DialogueManager = preload("res://scripts/ui/dialogue_manager.gd")
const NamedCharacter = preload("res://scripts/npcs/named_character.gd")

@onready var dlg: DialogueManager = $DialogueManager
@onready var salim: NamedCharacter = $Salim

var _all_ok: bool = true
var _lines_seen: int = 0
var _finished_seen: bool = false


func _ready() -> void:
	dlg.line_shown.connect(func(_s: String, _h: String, _e: String, _em: String) -> void: _lines_seen += 1)
	dlg.sequence_finished.connect(func(_id: String) -> void: _finished_seen = true)
	print("[PHASE 11 TEST] Starting dialogue & character verification...")

	salim.play_talk(1.0)
	var talk_ok: bool = salim.is_talking
	var started_ok: bool = dlg.play_sequence("m01_intro")
	dlg.advance_line()
	dlg.advance_line()
	dlg.advance_line()
	var seq_ok: bool = _lines_seen == 3 and _finished_seen and not dlg.is_playing()
	if not (talk_ok and started_ok and seq_ok):
		_all_ok = false
	print("[PHASE 11 TEST] NamedChar Talk & Dialogue Sequence: %s (lines=%d)" % ["PASS" if (talk_ok and started_ok and seq_ok) else "FAIL", _lines_seen])
	print("[PHASE 11 TEST] RESULT: %s" % ("ALL PASSED" if _all_ok else "FAILED"))
	get_tree().quit(0 if _all_ok else 1)
