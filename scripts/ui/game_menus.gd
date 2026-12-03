class_name GameMenus
extends CanvasLayer

signal resume_requested
signal new_game_requested
signal quality_changed(level: int)

var _panel: PanelContainer = null
var _quality_btn: Button = null
var _subtitles_btn: Button = null
var _master_slider: HSlider = null
var _music_slider: HSlider = null
var _sfx_slider: HSlider = null
var is_menu_open: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_panel.visible = false
	_refresh_labels()


func open_menu() -> void:
	is_menu_open = true
	_panel.visible = true
	get_tree().paused = true
	_refresh_labels()


func close_menu() -> void:
	is_menu_open = false
	_panel.visible = false
	get_tree().paused = false
	GameState.save_game()
	resume_requested.emit()


func toggle_menu() -> void:
	if is_menu_open:
		close_menu()
	else:
		open_menu()


func cycle_quality() -> void:
	GameState.quality_level = (GameState.quality_level + 1) % 3
	quality_changed.emit(GameState.quality_level)
	GameState.save_game()
	_refresh_labels()


func toggle_subtitles() -> void:
	GameState.subtitles_enabled = not GameState.subtitles_enabled
	GameState.save_game()
	_refresh_labels()


func _refresh_labels() -> void:
	var q_names: Array[String] = ["Quality: Low (12 NPCs)", "Quality: Medium (20 NPCs)", "Quality: High (30 NPCs)"]
	_quality_btn.text = q_names[GameState.quality_level % 3]
	_subtitles_btn.text = "Subtitles: ON" if GameState.subtitles_enabled else "Subtitles: OFF"


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.25
	_panel.anchor_right = 0.75
	_panel.anchor_top = 0.12
	_panel.anchor_bottom = 0.88
	add_child(_panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	_panel.add_child(vbox)

	var title: Label = Label.new()
	title.text = "KESAR BANDAR — PAUSE & SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var resume_btn: Button = Button.new()
	resume_btn.text = "RESUME GAME"
	resume_btn.pressed.connect(close_menu)
	vbox.add_child(resume_btn)

	var new_btn: Button = Button.new()
	new_btn.text = "NEW GAME (RESET SAVE)"
	new_btn.pressed.connect(func() -> void:
		new_game_requested.emit()
		close_menu()
	)
	vbox.add_child(new_btn)

	_quality_btn = Button.new()
	_quality_btn.pressed.connect(cycle_quality)
	vbox.add_child(_quality_btn)

	_subtitles_btn = Button.new()
	_subtitles_btn.pressed.connect(toggle_subtitles)
	vbox.add_child(_subtitles_btn)

	_master_slider = _add_slider(vbox, "Master Volume", "Master")
	_music_slider = _add_slider(vbox, "Music / Radio Volume", "Music")
	_sfx_slider = _add_slider(vbox, "SFX Volume", "SFX")


func _add_slider(parent: VBoxContainer, label_txt: String, bus_name: String) -> HSlider:
	var lbl: Label = Label.new()
	lbl.text = label_txt
	parent.add_child(lbl)
	var sl: HSlider = HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.05
	sl.value = AudioManager.get_bus_volume(bus_name)
	sl.value_changed.connect(func(v: float) -> void: AudioManager.set_bus_volume(bus_name, v))
	parent.add_child(sl)
	return sl
