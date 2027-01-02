extends Control
## 每日签到界面：Lucian #379 生长火苗 + #386 六枚里程碑徽章（进度/翻转/扫光解锁）+ #093 庆祝纸屑。
## 奖励体系：每日签到赠「今日赠语」；累计 1/3/7/14/21/30 天解锁 6 枚限定徽章、补签卡与 4 款限定角色配色。
## 所有颜色映射到 UiKit 动态主题色（随当前角色颜色实时变化），保留矩形几何造型。

## Lucian UX/UI Prompt #379 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#379
## Lucian UX/UI Prompt #386 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#386
## Lucian UX/UI Prompt #093 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#093

const UiKit = preload("res://scripts/ui/UiKit.gd")
const CheckInData = preload("res://scripts/data/CheckInData.gd")
const ThemePalette = preload("res://scripts/data/ThemePalette.gd")
const LucianMotion = preload("res://scripts/ui/LucianMotion.gd")
const BackdropScript = preload("res://scripts/ui/MenuBackdrop.gd")
const HeroPreview = preload("res://scripts/ui/HeroPreview.gd")
const LucianStreakFlame = preload("res://scripts/ui/LucianStreakFlame.gd")
const LucianBadgeCard = preload("res://scripts/ui/LucianBadgeCard.gd")
const LucianConfetti = preload("res://scripts/ui/LucianConfetti.gd")
const LucianToast = preload("res://scripts/ui/LucianToast.gd")

var _backdrop: Control
var _flame: Control
var _badge_cards: Array = []
var _char_row: HBoxContainer
var _whisper_panel: PanelContainer
var _whisper_label: Label
var _cards_label: Label
var _makeup_btn: Button
var _makeup_hint: Label
var _total_pill: Label
var _best_pill: Label
var _badge_count_pill: Label
var _back_btn: Button
var _confetti: Control
var _busy_anim := false


func _ready() -> void:
	theme = UiKit.make_theme()
	if AudioManager != null:
		AudioManager.play_bgm("main")
	_build_backdrop()
	_build_header()
	_build_left()
	_build_right()

	_confetti = LucianConfetti.new()
	add_child(_confetti)
	_confetti.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	GameManager.theme_changed.connect(_on_theme_changed)
	GameManager.checkin_changed.connect(_on_external_checkin_changed)
	_refresh_all(false, [])
	_back_btn.call_deferred("grab_focus")


func _build_backdrop() -> void:
	_backdrop = BackdropScript.new()
	_backdrop.set("show_hero", false)
	_backdrop.set("animate_hero", false)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_backdrop)
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _build_header() -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(header)
	header.position = Vector2(56, 16)
	header.size = Vector2(1168, 90)

	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", -2)
	title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(title_box)
	title_box.add_child(UiKit.make_label(I18n.t("ci_eyebrow"), 13, UiKit.C_ORANGE_DARK, true))
	title_box.add_child(UiKit.make_label(I18n.t("ci_title"), 34, UiKit.C_SLATE, true))
	var sub := UiKit.make_label(I18n.t("ci_sub"), 13, UiKit.C_MUTED)
	sub.clip_text = true
	sub.custom_minimum_size.x = 650.0
	title_box.add_child(sub)

	var spacer := UiKit.make_spacer(Vector2(0, 0))
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	var right_box := VBoxContainer.new()
	right_box.add_theme_constant_override("separation", 8)
	right_box.alignment = BoxContainer.ALIGNMENT_CENTER
	right_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(right_box)

	var pills := HBoxContainer.new()
	pills.add_theme_constant_override("separation", 8)
	pills.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pills.alignment = BoxContainer.ALIGNMENT_END
	right_box.add_child(pills)
	_total_pill = _make_dark_pill(pills, "")
	_best_pill = _make_dark_pill(pills, "")

	_back_btn = UiKit.make_button(I18n.t("ci_back"), false, 180.0, 38.0, 16)
	_back_btn.pressed.connect(_on_back)
	right_box.add_child(_back_btn)


func _make_dark_pill(parent: Control, text: String) -> Label:
	var panel := UiKit.make_panel(UiKit.C_SLATE, UiKit.C_SLATE_LIGHT, 2, 8.0)
	parent.add_child(panel)
	var l := UiKit.make_label(text, 13, UiKit.C_ORANGE_LIGHT, true)
	l.custom_minimum_size.x = 96.0
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(l)
	return l


