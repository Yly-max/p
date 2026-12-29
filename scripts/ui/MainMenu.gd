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
const ProgressMatrix = preload("res://scripts/ui/MenuProgressMatrix.gd")
const MenuIcons = preload("res://scripts/ui/MenuIcons.gd")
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
var _star_label: Label
var _matrix
var _version_label: Label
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
	_on_theme_or_progress()


func _on_hero_poked() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("jump", -12.0)


func _on_theme_or_progress() -> void:
	theme = UiKit.make_theme()
	_apply_button_themes()
	_refresh_progress()
	if _matrix != null:
		_matrix.refresh_matrix()
	if _content_root != null:
		for ch in _content_root.get_children():
			if ch.has_meta("dynamic_glyph"):
				ch.queue_redraw()


func _make_clean(text: String, variant: String, x: float, y: float, w: float, h: float, fsz: int, icon: String = "", mode: String = "row") -> Button:
	var b := MenuCleanButton.new()
	b.text = text
	b.variant = variant
	b.icon_kind = icon
	b.content_mode = mode
	b.font_size = fsz
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	b.custom_minimum_size = Vector2(w, h)
	b.focus_mode = Control.FOCUS_ALL
	_content_root.add_child(b)
	return b


func _make_glyph(parent: Control, kind: String, center: Vector2, sz: float, use_orange: bool) -> Control:
	var g := Control.new()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.size = Vector2(sz, sz)
	g.position = center - Vector2(sz, sz) * 0.5
	g.set_meta("dynamic_glyph", true)
	parent.add_child(g)
	g.draw.connect(func() -> void:
		var col: Color = UiKit.C_ORANGE if use_orange else UiKit.C_YELLOW
		var acc: Color = UiKit.C_ORANGE_DARK if use_orange else UiKit.C_ORANGE
		MenuIcons.draw_icon(g, kind, Vector2(sz, sz) * 0.5, sz, col, acc)
	)
	return g


