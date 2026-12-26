extends Control
## 主菜单：标题、开始/操作说明/退出、进度摘要与操作说明弹窗。
## 所有操作（键盘与触屏）统一收在「操作说明」里，主界面保持简洁。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const BackdropScript = preload("res://scripts/ui/MenuBackdrop.gd")
const Daily = preload("res://scripts/data/DailyChallenge.gd")
const LucianProgressBar = preload("res://scripts/ui/LucianProgressBar.gd")

## Lucian UX/UI Prompt #372 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#372

var _start_button: Button
var _continue_button: Button
var _daily_button: Button
var _checkin_button: Button
var _journal_button: Button
var _daily_hint: Label
var _star_bar
var _char_button: Button
var _help_button: Button
var _quit_button: Button
var _help_overlay: Control
var _help_close_button: Button
var _rebind_panel: Control
var _progress_label: Label
var _device_label: Label
var _touch_state_label: Label
var _touch_buttons: Dictionary = {}


func _ready() -> void:
	theme = UiKit.make_theme()
	_build_backdrop()
	_build_content()
	_build_language_selector()
	_build_help_overlay()
	_build_rebind_panel()
	_refresh_progress()
	_continue_button.call_deferred("grab_focus")


func _build_backdrop() -> void:
	var bg: Control = BackdropScript.new()
	bg.set("show_hero", true)
	bg.set("animate_hero", true)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _build_content() -> void:
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	panel.anchor_left = 0.0
	panel.anchor_top = 0.0
	panel.anchor_right = 0.0
	panel.anchor_bottom = 0.0
	panel.offset_left = 84.0
	panel.offset_top = 12.0
	panel.offset_right = 700.0
	panel.offset_bottom = 668.0

	# 顶部小标签
	var eyebrow := HBoxContainer.new()
	eyebrow.add_theme_constant_override("separation", 10)
	eyebrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mark := UiKit.make_rect(UiKit.C_ORANGE, Vector2(14, 14))
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	eyebrow.add_child(mark)
	eyebrow.add_child(UiKit.make_label(I18n.t("app_label"), 18, UiKit.C_ORANGE_DARK, true))
	panel.add_child(eyebrow)
	panel.add_child(UiKit.make_spacer(Vector2(0, 4)))

	# 标题
	panel.add_child(UiKit.make_label("橙方跃动", 56, UiKit.C_SLATE, true))
	panel.add_child(UiKit.make_label("O R A N G E   R O L L", 15, UiKit.C_ORANGE_DARK, true))
	panel.add_child(UiKit.make_spacer(Vector2(0, 4)))
	panel.add_child(UiKit.make_label(I18n.t("app_tagline"), 18, UiKit.C_MUTED))
	panel.add_child(UiKit.make_spacer(Vector2(0, 10)))

	# 按钮组
	var buttons := VBoxContainer.new()
	buttons.add_theme_constant_override("separation", 3)
	buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(buttons)

	_continue_button = UiKit.make_button(I18n.t("menu_continue"), true, 360.0, 42.0, 20)
	_continue_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_continue_button.pressed.connect(_on_continue_pressed)
	buttons.add_child(_continue_button)

	_start_button = UiKit.make_button(I18n.t("menu_start"), false, 360.0, 36.0, 17)
	_start_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_start_button.pressed.connect(_on_start_pressed)
	buttons.add_child(_start_button)

	_daily_button = UiKit.make_button(I18n.t("menu_daily"), false, 360.0, 36.0, 17)
	_daily_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_daily_button.pressed.connect(_on_daily_pressed)
	buttons.add_child(_daily_button)

	_checkin_button = UiKit.make_button(I18n.t("menu_checkin"), false, 360.0, 36.0, 17)
	_checkin_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_checkin_button.tooltip_text = I18n.t("ci_sub")
	_checkin_button.pressed.connect(_on_checkin_pressed)
	buttons.add_child(_checkin_button)
	if GameManager.can_checkin_today():
		# 今日未签到时的提醒小方块
		var dot := UiKit.make_rect(Color("#FFD43B"), Vector2(10, 10))
		_checkin_button.add_child(dot)
		dot.position = Vector2(330, 14)

	_journal_button = UiKit.make_button(I18n.t("menu_journal"), false, 360.0, 36.0, 17)
	_journal_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_journal_button.pressed.connect(_on_journal_pressed)
	buttons.add_child(_journal_button)

	_char_button = UiKit.make_button(I18n.t("menu_char"), false, 360.0, 36.0, 17)
	_char_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_char_button.pressed.connect(_on_char_pressed)
	buttons.add_child(_char_button)

	_help_button = UiKit.make_button(I18n.t("menu_help"), false, 360.0, 36.0, 17)
	_help_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_help_button.pressed.connect(_on_help_pressed)
	buttons.add_child(_help_button)

	_quit_button = UiKit.make_button(I18n.t("menu_quit"), false, 360.0, 36.0, 17)
	_quit_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_quit_button.pressed.connect(_on_quit_pressed)
	buttons.add_child(_quit_button)

	panel.add_child(UiKit.make_spacer(Vector2(0, 6)))
	_progress_label = UiKit.make_label("", 15, UiKit.C_MUTED)
	panel.add_child(_progress_label)
	_daily_hint = UiKit.make_label("", 14, UiKit.C_ORANGE_DARK, true)
	panel.add_child(_daily_hint)
	_star_bar = LucianProgressBar.new()
	_star_bar.custom_minimum_size = Vector2(360.0, 18.0)
	_star_bar.configure(UiKit.C_ACCENT_PALE_2, UiKit.C_ORANGE, 6.0)
	panel.add_child(_star_bar)

	# 左下角版本信息
	var footer := UiKit.make_label(I18n.t("menu_footer"), 15, Color("#C9D5E3"))
	add_child(footer)
	footer.anchor_left = 0.0
	footer.anchor_top = 1.0
	footer.anchor_right = 0.0
	footer.anchor_bottom = 1.0
	footer.offset_left = 84.0
	footer.offset_top = -44.0
	footer.offset_right = 560.0
	footer.offset_bottom = -20.0


