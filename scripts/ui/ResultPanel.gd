extends Control
## 关卡结算面板：星级、无伤连胜、通关寄语、章节尾语与下一关预告；用 Tween 逐项揭示。

signal next_requested
signal retry_requested
signal level_select_requested

const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const UiKit = preload("res://scripts/ui/UiKit.gd")
const Motion = preload("res://scripts/ui/LucianMotion.gd")
const LucianProgressBar = preload("res://scripts/ui/LucianProgressBar.gd")

## Lucian UX/UI Prompt #386 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#386
## Lucian UX/UI Prompt #372 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#372

var _level_label: Label
var _time_label: Label
var _best_time_label: Label
var _new_best_badge: PanelContainer
var _pips: Array = []
var _collected_label: Label
var _remark_label: Label
var _stars: Array = []
var _star_row: HBoxContainer
var _streak_label: Label
var _whisper_panel: PanelContainer
var _whisper_label: Label
var _note_panel: PanelContainer
var _note_label: Label
var _chapter_row: HBoxContainer
var _chapter_bar
var _next_button: Button
var _retry_button: Button
var _select_button: Button
var _reveal_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UiKit.make_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.07, 0.10, 0.14, 0.70)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := UiKit.make_panel(UiKit.C_CREAM, UiKit.C_SLATE, 3, 26.0)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	box.custom_minimum_size.x = 560.0
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	var eyebrow := UiKit.make_label(I18n.t("result_eyebrow"), 14, UiKit.C_ORANGE_DARK, true)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(eyebrow)
	var title := UiKit.make_label(I18n.t("result_title"), 38, UiKit.C_SLATE, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_level_label = UiKit.make_label("", 18, UiKit.C_MUTED)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_level_label)

	# 星级 + 连胜徽章
	var head_row := HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 12)
	head_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(head_row)
	var star_spacer := UiKit.make_spacer(Vector2(0, 0))
	star_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_row.add_child(star_spacer)
	_star_row = HBoxContainer.new()
	_star_row.add_theme_constant_override("separation", 10)
	_star_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_row.add_child(_star_row)
	for i in range(3):
		var star := UiKit.make_rect(Color("#D9C9B4"), Vector2(22, 22))
		star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_star_row.add_child(star)
		_stars.append(star)
	_streak_label = UiKit.make_label("", 14, UiKit.C_ORANGE_DARK, true)
	_streak_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head_row.add_child(_streak_label)
	var tail_spacer := UiKit.make_spacer(Vector2(0, 0))
	tail_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_row.add_child(tail_spacer)

	# 成绩面板
	var stats := UiKit.make_panel(Color("#F3E7D6"), Color("#E0CFB8"), 2, 16.0)
	box.add_child(stats)
	var stats_box := VBoxContainer.new()
	stats_box.add_theme_constant_override("separation", 8)
	stats_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats.add_child(stats_box)

	var time_row := HBoxContainer.new()
	time_row.add_theme_constant_override("separation", 10)
	time_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_box.add_child(time_row)
	time_row.add_child(UiKit.make_label(I18n.t("result_time"), 18, UiKit.C_MUTED))
	var time_spacer := UiKit.make_spacer(Vector2(0, 0))
	time_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	time_row.add_child(time_spacer)
	_time_label = UiKit.make_label("00:00.00", 28, UiKit.C_SLATE, true)
	time_row.add_child(_time_label)
	_new_best_badge = UiKit.make_panel(UiKit.C_ORANGE_LIGHT, UiKit.C_ORANGE_DARK, 2, 7.0)
	_new_best_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_new_best_badge.add_child(UiKit.make_label(I18n.t("result_new_best"), 13, UiKit.C_ORANGE_DARK, true))
	time_row.add_child(_new_best_badge)

	var best_row := HBoxContainer.new()
	best_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_box.add_child(best_row)
	best_row.add_child(UiKit.make_label(I18n.t("result_best"), 16, UiKit.C_MUTED))
	var best_spacer := UiKit.make_spacer(Vector2(0, 0))
	best_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	best_row.add_child(best_spacer)
	_best_time_label = UiKit.make_label("00:00.00", 18, UiKit.C_SLATE, true)
	best_row.add_child(_best_time_label)

	var col_row := HBoxContainer.new()
	col_row.add_theme_constant_override("separation", 7)
	col_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_box.add_child(col_row)
	col_row.add_child(UiKit.make_label(I18n.t("result_collect"), 18, UiKit.C_MUTED))
	var col_spacer := UiKit.make_spacer(Vector2(0, 0))
	col_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_row.add_child(col_spacer)
	for i in range(3):
		var pip := UiKit.make_rect(Color("#D9C9B4"), Vector2(14, 14))
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		col_row.add_child(pip)
		_pips.append(pip)
	col_row.add_child(UiKit.make_spacer(Vector2(4, 0)))
	_collected_label = UiKit.make_label("0 / 3", 20, UiKit.C_SLATE, true)
	col_row.add_child(_collected_label)

	_remark_label = UiKit.make_label("", 14, UiKit.C_MUTED)
	_remark_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_box.add_child(_remark_label)

	# 本关寄语卡片
	_whisper_panel = UiKit.make_panel(UiKit.C_ACCENT_PALE, UiKit.C_ORANGE, 2, 14.0)
	box.add_child(_whisper_panel)
	var wbox := VBoxContainer.new()
	wbox.add_theme_constant_override("separation", 3)
	wbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_whisper_panel.add_child(wbox)
	wbox.add_child(UiKit.make_label(I18n.t("result_whisper"), 12, UiKit.C_ORANGE_DARK, true))
	_whisper_label = UiKit.make_label("", 18, UiKit.C_SLATE, true)
	_whisper_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wbox.add_child(_whisper_label)

	# 章节尾语（仅每章最后一关全通时出现）
	_note_panel = UiKit.make_panel(UiKit.C_SLATE, UiKit.C_TEAL, 2, 12.0)
	_note_panel.visible = false
	box.add_child(_note_panel)
	var nbox := VBoxContainer.new()
	nbox.add_theme_constant_override("separation", 2)
	nbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note_panel.add_child(nbox)
	nbox.add_child(UiKit.make_label(I18n.t("result_chapter_note"), 12, UiKit.C_ORANGE_LIGHT, true))
	_note_label = UiKit.make_label("", 15, UiKit.C_TEXT_LIGHT)
	_note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nbox.add_child(_note_label)

	# 章节进度条（#372）
	_chapter_row = HBoxContainer.new()
	_chapter_row.add_theme_constant_override("separation", 10)
	_chapter_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_chapter_row)
	_chapter_row.add_child(UiKit.make_label(I18n.t("chapter_complete"), 12, UiKit.C_MUTED, true))
	_chapter_bar = LucianProgressBar.new()
	_chapter_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chapter_bar.configure(Color("#E5D8C5"), UiKit.C_TEAL, 6.0)
	_chapter_row.add_child(_chapter_bar)

	_next_button = UiKit.make_button(I18n.t("result_next"), true, 560.0, 48.0, 20)
	_next_button.pressed.connect(_on_next)
	box.add_child(_next_button)

	_retry_button = UiKit.make_button(I18n.t("result_retry"), false, 560.0, 44.0, 18)
	_retry_button.pressed.connect(_on_retry)
	box.add_child(_retry_button)

	_select_button = UiKit.make_button(I18n.t("result_select"), false, 560.0, 44.0, 18)
	_select_button.pressed.connect(_on_select)
	box.add_child(_select_button)