func _build_content() -> void:
	_content_root = Control.new()
	_content_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content_root)
	_content_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# 极简直白品牌区：只要主标题 + 小方标 ORANGE ROLL，不写副标题与眉标长句
	var title := UiKit.make_label("橙方跃动", 58, UiKit.C_SLATE, true)
	title.position = Vector2(74, 48)
	_content_root.add_child(title)

	# 标题右侧一颗静态小橙方（品牌句点）
	var seal := UiKit.make_rect(UiKit.C_ORANGE, Vector2(18, 18))
	seal.position = Vector2(320, 86)
	_content_root.add_child(seal)

	var en_mark := UiKit.make_rect(UiKit.C_ORANGE, Vector2(12, 12))
	en_mark.position = Vector2(78, 125)
	_content_root.add_child(en_mark)
	var en_title := UiKit.make_label("ORANGE ROLL", 14, UiKit.C_ORANGE_DARK, true)
	en_title.position = Vector2(98, 118)
	_content_root.add_child(en_title)

	# 主行动块：大号橙色起跑板 + 右侧深墨关卡铭牌
	_continue_button = _make_clean(I18n.t("mc_go_short"), "primary", 78, 166, 476, 86, 26, "play", "row")
	_continue_button.pressed.connect(_on_continue_pressed)

	# 6 枚图标按键砖（3x2）：几何图标为主，文字压缩到 2 字短签
	_start_button = _make_clean(I18n.t("mc_select_short"), "normal", 78, 272, 150, 112, 16, "grid", "tile")
	_start_button.pressed.connect(_on_start_pressed)

	_checkin_button = _make_clean(I18n.t("mc_ci_short"), "accent", 241, 272, 150, 112, 16, "stamp", "tile")
	_checkin_button.pressed.connect(_on_checkin_pressed)

	_daily_button = _make_clean(I18n.t("mc_daily_short"), "normal", 404, 272, 150, 112, 16, "calendar", "tile")
	_daily_button.pressed.connect(_on_daily_pressed)

	_char_button = _make_clean(I18n.t("mc_char_short"), "normal", 78, 398, 150, 112, 16, "cube", "tile")
	_char_button.pressed.connect(_on_char_pressed)

	_journal_button = _make_clean(I18n.t("mc_journal_short"), "normal", 241, 398, 150, 112, 16, "note", "tile")
	_journal_button.pressed.connect(_on_journal_pressed)

	_help_button = _make_clean(I18n.t("mc_help_short"), "normal", 404, 398, 150, 112, 16, "gamepad", "tile")
	_help_button.pressed.connect(_on_help_pressed)

	# 悬停任一块时让右侧方核光圈轻轻响应一次（纯微交互，不放大表演）
	var btns := [
		[_start_button, -0.6], [_checkin_button, 0.0], [_daily_button, 0.6],
		[_char_button, -0.6], [_journal_button, 0.0], [_help_button, 0.6],
	]
	for item in btns:
		var b: Button = item[0]
		var dx: float = item[1]
		b.mouse_entered.connect(func() -> void:
			if _backdrop != null and _backdrop.has_method("pulse_core"):
				_backdrop.call("pulse_core", 0.32, dx)
		)

	# 60 格章节方阵 + 纯数字/星级摘要（零句子）
	_matrix = ProgressMatrix.new()
	_matrix.position = Vector2(80, 538)
	_matrix.level_picked.connect(_on_matrix_level_picked)
	_content_root.add_child(_matrix)

	_progress_label = UiKit.make_label("", 25, UiKit.C_SLATE, true)
	_progress_label.position = Vector2(248, 534)
	_content_root.add_child(_progress_label)

	# 方阵色阶小图例：[浅][中][深] + 小星标（纯几何，无文字）
	for i in range(3):
		var shade := UiKit.make_rect(UiKit.C_ACCENT_PALE_2 if i == 0 else (UiKit.C_ORANGE.lightened(0.24) if i == 1 else UiKit.C_ORANGE), Vector2(9, 9))
		shade.position = Vector2(250 + float(i) * 14, 580)
		_content_root.add_child(shade)
	_make_glyph(_content_root, "star", Vector2(302, 584.5), 16.0, true)

	_make_glyph(_content_root, "star", Vector2(260, 614), 20.0, false)
	_star_label = UiKit.make_label("", 17, UiKit.C_ORANGE_DARK, true)
	_star_label.position = Vector2(278, 603)
	_content_root.add_child(_star_label)

	_quit_button = _make_clean(I18n.t("mc_quit_short"), "quiet", 404, 579, 150, 44, 15, "power", "row")
	_quit_button.pressed.connect(_on_quit_pressed)

	# 兼容字段保留（不在主界面展示成句的每日日期说明）
	_daily_hint = UiKit.make_label("", 12, UiKit.C_ORANGE_DARK)
	_daily_hint.visible = false
	_content_root.add_child(_daily_hint)
	_version_label = UiKit.make_label(I18n.t("menu_footer"), 11, UiKit.C_MUTED)
	_version_label.position = Vector2(80, 644)
	_content_root.add_child(_version_label)

	# 入场只做 0.2s 极轻淡入
	_content_root.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_content_root, "modulate:a", 1.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _on_matrix_level_picked(idx: int) -> void:
	if idx < 0 or idx >= GameManager.unlocked:
		return
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.start_level(idx)


func _apply_button_themes() -> void:
	for b_v in [_continue_button, _start_button, _daily_button, _checkin_button, _journal_button, _char_button, _help_button, _quit_button]:
		if b_v != null:
			b_v.queue_redraw()