func _build_language_selector() -> void:
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	box.anchor_left = 1.0
	box.anchor_top = 0.0
	box.anchor_right = 1.0
	box.anchor_bottom = 0.0
	box.offset_left = -330.0
	box.offset_top = 24.0
	box.offset_right = -64.0
	box.offset_bottom = 70.0
	box.alignment = BoxContainer.ALIGNMENT_END

	var label := UiKit.make_label(I18n.t("menu_language"), 16, UiKit.C_ORANGE_DARK, true)
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(label)

	var option := OptionButton.new()
	option.name = "LanguageOption"
	option.custom_minimum_size = Vector2(160, 42)
	option.focus_mode = Control.FOCUS_ALL
	option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	option.add_theme_font_override("font", UiKit.regular_font())
	option.add_theme_font_size_override("font_size", 16)
	option.add_theme_color_override("font_color", UiKit.C_TEXT_LIGHT)
	option.add_theme_color_override("font_hover_color", UiKit.C_TEXT_LIGHT)
	option.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_SLATE, UiKit.C_SLATE_LIGHT, 2, 12.0, 6.0))
	option.add_theme_stylebox_override("hover", UiKit.make_style_box(Color("#3A4C63"), UiKit.C_TEAL, 2, 12.0, 6.0))
	option.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_ORANGE, 3, 12.0, 6.0))
	for i in range(I18n.LANGUAGES.size()):
		option.add_item(str(I18n.LANGUAGES[i]["name"]))
		var code := str(I18n.LANGUAGES[i]["code"])
		if code == GameManager.language:
			option.selected = i
	option.item_selected.connect(_on_language_selected.bind(option))
	box.add_child(option)


func _on_language_selected(_index: int, option: OptionButton) -> void:
	if option.selected < 0 or option.selected >= I18n.LANGUAGES.size():
		return
	var code := str(I18n.LANGUAGES[option.selected]["code"])
	GameManager.set_language(code)
	if AudioManager != null:
		AudioManager.play_sfx("click")
	get_tree().call_deferred("reload_current_scene")