func _build_left() -> void:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(col)
	col.custom_minimum_size = Vector2(404, 0)
	col.position = Vector2(56, 114)
	col.size = Vector2(404, 536)

	var flame_panel := PanelContainer.new()
	flame_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flame_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	flame_panel.custom_minimum_size = Vector2(404, 380)
	col.add_child(flame_panel)

	_flame = LucianStreakFlame.new()
	_flame.custom_minimum_size = Vector2(404, 380)
	flame_panel.add_child(_flame)
	_flame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flame.offset_right = 0.0
	_flame.offset_bottom = 0.0
	_flame.day_slot_pressed.connect(_on_day_slot_pressed)
	_flame.check_button_pressed.connect(_on_check_button_pressed)

	var mpanel := UiKit.make_panel(UiKit.C_CREAM, UiKit.C_SLATE, 2, 14.0)
	mpanel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(mpanel)
	var mbox := VBoxContainer.new()
	mbox.add_theme_constant_override("separation", 8)
	mbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mpanel.add_child(mbox)

	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation", 10)
	mrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mbox.add_child(mrow)
	_cards_label = UiKit.make_label("", 17, UiKit.C_SLATE, true)
	_cards_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mrow.add_child(_cards_label)
	var msp := UiKit.make_spacer(Vector2(0, 0))
	msp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mrow.add_child(msp)
	_makeup_btn = UiKit.make_button(I18n.t("ci_makeup_btn"), false, 150.0, 36.0, 14)
	_makeup_btn.pressed.connect(_on_makeup_button_pressed)
	mrow.add_child(_makeup_btn)

	_makeup_hint = UiKit.make_label(I18n.t("ci_makeup_hint"), 12, UiKit.C_MUTED)
	_makeup_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_makeup_hint.custom_minimum_size.x = 360.0
	mbox.add_child(_makeup_hint)


func _build_right() -> void:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(col)
	col.position = Vector2(478, 114)
	col.size = Vector2(746, 536)

	# #386 徽章区
	var bpanel := UiKit.make_panel(UiKit.C_CREAM, UiKit.C_SLATE, 2, 14.0)
	col.add_child(bpanel)
	var bbox := VBoxContainer.new()
	bbox.add_theme_constant_override("separation", 10)
	bbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bpanel.add_child(bbox)

	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 10)
	brow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bbox.add_child(brow)
	brow.add_child(UiKit.make_label(I18n.t("ci_badges"), 18, UiKit.C_SLATE, true))
	var fhint := UiKit.make_label(I18n.t("ci_flip_hint"), 11, UiKit.C_MUTED)
	fhint.clip_text = true
	fhint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fhint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brow.add_child(fhint)
	var pill := UiKit.make_panel(UiKit.C_ACCENT_PALE, UiKit.C_ORANGE_LIGHT, 1, 6.0)
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brow.add_child(pill)
	_badge_count_pill = UiKit.make_label("", 12, UiKit.C_ORANGE_DARK, true)
	pill.add_child(_badge_count_pill)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bbox.add_child(grid)

	_badge_cards.clear()
	for i in range(CheckInData.MILESTONES.size()):
		var m: Dictionary = CheckInData.MILESTONES[i]
		var card := LucianBadgeCard.new()
		card.custom_minimum_size = Vector2(230, 130)
		card.configure(i, Color(m["light"]), Color(m["dark"]), I18n.t(m["title_key"]), I18n.t(m["desc_key"]), "")
		grid.add_child(card)
		_badge_cards.append(card)

	# 限定配色与今日赠语区
	var rpanel := UiKit.make_panel(UiKit.C_SLATE, UiKit.C_ORANGE, 2, 14.0)
	col.add_child(rpanel)
	var rbox := VBoxContainer.new()
	rbox.add_theme_constant_override("separation", 8)
	rbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rpanel.add_child(rbox)

	var rhead := HBoxContainer.new()
	rhead.add_theme_constant_override("separation", 12)
	rhead.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rbox.add_child(rhead)
	rhead.add_child(UiKit.make_label(I18n.t("ci_reward_title"), 17, UiKit.C_TEXT_LIGHT, true))
	var rsub := UiKit.make_label(I18n.t("ci_reward_sub"), 12, Color("#B9C6D6"))
	rsub.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rhead.add_child(rsub)

	_char_row = HBoxContainer.new()
	_char_row.add_theme_constant_override("separation", 10)
	_char_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rbox.add_child(_char_row)

	_whisper_panel = UiKit.make_panel(UiKit.C_ACCENT_PALE, UiKit.C_ORANGE, 2, 8.0)
	rbox.add_child(_whisper_panel)
	var whbox := HBoxContainer.new()
	whbox.add_theme_constant_override("separation", 10)
	whbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_whisper_panel.add_child(whbox)
	var wtag := UiKit.make_label(I18n.t("ci_whisper_today"), 12, UiKit.C_ORANGE_DARK, true)
	wtag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	whbox.add_child(wtag)
	_whisper_label = UiKit.make_label("", 13, UiKit.C_SLATE, true)
	_whisper_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_whisper_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_whisper_label.clip_text = true
	whbox.add_child(_whisper_label)


