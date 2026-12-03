class_name DialogueManager
extends CanvasLayer

signal sequence_started(seq_id: String)
signal line_shown(speaker: String, hinglish: String, english: String, emotion: String)
signal sequence_finished(seq_id: String)

@export var dialogue_json_path: String = "res://data/dialogue/intro_dialogue.json"

var _sequences: Dictionary = {}
var _active_lines: Array = []
var _active_seq_id: String = ""
var _line_idx: int = 0
var _panel: PanelContainer = null
var _label: RichTextLabel = null
var _voice_player: AudioStreamPlayer = null


func _ready() -> void:
	_load_dialogue()
	_build_ui()
	_panel.visible = false


func play_sequence(seq_id: String) -> bool:
	if not _sequences.has(seq_id):
		return false
	_active_seq_id = seq_id
	_active_lines = _sequences[seq_id] as Array
	_line_idx = 0
	if _active_lines.is_empty():
		return false
	_panel.visible = true
	sequence_started.emit(seq_id)
	_show_current_line()
	return true


func advance_line() -> void:
	if _active_lines.is_empty():
		return
	_line_idx += 1
	if _line_idx >= _active_lines.size():
		var finished_id: String = _active_seq_id
		_active_lines = []
		_active_seq_id = ""
		_panel.visible = false
		if _voice_player.playing:
			_voice_player.stop()
		sequence_finished.emit(finished_id)
	else:
		_show_current_line()


func is_playing() -> bool:
	return not _active_lines.is_empty()


func _show_current_line() -> void:
	var line: Dictionary = _active_lines[_line_idx] as Dictionary
	var speaker: String = str(line.get("speaker", ""))
	var hinglish: String = str(line.get("hinglish", ""))
	var english: String = str(line.get("english", ""))
	var emotion: String = str(line.get("emotion", "neutral"))
	var voice_id: String = str(line.get("voice_id", ""))

	var sub_block: String = ("\n[color=#d8d8d8]%s[/color]" % english) if GameState.subtitles_enabled else ""
	_label.text = "[b]%s[/b] [i](%s)[/i]\n%s%s" % [speaker, emotion, hinglish, sub_block]
	line_shown.emit(speaker, hinglish, english, emotion)

	var voice_path: String = "res://assets/audio/voice/%s.ogg" % voice_id
	if not voice_id.is_empty() and ResourceLoader.exists(voice_path):
		_voice_player.stream = load(voice_path) as AudioStream
		_voice_player.play()


func _load_dialogue() -> void:
	_sequences.clear()
	if not FileAccess.file_exists(dialogue_json_path):
		return
	var f: FileAccess = FileAccess.open(dialogue_json_path, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		_sequences = (parsed as Dictionary).get("sequences", {}) as Dictionary


func _build_ui() -> void:
	_voice_player = AudioStreamPlayer.new()
	add_child(_voice_player)

	_panel = PanelContainer.new()
	_panel.anchor_left = 0.15
	_panel.anchor_right = 0.85
	_panel.anchor_top = 0.72
	_panel.anchor_bottom = 0.94
	add_child(_panel)

	_label = RichTextLabel.new()
	_label.bbcode_enabled = true
	_label.fit_content = true
	_panel.add_child(_label)