func _build_help_overlay() -> void:
	_help_overlay = Control.new()
	_help_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_help_overlay.visible = false
	add_child(_help_overlay)
	_help_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var dim := ColorRect.new()
	dim.color = Color(0.07, 0.10, 0.14, 0.66)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_help_overlay.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_help_overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := UiKit.make_panel(UiKit.C_CREAM, UiKit.C_SLATE, 3, 30.0)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	box.custom_minimum_size.x = 820.0
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	# 标题行：标题 + 当前设备
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 16)
	title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(title_row)
	title_row.add_child(UiKit.make_label(I18n.t("menu_help"), 34, UiKit.C_SLATE, true))
	var title_spacer := UiKit.make_spacer(Vector2(0, 0))
	title_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title_spacer)
	_device_label = UiKit.make_label("", 15, UiKit.C_MUTED)
	_device_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_row.add_child(_device_label)

	var divider := UiKit.make_rect(UiKit.C_ORANGE, Vector2(64, 4))
	divider.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_child(divider)
	box.add_child(UiKit.make_spacer(Vector2(0, 2)))

	# 键盘 / 触屏 对照表
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 7)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(grid)

	var headers := [I18n.t("help_operation"), I18n.t("help_keyboard"), I18n.t("help_touch")]
	for i in range(headers.size()):
		var h := UiKit.make_label(headers[i], 14, UiKit.C_ORANGE_DARK if i > 0 else UiKit.C_MUTED, true)
		if i == 0:
			h.custom_minimum_size.x = 56.0
		elif i == 1:
			h.custom_minimum_size.x = 340.0
		else:
			h.custom_minimum_size.x = 344.0
		grid.add_child(h)

	var rows := [
		[I18n.t("help_move"), I18n.t("help_move_key"), I18n.t("help_move_touch")],
		[I18n.t("help_jump"), I18n.t("help_jump_key"), I18n.t("help_jump_touch")],
		[I18n.t("help_pause"), I18n.t("help_pause_key"), I18n.t("help_pause_touch")],
		[I18n.t("help_restart"), I18n.t("help_restart_key"), I18n.t("help_restart_touch")],
		[I18n.t("help_confirm"), I18n.t("help_confirm_key"), I18n.t("help_confirm_touch")],
	]
	for row in rows:
		grid.add_child(UiKit.make_label(row[0], 17, UiKit.C_MUTED, true))
		grid.add_child(UiKit.make_label(row[1], 17, UiKit.C_TEXT))
		grid.add_child(UiKit.make_label(row[2], 17, UiKit.C_TEXT))

	box.add_child(UiKit.make_spacer(Vector2(0, 2)))

	# 触屏按键模式：自动 / 开启 / 关闭
	var touch_panel := UiKit.make_panel(Color("#F3E7D6"), Color("#E0CFB8"), 2, 12.0)
	box.add_child(touch_panel)
	var touch_row := HBoxContainer.new()
	touch_row.add_theme_constant_override("separation", 8)
	touch_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_panel.add_child(touch_row)
	touch_row.add_child(UiKit.make_label(I18n.t("help_touch_label"), 18, UiKit.C_SLATE, true))
	touch_row.add_child(UiKit.make_spacer(Vector2(10, 0)))
	_touch_state_label = UiKit.make_label("", 15, UiKit.C_MUTED)
	_touch_state_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_touch_state_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	touch_row.add_child(_touch_state_label)
	var modes := [["auto", I18n.t("help_touch_auto")], ["on", I18n.t("help_touch_on")], ["off", I18n.t("help_touch_off")]]
	for item in modes:
		var btn := Button.new()
		btn.text = item[1]
		btn.custom_minimum_size = Vector2(76, 36)
		btn.focus_mode = Control.FOCUS_ALL
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_override("font", UiKit.bold_font())
		btn.add_theme_font_size_override("font_size", 16)
		btn.pressed.connect(_on_touch_mode_pressed.bind(item[0]))
		touch_row.add_child(btn)
		_touch_buttons[item[0]] = btn

	var note := UiKit.make_label(I18n.t("help_note"), 15, UiKit.C_MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 820.0
	box.add_child(note)

	var gamepad_note := UiKit.make_label(I18n.t("help_gamepad"), 15, UiKit.C_MUTED)
	gamepad_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gamepad_note.custom_minimum_size.x = 820.0
	box.add_child(gamepad_note)
	box.add_child(UiKit.make_spacer(Vector2(0, 4)))

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 14)
	action_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(action_row)
	var rebind_button := UiKit.make_button(I18n.t("rebind_open"), false, 220.0, 50.0, 20)
	rebind_button.pressed.connect(_show_rebind)
	action_row.add_child(rebind_button)
	_help_close_button = UiKit.make_button(I18n.t("help_close"), true, 240.0, 50.0, 20)
	_help_close_button.pressed.connect(_hide_help)
	action_row.add_child(_help_close_button)
	_refresh_help_state()