func _rebuild_reward_cards() -> void:
	if _char_row == null:
		return
	for child in _char_row.get_children():
		_char_row.remove_child(child)
		child.queue_free()
	var total := GameManager.checkin_total_days()
	for rc in CheckInData.REWARD_CHARACTERS:
		_char_row.add_child(_make_reward_card(rc, total))


func _make_reward_card(rc: Dictionary, total_days: int) -> Button:
	var id := str(rc["id"])
	var need := int(rc["unlock_days"])
	var unlocked := total_days >= need
	var using := GameManager.character_id == id
	var base_col: Color = rc["color"]
	var pal: Dictionary = ThemePalette.from_body(base_col)

	var b := Button.new()
	b.custom_minimum_size = Vector2(166, 92)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW
	b.disabled = not unlocked

	if not unlocked:
		b.add_theme_stylebox_override("normal", UiKit.make_style_box(Color("#232D3B"), Color("#3E4B5C"), 2, 0.0, 0.0))
		b.add_theme_stylebox_override("disabled", UiKit.make_style_box(Color("#232D3B"), Color("#3E4B5C"), 2, 0.0, 0.0))
	elif using:
		b.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_ORANGE, UiKit.C_ORANGE_DARK, 2, 0.0, 0.0))
		b.add_theme_stylebox_override("hover", UiKit.make_style_box(UiKit.C_ORANGE_HOVER, UiKit.C_ORANGE_DARK, 2, 0.0, 0.0))
		b.add_theme_stylebox_override("pressed", UiKit.make_style_box(UiKit.C_ORANGE_PRESSED, UiKit.C_ORANGE_DARK, 2, 0.0, 0.0))
		b.add_theme_stylebox_override("disabled", UiKit.make_style_box(UiKit.C_ORANGE, UiKit.C_ORANGE_DARK, 2, 0.0, 0.0))
	else:
		b.add_theme_stylebox_override("normal", UiKit.make_style_box(Color("#34445A"), pal["body"], 2, 0.0, 0.0))
		b.add_theme_stylebox_override("hover", UiKit.make_style_box(Color("#3E5069"), pal["light"], 3, 0.0, 0.0))
		b.add_theme_stylebox_override("pressed", UiKit.make_style_box(Color("#2A3748"), pal["body"], 2, 0.0, 0.0))
	b.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_ORANGE_LIGHT, 2, 0.0, 0.0))

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 5)
	b.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 8)
	hrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(hrow)

	var hero: Control = HeroPreview.new()
	hero.hero_size = 34.0
	hero.custom_minimum_size = Vector2(44, 80)
	hero.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var body_c: Color = pal["body"] if unlocked else pal["body"].lerp(Color("#566270"), 0.62)
	hero.call("set_colors", body_c, pal["outline"], pal["highlight"])
	hrow.add_child(hero)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hrow.add_child(col)

	var name_l := UiKit.make_label(I18n.t(str(rc["name_key"])), 13, UiKit.C_ACCENT_FG if using else (UiKit.C_TEXT_LIGHT if unlocked else Color("#9AA7B5")), true)
	col.add_child(name_l)
	var state_txt := I18n.t("ci_reward_using") if using else (I18n.t("ci_reward_equip") if unlocked else I18n.t("ci_reward_locked") % need)
	var state_l := UiKit.make_label(state_txt, 11, UiKit.C_ACCENT_FG if using else (UiKit.C_ORANGE_LIGHT if unlocked else Color("#8492A3")), true)
	col.add_child(state_l)
	var hex_l := UiKit.make_label(("#" + base_col.to_html(false).to_upper()) if unlocked else ("%d/%d" % [mini(total_days, need), need]), 10, UiKit.C_ACCENT_FG if using else Color("#AFC0D2"))
	col.add_child(hex_l)

	if unlocked:
		b.pressed.connect(_on_reward_char_pressed.bind(id))
	LucianMotion.attach_button_motion(b)
	return b