func _refresh_progress() -> void:
	var next_idx := GameManager.next_unplayed_index()
	var info: Dictionary = Catalog.LEVELS[next_idx]
	_continue_button.text = I18n.t("mc_go_short")
	_continue_button.set("tag_text", str(info["id"]))
	_continue_button.set("icon_kind", "play")
	_continue_button.tooltip_text = I18n.level_name(next_idx)

	_start_button.text = I18n.t("mc_select_short")
	_start_button.set("icon_kind", "grid")

	_checkin_button.text = I18n.t("mc_ci_short")
	_checkin_button.set("icon_kind", "stamp")

	_daily_button.text = I18n.t("mc_daily_short")
	_daily_button.set("icon_kind", "calendar")
	var is_mirror := Daily.is_mirror(Daily.today_key())
	_daily_button.set("mini_badge", "mirror" if is_mirror else "classic")
	_daily_button.tooltip_text = "%s  ·  %s" % [Daily.today_key(), I18n.t("mc_mirror_short") if is_mirror else I18n.t("mc_classic_short")]

	_char_button.text = I18n.t("mc_char_short")
	_char_button.set("icon_kind", "cube")
	_journal_button.text = I18n.t("mc_journal_short")
	_journal_button.set("icon_kind", "note")
	_help_button.text = I18n.t("mc_help_short")
	_help_button.set("icon_kind", "gamepad")
	_quit_button.text = I18n.t("mc_quit_short")

	var can_ci := GameManager.can_checkin_today()
	_checkin_button.set("tag_text", "")
	_checkin_button.set("show_dot", can_ci)
	_checkin_button.tooltip_text = I18n.t("mc_ci_ready") if can_ci else I18n.t("ci_sub")

	var cleared := 0
	for i in range(Catalog.LEVELS.size()):
		if GameManager.get_best_time(i) >= 0.0:
			cleared += 1
	_progress_label.text = "%d/%d" % [cleared, Catalog.LEVELS.size()]
	_star_label.text = "%d / %d" % [GameManager.get_total_stars(), Catalog.LEVELS.size() * 3]
	_daily_hint.text = ""
	if _version_label != null:
		_version_label.text = I18n.t("menu_footer")
	if _matrix != null:
		_matrix.refresh_matrix()
	_apply_button_themes()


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
	# 右上角只保留地球小方标 + 轻量浅色下拉，不再写「语言」二字，也不用大黑块压住画面
	var icon_host := Control.new()
	icon_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icon_host)
	icon_host.anchor_left = 1.0
	icon_host.anchor_right = 1.0
	icon_host.anchor_top = 0.0
	icon_host.anchor_bottom = 0.0
	icon_host.offset_left = -244.0
	icon_host.offset_right = -214.0
	icon_host.offset_top = 24.0
	icon_host.offset_bottom = 54.0
	icon_host.draw.connect(func() -> void:
		MenuIcons.draw_icon(icon_host, "globe", Vector2(15, 15), 24.0, UiKit.C_ORANGE_DARK)
	)

	var option := OptionButton.new()
	option.name = "LanguageOption"
	option.focus_mode = Control.FOCUS_ALL
	option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	option.add_theme_font_override("font", UiKit.bold_font())
	option.add_theme_font_size_override("font_size", 15)
	option.add_theme_color_override("font_color", UiKit.C_SLATE)
	option.add_theme_color_override("font_hover_color", UiKit.C_ORANGE_DARK)
	option.add_theme_color_override("font_pressed_color", UiKit.C_ORANGE_DARK)
	option.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_CREAM, UiKit.C_ACCENT_PALE_2, 1, 12.0, 5.0))
	option.add_theme_stylebox_override("hover", UiKit.make_style_box(UiKit.C_ACCENT_PALE, UiKit.C_ORANGE, 2, 12.0, 5.0))
	option.add_theme_stylebox_override("pressed", UiKit.make_style_box(UiKit.C_ACCENT_PALE_2, UiKit.C_ORANGE_DARK, 2, 12.0, 5.0))
	option.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_ORANGE, 2, 12.0, 5.0))
	add_child(option)
	option.anchor_left = 1.0
	option.anchor_top = 0.0
	option.anchor_right = 1.0
	option.anchor_bottom = 0.0
	option.offset_left = -210.0
	option.offset_top = 22.0
	option.offset_right = -56.0
	option.offset_bottom = 62.0
	_lang_box = option

	for i in range(I18n.LANGUAGES.size()):
		option.add_item(str(I18n.LANGUAGES[i]["name"]))
		var code := str(I18n.LANGUAGES[i]["code"])
		if code == GameManager.language:
			option.selected = i
	option.item_selected.connect(_on_language_selected.bind(option))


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