func _build_rebind_panel() -> void:
	var panel: Control = load("res://scripts/ui/RebindPanel.gd").new()
	panel.name = "RebindPanel"
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rebind_panel = panel


func _show_rebind() -> void:
	if _rebind_panel != null:
		_rebind_panel.call("open")


func _hide_rebind() -> void:
	if _rebind_panel != null:
		_rebind_panel.call("close")


func _refresh_progress() -> void:
	var cleared := 0
	for i in range(Catalog.LEVELS.size()):
		if GameManager.get_best_time(i) >= 0.0:
			cleared += 1
	_progress_label.text = I18n.t("menu_progress") % [cleared, Catalog.LEVELS.size(), GameManager.get_total_stars(), Catalog.LEVELS.size() * 3, GameManager.best_streak]
	if _star_bar != null:
		_star_bar.call_deferred("set_ratio", float(GameManager.get_total_stars()) / float(Catalog.LEVELS.size() * 3), true, true)
	var next_idx := GameManager.next_unplayed_index()
	var info: Dictionary = Catalog.LEVELS[next_idx]
	_continue_button.text = "%s  ·  %s  %s" % [I18n.t("menu_continue"), str(info["id"]), I18n.level_name(next_idx)]
	var key := Daily.today_key()
	var rec: Dictionary = GameManager.daily_record
	if str(rec.get("date", "")) == key:
		_daily_hint.text = "%s  ·  %s" % [I18n.t("daily_today"), I18n.t("daily_best") % GameManager.format_time(float(rec.get("time", 0.0)))]
	else:
		_daily_hint.text = I18n.t("daily_first")


func _refresh_help_state() -> void:
	_device_label.text = I18n.t("device_label") % GameManager.get_device_label()
	var mode := GameManager.touch_mode
	if mode == "auto":
		_touch_state_label.text = I18n.t("help_touch_auto_show") if GameManager.is_mobile_device() else I18n.t("help_touch_auto_hide")
	elif mode == "on":
		_touch_state_label.text = I18n.t("help_touch_on_desc")
	else:
		_touch_state_label.text = I18n.t("help_touch_off_desc")
	for key in _touch_buttons.keys():
		_apply_touch_button_style(_touch_buttons[key], key == mode)


func _apply_touch_button_style(button: Button, selected: bool) -> void:
	if selected:
		button.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_ORANGE, UiKit.C_ORANGE_DARK, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("hover", UiKit.make_style_box(UiKit.C_ORANGE_HOVER, UiKit.C_ORANGE_DARK, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("pressed", UiKit.make_style_box(UiKit.C_ORANGE_PRESSED, UiKit.C_ORANGE_DARK, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_SLATE, 3, 10.0, 6.0))
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(state, UiKit.C_TEXT)
	else:
		button.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_CREAM, Color("#CBBBA5"), 2, 10.0, 6.0))
		button.add_theme_stylebox_override("hover", UiKit.make_style_box(Color("#FFF0DD"), UiKit.C_ORANGE, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("pressed", UiKit.make_style_box(Color("#F0E2D0"), UiKit.C_ORANGE_DARK, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_ORANGE, 3, 10.0, 6.0))
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(state, UiKit.C_SLATE)


func _on_touch_mode_pressed(mode: String) -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.set_touch_mode(mode)
	_refresh_help_state()


func _show_help() -> void:
	_refresh_help_state()
	_help_overlay.visible = true
	_help_close_button.call_deferred("grab_focus")


func _hide_help() -> void:
	_help_overlay.visible = false
	_continue_button.call_deferred("grab_focus")


func _on_start_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_level_select()


func _on_continue_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.start_level(GameManager.next_unplayed_index())


func _on_daily_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("daily")
	GameManager.start_daily()


func _on_checkin_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_checkin()


func _on_journal_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_journal()


func _on_char_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_character_select()


func _on_help_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	_show_help()


func _on_quit_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if _rebind_panel != null and _rebind_panel.visible:
		if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
			_hide_rebind()
			get_viewport().set_input_as_handled()
		return
	if _help_overlay != null and _help_overlay.visible:
		if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
			_hide_help()
			get_viewport().set_input_as_handled()