func open(data: Dictionary) -> void:
	_level_label.text = "%s  %s" % [str(data.get("level_id", "")), str(data.get("level_name", ""))]
	_time_label.text = GameManager.format_time(float(data.get("time", 0.0)))
	_best_time_label.text = GameManager.format_time(float(data.get("best_time", 0.0)))
	_new_best_badge.visible = bool(data.get("new_best_time", false))

	var collected := int(data.get("collected", 0))
	var total := int(data.get("total", 3))
	for i in range(_pips.size()):
		_pips[i].color = UiKit.C_YELLOW if i < collected else Color("#D9C9B4")
	_collected_label.text = "%d / %d" % [collected, total]

	var stars := clampi(int(data.get("stars", 0)), 0, 3)
	for i in range(_stars.size()):
		_stars[i].color = UiKit.C_YELLOW if i < stars else Color("#D9C9B4")
		_stars[i].scale = Vector2.ONE
	_star_row.modulate = Color(1, 1, 1, 0)

	var streak := int(data.get("streak", 0))
	if bool(data.get("daily", false)):
		_streak_label.text = I18n.t("daily_days") % int(data.get("daily_days", 1))
	elif streak > 0:
		_streak_label.text = I18n.t("result_streak") % streak
	else:
		_streak_label.text = ""

	var par := float(data.get("par", 0.0))
	if par > 0.0:
		_remark_label.text = "%s  ·  %s" % [
			I18n.t("result_remark_all") if collected >= total else I18n.t("result_remark_missing") % maxi(0, total - collected),
			I18n.t("result_par") % GameManager.format_time(par),
		]
	else:
		_remark_label.text = I18n.t("daily_result") if bool(data.get("daily", false)) else I18n.t("result_remark_all")

	var whisper := str(data.get("whisper", ""))
	_whisper_label.text = whisper
	_whisper_panel.visible = whisper != ""
	_whisper_panel.modulate = Color(1, 1, 1, 0)

	var note := str(data.get("chapter_note", ""))
	_note_label.text = note
	_note_panel.visible = note != ""
	_note_panel.modulate = Color(1, 1, 1, 0)

	var ch := int(data.get("chapter", -1))
	if ch >= 0 and not bool(data.get("daily", false)):
		var cleared := GameManager.chapter_cleared_count(ch)
		_chapter_row.visible = true
		_chapter_bar.ratio = float(maxi(0, cleared - 1)) / float(Catalog.LEVELS_PER_CHAPTER)
		_chapter_bar.call_deferred("set_ratio", float(cleared) / float(Catalog.LEVELS_PER_CHAPTER), true, true)
	else:
		_chapter_row.visible = false

	var has_next := bool(data.get("has_next", false))
	_next_button.visible = has_next
	if has_next:
		_next_button.text = I18n.t("result_next_fmt") % str(data.get("next_name", ""))
		_retry_button.text = I18n.t("result_retry")
	else:
		_retry_button.text = I18n.t("result_replay")
	_select_button.text = I18n.t("result_select")

	visible = true
	_play_reveal(stars)
	if has_next:
		_next_button.call_deferred("grab_focus")
	else:
		_select_button.call_deferred("grab_focus")


