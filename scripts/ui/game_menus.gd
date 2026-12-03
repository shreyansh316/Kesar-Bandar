class_name GameMenus
extends CanvasLayer

signal resume_requested
signal new_game_requested
signal quality_changed(level: int)
signal benchmark_requested

var is_menu_open: bool = false

var _panel: PanelContainer = null
var _main_box: VBoxContainer = null
var _tune_box: VBoxContainer = null
var _bench_box: VBoxContainer = null

var _quality_btn: Button = null
var _subtitles_btn: Button = null
var _autosteer_btn: Button = null
var _bench_label: Label = null

var _tuning_stats: VehicleStats = null
var _grip_slider: HSlider = null
var _steer_slider: HSlider = null
var _susp_slider: HSlider = null
var _speed_slider: HSlider = null
var _grip_lbl: Label = null
var _steer_lbl: Label = null
var _susp_lbl: Label = null
var _speed_lbl: Label = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_panel.visible = false
	_refresh_labels()


func set_tuning_stats(stats: VehicleStats) -> void:
	_tuning_stats = stats
	_sync_tuning_sliders()


func open_menu() -> void:
	is_menu_open = true
	_panel.visible = true
	_show_subpanel("main")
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


func show_benchmark_summary(summary_text: String) -> void:
	is_menu_open = true
	_panel.visible = true
	_bench_label.text = summary_text
	_show_subpanel("bench")
	get_tree().paused = true


func cycle_quality() -> void:
	GameState.quality_level = (GameState.quality_level + 1) % 3
	quality_changed.emit(GameState.quality_level)
	GameState.save_game()
	_refresh_labels()


func toggle_subtitles() -> void:
	GameState.subtitles_enabled = not GameState.subtitles_enabled
	GameState.save_game()
	_refresh_labels()


func toggle_auto_steer() -> void:
	GameState.auto_steer_assist = not GameState.auto_steer_assist
	GameState.save_game()
	_refresh_labels()


func apply_tuning_values(grip: float, steer_spd: float, susp_stiff: float, top_spd: float) -> void:
	if _tuning_stats == null:
		return
	_tuning_stats.lateral_grip = clampf(grip, 2.0, 18.0)
	_tuning_stats.steering_speed = clampf(steer_spd, 2.0, 20.0)
	_tuning_stats.suspension_stiffness = clampf(susp_stiff, 15.0, 75.0)
	_tuning_stats.top_speed = clampf(top_spd, 6.0, 42.0)
	_sync_tuning_sliders()


func _show_subpanel(which: String) -> void:
	_main_box.visible = (which == "main")
	_tune_box.visible = (which == "tune")
	_bench_box.visible = (which == "bench")


func _refresh_labels() -> void:
	var q_names: Array[String] = ["Quality: Low (12 NPCs)", "Quality: Medium (20 NPCs)", "Quality: High (30 NPCs)"]
	_quality_btn.text = q_names[GameState.quality_level % 3]
	_subtitles_btn.text = "Subtitles: ON" if GameState.subtitles_enabled else "Subtitles: OFF"
	if _autosteer_btn != null:
		_autosteer_btn.text = "Auto-Steer Assist: ON" if GameState.auto_steer_assist else "Auto-Steer Assist: OFF"


func _sync_tuning_sliders() -> void:
	if _tuning_stats == null or _grip_slider == null:
		return
	_grip_slider.set_value_no_signal(_tuning_stats.lateral_grip)
	_steer_slider.set_value_no_signal(_tuning_stats.steering_speed)
	_susp_slider.set_value_no_signal(_tuning_stats.suspension_stiffness)
	_speed_slider.set_value_no_signal(_tuning_stats.top_speed)
	_grip_lbl.text = "Lateral Grip: %.1f" % _tuning_stats.lateral_grip
	_steer_lbl.text = "Steering Speed: %.1f" % _tuning_stats.steering_speed
	_susp_lbl.text = "Suspension Stiffness: %.1f" % _tuning_stats.suspension_stiffness
	_speed_lbl.text = "Top Speed: %.1f m/s" % _tuning_stats.top_speed


