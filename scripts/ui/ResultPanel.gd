extends Control
## 关卡结算面板：显示用时、最佳时间、收集品与新纪录，并提供下一关/重玩/返回选关。

signal next_requested
signal retry_requested
signal level_select_requested

const UiKit = preload("res://scripts/ui/UiKit.gd")

var _level_label: Label
var _time_label: Label
var _best_time_label: Label
var _new_best_badge: PanelContainer
var _pips: Array = []
var _collected_label: Label
var _remark_label: Label
var _next_button: Button
var _retry_button: Button
var _select_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UiKit.make_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.07, 0.10, 0.14, 0.68)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := UiKit.make_panel(UiKit.C_CREAM, UiKit.C_SLATE, 3, 34.0)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size.x = 560.0
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	var eyebrow := UiKit.make_label(I18n.t("result_eyebrow"), 14, UiKit.C_ORANGE_DARK, true)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(eyebrow)
	var title := UiKit.make_label(I18n.t("result_title"), 44, UiKit.C_SLATE, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_level_label = UiKit.make_label("", 20, UiKit.C_MUTED)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_level_label)

	var divider := UiKit.make_rect(UiKit.C_ORANGE, Vector2(64, 4))
	divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(divider)
	box.add_child(UiKit.make_spacer(Vector2(0, 4)))

	# 成绩面板
	var stats := UiKit.make_panel(Color("#F3E7D6"), Color("#E0CFB8"), 2, 22.0)
	box.add_child(stats)
	var stats_box := VBoxContainer.new()
	stats_box.add_theme_constant_override("separation", 12)
	stats_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats.add_child(stats_box)

	var time_row := HBoxContainer.new()
	time_row.add_theme_constant_override("separation", 10)
	time_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_box.add_child(time_row)
	time_row.add_child(UiKit.make_label(I18n.t("result_time"), 20, UiKit.C_MUTED))
	var time_spacer := UiKit.make_spacer(Vector2(0, 0))
	time_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	time_row.add_child(time_spacer)
	_time_label = UiKit.make_label("00:00.00", 30, UiKit.C_SLATE, true)
	time_row.add_child(_time_label)
	_new_best_badge = UiKit.make_panel(UiKit.C_ORANGE_LIGHT, UiKit.C_ORANGE_DARK, 2, 8.0)
	_new_best_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_new_best_badge.add_child(UiKit.make_label(I18n.t("result_new_best"), 14, UiKit.C_ORANGE_DARK, true))
	time_row.add_child(_new_best_badge)

	var best_row := HBoxContainer.new()
	best_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_box.add_child(best_row)
	best_row.add_child(UiKit.make_label(I18n.t("result_best"), 18, UiKit.C_MUTED))
	var best_spacer := UiKit.make_spacer(Vector2(0, 0))
	best_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	best_row.add_child(best_spacer)
	_best_time_label = UiKit.make_label("00:00.00", 20, UiKit.C_SLATE, true)
	best_row.add_child(_best_time_label)

	var col_row := HBoxContainer.new()
	col_row.add_theme_constant_override("separation", 8)
	col_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stats_box.add_child(col_row)
	col_row.add_child(UiKit.make_label(I18n.t("result_collect"), 20, UiKit.C_MUTED))
	var col_spacer := UiKit.make_spacer(Vector2(0, 0))
	col_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_row.add_child(col_spacer)
	for i in range(3):
		var pip := UiKit.make_rect(Color("#D9C9B4"), Vector2(16, 16))
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		col_row.add_child(pip)
		_pips.append(pip)
	col_row.add_child(UiKit.make_spacer(Vector2(4, 0)))
	_collected_label = UiKit.make_label("0 / 3", 22, UiKit.C_SLATE, true)
	col_row.add_child(_collected_label)

	_remark_label = UiKit.make_label("", 16, UiKit.C_MUTED)
	_remark_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stats_box.add_child(_remark_label)

	box.add_child(UiKit.make_spacer(Vector2(0, 4)))

	_next_button = UiKit.make_button(I18n.t("result_next"), true, 560.0, 58.0, 22)
	_next_button.pressed.connect(_on_next)
	box.add_child(_next_button)

	_retry_button = UiKit.make_button(I18n.t("result_retry"), false, 560.0, 52.0, 20)
	_retry_button.pressed.connect(_on_retry)
	box.add_child(_retry_button)

	_select_button = UiKit.make_button(I18n.t("result_select"), false, 560.0, 52.0, 20)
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
	if collected >= total:
		_remark_label.text = I18n.t("result_remark_all")
	else:
		_remark_label.text = I18n.t("result_remark_missing") % maxi(0, total - collected)

	var has_next := bool(data.get("has_next", false))
	_next_button.visible = has_next
	if has_next:
		_next_button.text = I18n.t("result_next_fmt") % str(data.get("next_name", ""))
		_retry_button.text = I18n.t("result_retry")
	else:
		_retry_button.text = I18n.t("result_replay")
	_select_button.text = I18n.t("result_select")

	visible = true
	if has_next:
		_next_button.call_deferred("grab_focus")
	else:
		_select_button.call_deferred("grab_focus")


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