## Godot Tween：星级逐颗弹入 + 寄语淡入，给通关一个安静但有质感的停顿。
func _play_reveal(stars: int) -> void:
	if _reveal_tween != null and _reveal_tween.is_valid():
		_reveal_tween.kill()
	_reveal_tween = create_tween()
	_reveal_tween.set_parallel(false)
	_reveal_tween.tween_property(_star_row, "modulate", Color(1, 1, 1, 1), 0.10)
	for i in range(stars):
		var s: ColorRect = _stars[i]
		s.scale = Vector2(0.2, 0.2)
		_reveal_tween.tween_callback(_star_sfx.bind(i))
		# #386 解锁弹出：.75s cubic-bezier(.3,1.6,.5,1)
		_reveal_tween.tween_property(s, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _whisper_panel.visible:
		_reveal_tween.tween_callback(_whisper_sfx)
		_reveal_tween.tween_property(_whisper_panel, "modulate", Color(1, 1, 1, 1), 0.35)
	if _note_panel.visible:
		_reveal_tween.tween_callback(_note_sfx)
		_reveal_tween.tween_property(_note_panel, "modulate", Color(1, 1, 1, 1), 0.35)


func _star_sfx(index: int) -> void:
	if AudioManager != null:
		AudioManager.play_sfx("star", -12.0, 1.0 + 0.15 * float(index))


func _whisper_sfx() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("whisper", -14.0)


func _note_sfx() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("chapter", -12.0)


func close() -> void:
	visible = false


func _on_next() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	next_requested.emit()


func _on_retry() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	retry_requested.emit()


func _on_select() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	level_select_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		level_select_requested.emit()
		get_viewport().set_input_as_handled()
