extends Control
## 主菜单 v2.3「原版骨架 · 精密仪器细节」：
## 回到用户熟悉的原版奶油主色 + 右侧小方块轻跳 + 干净菜单排版，不放大场面、不放长入场动画。
## 参考网上大厂 Skill 规则：anthropics/skills·frontend-design（克制、去模板卡片与中点堆砌）、
## emilkowalski/skills·emil-design-eng（120–160ms 反馈、外框不动、强 ease-out、减少常驻运动）、
## pbakaus/impeccable·bolder/animate（一个材质概念贯穿到底、静音优先、reduced motion）。
## 复用 Lucian #372 星数进度条与 #435 弹簧 Toast（仅在用户操作后提示）。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const Daily = preload("res://scripts/data/DailyChallenge.gd")
const BackdropScript = preload("res://scripts/ui/MenuBackdrop.gd")
const MenuCleanButton = preload("res://scripts/ui/MenuCleanButton.gd")
const LucianProgressBar = preload("res://scripts/ui/LucianProgressBar.gd")
const LucianToast = preload("res://scripts/ui/LucianToast.gd")

var _start_button: Button
var _continue_button: Button
var _daily_button: Button
var _checkin_button: Button
var _journal_button: Button
var _char_button: Button
var _help_button: Button
var _quit_button: Button
var _help_overlay: Control
var _help_close_button: Button
var _rebind_panel: Control
var _daily_hint: Label
var _progress_label: Label
var _star_bar
var _device_label: Label
var _touch_state_label: Label
var _touch_buttons: Dictionary = {}

var _backdrop: Control
var _content_root: Control
var _lang_box: Control


func _ready() -> void:
	theme = UiKit.make_theme()
	_build_backdrop()
	_build_content()
	_build_language_selector()
	_build_help_overlay()
	_build_rebind_panel()
	_refresh_progress()

	GameManager.theme_changed.connect(_on_theme_or_progress)
	GameManager.progress_changed.connect(_on_theme_or_progress)
	GameManager.checkin_changed.connect(_on_theme_or_progress)
	_continue_button.call_deferred("grab_focus")


func _build_backdrop() -> void:
	_backdrop = BackdropScript.new()
	_backdrop.set("show_hero", true)
	_backdrop.set("animate_hero", true)
	_backdrop.set("interactive_showcase", true)
	_backdrop.set("show_precision", true)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_backdrop)
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.connect("swatch_picked", _on_quick_swatch)
	_backdrop.connect("hero_poked", _on_hero_poked)


func _on_quick_swatch(id: String) -> void:
	if GameManager.character_id == id:
		return
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.set_character(id)
	# 按钮静态样式随主题色重建
	_apply_button_themes()


func _on_hero_poked() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("jump", -12.0)


func _on_theme_or_progress() -> void:
	theme = UiKit.make_theme()
	_apply_button_themes()
	_refresh_progress()
	if _star_bar != null:
		_star_bar.track_color = UiKit.C_ACCENT_PALE_2
		_star_bar.fill_color = UiKit.C_ORANGE
		_star_bar.queue_redraw()


func _make_clean(text: String, variant: String, x: float, y: float, w: float, h: float, fsz: int) -> Button:
	var b := MenuCleanButton.new()
	b.text = text
	b.variant = variant
	b.font_size = fsz
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	b.custom_minimum_size = Vector2(w, h)
	b.focus_mode = Control.FOCUS_ALL
	_content_root.add_child(b)
	return b