func _refresh_all(animate: bool, new_milestone_indices: Array) -> void:
	var today := CheckInData.today_key()
	var total := GameManager.checkin_total_days()
	var streak := GameManager.checkin_current_streak(today)
	var best := GameManager.checkin_best_streak()

	_total_pill.text = I18n.t("ci_total") % total
	_best_pill.text = I18n.t("ci_best_streak") % best
	_badge_count_pill.text = I18n.t("ci_badge_progress") % _count_unlocked_badges(total)

	_flame.configure(streak, total, best, GameManager.checkin_week_slots(), GameManager.makeup_cards, animate)

	_cards_label.text = I18n.t("ci_cards") % GameManager.makeup_cards
	var can_makeup_any := GameManager.makeup_cards > 0 and CheckInData.has_any_makeup_target(GameManager.checkin_dates, today)
	_makeup_btn.disabled = not can_makeup_any

	var unlocked_badges := 0
	for i in range(CheckInData.MILESTONES.size()):
		var m: Dictionary = CheckInData.MILESTONES[i]
		var need := int(m["days"])
		var unlocked := total >= need
		if unlocked:
			unlocked_badges += 1
		var ratio := clampf(float(total) / float(need), 0.0, 1.0)
		var ptxt := "%d/%d" % [mini(total, need), need]
		var dstr := I18n.t("ci_earned_on") % CheckInData.unlocked_badge_date(GameManager.checkin_dates, need) if unlocked else ""
		var card: Button = _badge_cards[i]
		card.configure(i, Color(m["light"]), Color(m["dark"]), I18n.t(m["title_key"]), I18n.t(m["desc_key"]), dstr)
		if new_milestone_indices.has(i):
			card.sync_state(true, minf(1.0, float(total - 1) / float(need)), "%d/%d" % [mini(maxi(0, total - 1), need), need], dstr, true)
			card.play_unlock(ptxt, dstr)
		else:
			card.sync_state(not unlocked, ratio, ptxt, dstr, true)

	_rebuild_reward_cards()

	_whisper_panel.add_theme_stylebox_override("panel", UiKit.make_panel_style(UiKit.C_ACCENT_PALE, UiKit.C_ORANGE, 2, 8.0))
	if GameManager.is_checked_in(today):
		_whisper_label.text = I18n.t(CheckInData.daily_whisper_key(today))
		_whisper_label.add_theme_color_override("font_color", UiKit.C_SLATE)
	else:
		_whisper_label.text = I18n.t("ci_whisper_locked")
		_whisper_label.add_theme_color_override("font_color", UiKit.C_MUTED)
	if _backdrop != null:
		_backdrop.queue_redraw()


func _count_unlocked_badges(total: int) -> int:
	var n := 0
	for m in CheckInData.MILESTONES:
		if total >= int(m["days"]):
			n += 1
	return n


func _on_check_button_pressed() -> void:
	_perform_checkin("")


func _on_day_slot_pressed(key: String) -> void:
	_perform_checkin(key)


func _on_makeup_button_pressed() -> void:
	var today := CheckInData.today_key()
	for ago in range(1, CheckInData.MAKEUP_WINDOW_DAYS + 1):
		var k := CheckInData.offset_key(today, -ago)
		if not GameManager.checkin_dates.has(k) and GameManager.can_makeup(k, today):
			_perform_checkin(k)
			return