func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.anchor_left = 0.2
	_panel.anchor_right = 0.8
	_panel.anchor_top = 0.08
	_panel.anchor_bottom = 0.92
	add_child(_panel)

	var root_box: MarginContainer = MarginContainer.new()
	_panel.add_child(root_box)

	_main_box = VBoxContainer.new()
	root_box.add_child(_main_box)

	var title: Label = Label.new()
	title.text = "KESAR BANDAR — PAUSE & SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main_box.add_child(title)

	var resume_btn: Button = Button.new()
	resume_btn.text = "RESUME GAME"
	resume_btn.pressed.connect(close_menu)
	_main_box.add_child(resume_btn)

	var bench_btn: Button = Button.new()
	bench_btn.text = "RUN 5-DISTRICT BENCHMARK"
	bench_btn.pressed.connect(func() -> void:
		close_menu()
		benchmark_requested.emit()
	)
	_main_box.add_child(bench_btn)

	if OS.is_debug_build():
		var tune_btn: Button = Button.new()
		tune_btn.text = "VEHICLE TUNING (DEBUG)"
		tune_btn.pressed.connect(func() -> void:
			_sync_tuning_sliders()
			_show_subpanel("tune")
		)
		_main_box.add_child(tune_btn)

	var new_btn: Button = Button.new()
	new_btn.text = "NEW GAME (RESET SAVE)"
	new_btn.pressed.connect(func() -> void:
		new_game_requested.emit()
		close_menu()
	)
	_main_box.add_child(new_btn)

	_quality_btn = Button.new()
	_quality_btn.pressed.connect(cycle_quality)
	_main_box.add_child(_quality_btn)

	_subtitles_btn = Button.new()
	_subtitles_btn.pressed.connect(toggle_subtitles)
	_main_box.add_child(_subtitles_btn)

	_autosteer_btn = Button.new()
	_autosteer_btn.pressed.connect(toggle_auto_steer)
	_main_box.add_child(_autosteer_btn)

	_add_bus_slider(_main_box, "Master Volume", "Master")
	_add_bus_slider(_main_box, "Music / Radio Volume", "Music")
	_add_bus_slider(_main_box, "SFX Volume", "SFX")

	# Vehicle tuning subpanel
	_tune_box = VBoxContainer.new()
	_tune_box.visible = false
	root_box.add_child(_tune_box)

	var t_title: Label = Label.new()
	t_title.text = "VEHICLE TUNING (LIVE)"
	t_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tune_box.add_child(t_title)

	_grip_lbl = Label.new()
	_tune_box.add_child(_grip_lbl)
	_grip_slider = _make_slider(_tune_box, 2.0, 18.0, 0.5, func(v: float) -> void:
		if _tuning_stats != null:
			apply_tuning_values(v, _tuning_stats.steering_speed, _tuning_stats.suspension_stiffness, _tuning_stats.top_speed)
	)

	_steer_lbl = Label.new()
	_tune_box.add_child(_steer_lbl)
	_steer_slider = _make_slider(_tune_box, 2.0, 20.0, 0.5, func(v: float) -> void:
		if _tuning_stats != null:
			apply_tuning_values(_tuning_stats.lateral_grip, v, _tuning_stats.suspension_stiffness, _tuning_stats.top_speed)
	)

	_susp_lbl = Label.new()
	_tune_box.add_child(_susp_lbl)
	_susp_slider = _make_slider(_tune_box, 15.0, 75.0, 1.0, func(v: float) -> void:
		if _tuning_stats != null:
			apply_tuning_values(_tuning_stats.lateral_grip, _tuning_stats.steering_speed, v, _tuning_stats.top_speed)
	)

	_speed_lbl = Label.new()
	_tune_box.add_child(_speed_lbl)
	_speed_slider = _make_slider(_tune_box, 6.0, 42.0, 0.5, func(v: float) -> void:
		if _tuning_stats != null:
			apply_tuning_values(_tuning_stats.lateral_grip, _tuning_stats.steering_speed, _tuning_stats.suspension_stiffness, v)
	)

	var back_btn: Button = Button.new()
	back_btn.text = "BACK"
	back_btn.pressed.connect(func() -> void: _show_subpanel("main"))
	_tune_box.add_child(back_btn)

	# Benchmark summary subpanel
	_bench_box = VBoxContainer.new()
	_bench_box.visible = false
	root_box.add_child(_bench_box)

	_bench_label = Label.new()
	_bench_box.add_child(_bench_label)

	var close_bench_btn: Button = Button.new()
	close_bench_btn.text = "CLOSE"
	close_bench_btn.pressed.connect(close_menu)
	_bench_box.add_child(close_bench_btn)


func _make_slider(parent: VBoxContainer, min_v: float, max_v: float, step_v: float, cb: Callable) -> HSlider:
	var sl: HSlider = HSlider.new()
	sl.min_value = min_v
	sl.max_value = max_v
	sl.step = step_v
	sl.value_changed.connect(cb)
	parent.add_child(sl)
	return sl


func _add_bus_slider(parent: VBoxContainer, label_txt: String, bus_name: String) -> void:
	var lbl: Label = Label.new()
	lbl.text = label_txt
	parent.add_child(lbl)
	var sl: HSlider = _make_slider(parent, 0.0, 1.0, 0.05, func(v: float) -> void: AudioManager.set_bus_volume(bus_name, v))
	sl.value = AudioManager.get_bus_volume(bus_name)