func _build_content() -> void:
	_content_root = Control.new()
	_content_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content_root)
	_content_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 顶部眉标（小方块 + 中文小标签，不堆大写英文）
	var eyebrow_mark := UiKit.make_rect(UiKit.C_ORANGE, Vector2(12, 12))
	eyebrow_mark.position = Vector2(116, 81)
	_content_root.add_child(eyebrow_mark)
	var eyebrow := UiKit.make_label(I18n.t("app_label"), 15, UiKit.C_ORANGE_DARK, true)
	eyebrow.position = Vector2(136, 76)
	_content_root.add_child(eyebrow)

	# 原版大标题与英文铭牌、副标题
	var title := UiKit.make_label("橙方跃动", 54, UiKit.C_SLATE, true)
	title.position = Vector2(112, 102)
	_content_root.add_child(title)

	var en_title := UiKit.make_label("O R A N G E   R O L L", 13, UiKit.C_ORANGE_DARK, true)
	en_title.position = Vector2(116, 172)
	_content_root.add_child(en_title)

	var tag := UiKit.make_label(I18n.t("app_tagline"), 15, UiKit.C_MUTED)
	tag.position = Vector2(116, 196)
	_content_root.add_child(tag)

	# 发丝分隔线（一小段主题色压住节奏）
	var line_bg := UiKit.make_rect(UiKit.C_ACCENT_PALE_2, Vector2(420, 2))
	line_bg.position = Vector2(116, 234)
	_content_root.add_child(line_bg)
	var line_accent := UiKit.make_rect(UiKit.C_ORANGE, Vector2(56, 2))
	line_accent.position = Vector2(116, 234)
	_content_root.add_child(line_accent)

	# 主继续按钮（整宽，右端小字标注即将进入的关卡号）
	_continue_button = _make_clean(I18n.t("menu_continue"), "primary", 116, 248, 420, 50, 20)
	_continue_button.pressed.connect(_on_continue_pressed)

	# 2x3 紧凑双列网格：比原版 8 个单列按钮更短更稳，签到位于第一行右侧显眼位置（不塞角落、不挡右侧主角）
	_start_button = _make_clean(I18n.t("menu_start"), "normal", 116, 310, 204, 42, 16)
	_start_button.pressed.connect(_on_start_pressed)

	_checkin_button = _make_clean(I18n.t("menu_checkin"), "accent", 332, 310, 204, 42, 16)
	_checkin_button.pressed.connect(_on_checkin_pressed)

	_daily_button = _make_clean(I18n.t("menu_daily"), "normal", 116, 360, 204, 42, 16)
	_daily_button.pressed.connect(_on_daily_pressed)

	_char_button = _make_clean(I18n.t("menu_char"), "normal", 332, 360, 204, 42, 16)
	_char_button.pressed.connect(_on_char_pressed)

	_journal_button = _make_clean(I18n.t("menu_journal"), "normal", 116, 410, 204, 42, 16)
	_journal_button.pressed.connect(_on_journal_pressed)

	_help_button = _make_clean(I18n.t("menu_help"), "normal", 332, 410, 204, 42, 16)
	_help_button.pressed.connect(_on_help_pressed)

	# 退出做成低存在感整宽细条，仍在菜单组内、不占视觉焦点
	_quit_button = _make_clean(I18n.t("menu_quit"), "quiet", 116, 462, 420, 32, 14)
	_quit_button.pressed.connect(_on_quit_pressed)

	# 进度摘要与 #372 星数条
	_progress_label = UiKit.make_label("", 14, UiKit.C_MUTED)
	_progress_label.position = Vector2(116, 508)
	_content_root.add_child(_progress_label)

	_daily_hint = UiKit.make_label("", 13, UiKit.C_ORANGE_DARK, true)
	_daily_hint.position = Vector2(116, 530)
	_content_root.add_child(_daily_hint)

	_star_bar = LucianProgressBar.new()
	_star_bar.position = Vector2(116, 558)
	_star_bar.size = Vector2(420, 14)
	_star_bar.custom_minimum_size = Vector2(420, 14)
	_star_bar.configure(UiKit.C_ACCENT_PALE_2, UiKit.C_ORANGE, 6.0)
	_content_root.add_child(_star_bar)

	# 左下版本页脚（地面平台上方，克制的小字）
	var footer := UiKit.make_label(I18n.t("menu_footer"), 12, UiKit.C_MUTED)
	footer.position = Vector2(116, 606)
	_content_root.add_child(footer)

	# 入场只做 0.2s 极轻淡入（无位移、无弹跳、无闪烁，打开菜单数十次也不觉得烦）
	_content_root.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_content_root, "modulate:a", 1.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _apply_button_themes() -> void:
	# 自定义绘制的按钮在 _draw 中直接读取 UiKit 动态色，无需换 StyleBox，仅重绘
	for b_v in [_continue_button, _start_button, _daily_button, _checkin_button, _journal_button, _char_button, _help_button, _quit_button]:
		if b_v != null:
			b_v.queue_redraw()