func _perform_checkin(key: String) -> void:
	if _busy_anim:
		return
	var prev_streak := GameManager.checkin_current_streak()
	var res: Dictionary = GameManager.do_checkin(key)
	if not bool(res["ok"]):
		return
	_busy_anim = true

	if AudioManager != null:
		AudioManager.play_sfx("daily" if not bool(res["makeup"]) else "star")

	var new_indices: Array = []
	var milestone_titles: Array = []
	for m in res["new_milestones"]:
		var mm: Dictionary = m
		var idx := CheckInData.MILESTONES.find(mm)
		if idx >= 0:
			new_indices.append(idx)
			milestone_titles.append(I18n.t(str(mm["title_key"])))

	# 先刷新非新解锁项，再统一播放新徽章的 #386 解锁序列（进度填满 → 锁头弹出 → 恢复彩色）
	_refresh_all(false, new_indices)
	_flame.celebrate_update(
		int(res["streak"]), int(res["total_days"]), GameManager.checkin_best_streak(),
		GameManager.checkin_week_slots(), GameManager.makeup_cards, prev_streak, str(res["date"])
	)

	var origin := Vector2(_flame.get_global_rect().position.x + _flame.size.x * 0.5, 220.0)
	if _confetti != null:
		_confetti.burst(origin)

	# 合并为单条简洁提示放在底部地面带，不遮挡徽章、限定配色与今日赠语
	var msg := (I18n.t("ci_toast_makeup") % int(res["streak"])) if bool(res["makeup"]) else (I18n.t("ci_toast_done") % [int(res["streak"]), int(res["total_days"])])
	if not milestone_titles.is_empty():
		var sep := "、" if GameManager.language == "zh_CN" else ", "
		msg = I18n.t("ci_toast_reward") % sep.join(milestone_titles)
		if int(res["new_cards"]) > 0:
			msg += " · " + I18n.t("ci_toast_cards") % int(res["new_cards"])
	_make_toast_now(msg)

	# 键盘可达性：今日签到按钮禁用后，把焦点移到下一个可交互控件
	get_tree().create_timer(0.3).timeout.connect(func() -> void:
		_busy_anim = false
		if not is_inside_tree():
			return
		var focus_owner := get_viewport().gui_get_focus_owner()
		if focus_owner == null or (focus_owner is Control and not focus_owner.is_visible_in_tree()) or (focus_owner is BaseButton and focus_owner.disabled):
			for c in _badge_cards:
				if not c.locked:
					c.grab_focus()
					return
			_makeup_btn.grab_focus()
	)


func _spawn_toast(text: String, delay: float = 0.0) -> void:
	if delay <= 0.0:
		_make_toast_now(text)
		return
	get_tree().create_timer(delay).timeout.connect(func() -> void:
		if is_inside_tree():
			_make_toast_now(text)
	)


func _make_toast_now(text: String) -> void:
	# 同屏只保留一条 Toast，新提示替换旧提示，位置固定在底部地面带
	for ch in get_children():
		if ch.get_script() == LucianToast:
			ch.queue_free()
	var t: PanelContainer = LucianToast.new()
	t.message = text
	t.duration = 2.6
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	t.set_deferred("offset_left", -250.0)
	t.set_deferred("offset_right", 250.0)
	t.set_deferred("offset_top", -52.0)
	t.set_deferred("offset_bottom", -12.0)


func _on_reward_char_pressed(id: String) -> void:
	if not GameManager.is_character_unlocked(id):
		return
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.set_character(id)


func _on_theme_changed() -> void:
	if not is_inside_tree():
		return
	# 主题色变化：刷新各面板样式与角色卡片，但不重播解锁动画
	for i in range(_badge_cards.size()):
		_badge_cards[i].queue_redraw()
	_rebuild_reward_cards()
	if _whisper_panel != null:
		_whisper_panel.add_theme_stylebox_override("panel", UiKit.make_panel_style(UiKit.C_ACCENT_PALE, UiKit.C_ORANGE, 2, 8.0))
	if _backdrop != null:
		_backdrop.queue_redraw()


func _on_external_checkin_changed() -> void:
	# do_checkin 内部已调用 _refresh_all，此处兜底处理外部触发的签到变化
	pass


func _on_back() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		_on_back()
		get_viewport().set_input_as_handled()