func _refresh_progress() -> void:
	var next_idx := GameManager.next_unplayed_index()
	var info: Dictionary = Catalog.LEVELS[next_idx]
	_continue_button.text = I18n.t("menu_continue")
	_continue_button.set("tag_text", str(info["id"]))
	_continue_button.queue_redraw()

	_start_button.text = I18n.t("menu_start")
	_daily_button.text = I18n.t("menu_daily")
	_daily_button.set("tag_text", I18n.t("mc_mirror_short") if Daily.is_mirror(Daily.today_key()) else I18n.t("mc_classic_short"))
	_char_button.text = I18n.t("menu_char")
	_journal_button.text = I18n.t("menu_journal")
	_help_button.text = I18n.t("menu_help")
	_quit_button.text = I18n.t("menu_quit")

	var can_ci := GameManager.can_checkin_today()
	_checkin_button.set("tag_text", "")
	_checkin_button.set("show_dot", can_ci)
	_checkin_button.tooltip_text = I18n.t("mc_ci_ready") if can_ci else I18n.t("ci_sub")
	_checkin_button.queue_redraw()

	var cleared := 0
	for i in range(Catalog.LEVELS.size()):
		if GameManager.get_best_time(i) >= 0.0:
			cleared += 1
	_progress_label.text = _progress_text(cleared)

	var key := Daily.today_key()
	var rec: Dictionary = GameManager.daily_record
	if str(rec.get("date", "")) == key:
		_daily_hint.text = "%s  %s" % [I18n.t("daily_today"), I18n.t("daily_best") % GameManager.format_time(float(rec.get("time", 0.0)))]
	else:
		_daily_hint.text = _daily_subtitle_text()

	if _star_bar != null:
		_star_bar.set_ratio(GameManager.get_total_stars() / float(Catalog.LEVELS.size() * 3), false, false)
	for b_v in [_start_button, _daily_button, _char_button, _journal_button, _help_button, _quit_button]:
		b_v.queue_redraw()


func _progress_text(cleared: int) -> String:
	var tot := Catalog.LEVELS.size()
	var st := GameManager.get_total_stars()
	match GameManager.language:
		"en":
			return "Cleared %d / %d     Stars %d / %d" % [cleared, tot, st, tot * 3]
		"ja":
			return "クリア %d / %d     星 %d / %d" % [cleared, tot, st, tot * 3]
		"ko":
			return "클리어 %d / %d     별 %d / %d" % [cleared, tot, st, tot * 3]
		_:
			return "已通关 %d / %d 关     星数 %d / %d" % [cleared, tot, st, tot * 3]


func _daily_subtitle_text() -> String:
	var is_m := Daily.is_mirror(Daily.today_key())
	match GameManager.language:
		"en":
			return "%s   %s" % [Daily.today_key(), "Mirrored daily" if is_m else "Classic daily"]
		"ja":
			return "%s   %s" % [Daily.today_key(), "今日は反転モード" if is_m else "今日は通常モード"]
		"ko":
			return "%s   %s" % [Daily.today_key(), "오늘은 반전 모드" if is_m else "오늘은 기본 모드"]
		_:
			return "%s   %s" % [Daily.today_key(), "今日为镜像关卡" if is_m else "今日为经典关卡"]


func _show_menu_toast(msg: String) -> void:
	for ch in get_children():
		if ch.get_script() == LucianToast:
			ch.queue_free()
	var t: PanelContainer = LucianToast.new()
	t.message = msg
	t.duration = 2.4
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	t.set_deferred("offset_left", -220.0)
	t.set_deferred("offset_right", 220.0)
	t.set_deferred("offset_top", -96.0)
	t.set_deferred("offset_bottom", -56.0)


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
