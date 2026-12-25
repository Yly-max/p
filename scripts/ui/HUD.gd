extends Control
## 关卡内 HUD：关卡名、收集数、计时、暂停按钮与检查点提示。
## 所有操作说明统一放在主菜单的「操作说明」中，关卡内不再显示按键提示。

signal pause_requested

const UiKit = preload("res://scripts/ui/UiKit.gd")
const PauseButton = preload("res://scripts/ui/PauseButton.gd")

const PANEL_BG := Color(0.176, 0.227, 0.294, 0.94)

var _built := false
var _total_collectibles := 3
var _level_label: Label
var _collected_label: Label
var _time_label: Label
var _last_time_text := ""
var _toast_panel: PanelContainer
var _toast_tween: Tween
var _streak_panel: PanelContainer
var _streak_label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_built()


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	theme = UiKit.make_theme()
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bar := MarginContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_constant_override("margin_left", 24)
	bar.add_theme_constant_override("margin_right", 24)
	bar.add_theme_constant_override("margin_top", 18)
	bar.add_theme_constant_override("margin_bottom", 0)
	add_child(bar)
	bar.anchor_left = 0.0
	bar.anchor_top = 0.0
	bar.anchor_right = 1.0
	bar.anchor_bottom = 0.0
	bar.offset_bottom = 92.0

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(row)

	# 左侧关卡面板
	var level_panel := UiKit.make_panel(PANEL_BG, UiKit.C_SLATE_LIGHT, 2, 11.0)
	level_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(level_panel)
	var level_box := HBoxContainer.new()
	level_box.add_theme_constant_override("separation", 10)
	level_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	level_panel.add_child(level_box)
	var level_mark := UiKit.make_rect(UiKit.C_ORANGE, Vector2(16, 16))
	level_mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	level_box.add_child(level_mark)
	var level_texts := VBoxContainer.new()
	level_texts.add_theme_constant_override("separation", -2)
	level_texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	level_box.add_child(level_texts)
	level_texts.add_child(UiKit.make_label(I18n.t("hud_level"), 12, UiKit.C_ORANGE_LIGHT, true))
	_level_label = UiKit.make_label(I18n.level_name(0), 21, UiKit.C_TEXT_LIGHT, true)
	level_texts.add_child(_level_label)

	var spacer := UiKit.make_spacer(Vector2(0, 0))
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	# 连胜徽章（无死亡连过）
	_streak_panel = UiKit.make_panel(UiKit.C_ORANGE, UiKit.C_ORANGE_DARK, 2, 10.0)
	_streak_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_streak_panel.visible = false
	row.add_child(_streak_panel)
	var streak_box := HBoxContainer.new()
	streak_box.add_theme_constant_override("separation", 6)
	streak_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_streak_panel.add_child(streak_box)
	streak_box.add_child(UiKit.make_label(I18n.t("hud_streak"), 12, UiKit.C_ACCENT_FG, true))
	_streak_label = UiKit.make_label("0", 17, UiKit.C_ACCENT_FG, true)
	streak_box.add_child(_streak_label)

	# 收集面板
	var col_panel := UiKit.make_panel(PANEL_BG, UiKit.C_SLATE_LIGHT, 2, 11.0)
	col_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(col_panel)
	var col_box := HBoxContainer.new()
	col_box.add_theme_constant_override("separation", 9)
	col_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col_panel.add_child(col_box)
	var col_mark := UiKit.make_rect(UiKit.C_YELLOW, Vector2(14, 14))
	col_mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	col_box.add_child(col_mark)
	_collected_label = UiKit.make_label("0 / 3", 21, UiKit.C_TEXT_LIGHT, true)
	col_box.add_child(_collected_label)

	# 计时面板
	var time_panel := UiKit.make_panel(PANEL_BG, UiKit.C_SLATE_LIGHT, 2, 11.0)
	time_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(time_panel)
	_time_label = UiKit.make_label("00:00.00", 23, UiKit.C_TEXT_LIGHT, true)
	time_panel.add_child(_time_label)

	# 暂停按钮（鼠标 / 触屏均可点击，不抢键盘焦点）
	var pause_button: Button = PauseButton.new()
	pause_button.name = "PauseButton"
	pause_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pause_button.pressed.connect(_on_pause_pressed)
	row.add_child(pause_button)

	# 检查点提示（仅作为游戏反馈，不是操作提示）
	_toast_panel = UiKit.make_panel(PANEL_BG, UiKit.C_TEAL, 2, 12.0)
	_toast_panel.add_child(UiKit.make_label(I18n.t("hud_checkpoint"), 18, UiKit.C_TEAL_LIGHT, true))
	add_child(_toast_panel)
	_toast_panel.anchor_left = 0.5
	_toast_panel.anchor_top = 0.0
	_toast_panel.anchor_right = 0.5
	_toast_panel.anchor_bottom = 0.0
	_toast_panel.offset_left = -112.0
	_toast_panel.offset_top = 92.0
	_toast_panel.offset_right = 112.0
	_toast_panel.offset_bottom = 140.0
	_toast_panel.modulate = Color(1, 1, 1, 0)


func setup(_level_index: int, level_id: String, level_name: String, total_collectibles: int) -> void:
	_ensure_built()
	_total_collectibles = total_collectibles
	_level_label.text = "%s  %s" % [level_id, level_name]
	_collected_label.text = "0 / %d" % total_collectibles
	_last_time_text = ""
	set_time(0.0)


func set_streak(value: int) -> void:
	if _streak_panel == null:
		return
	_streak_panel.visible = value > 0
	_streak_label.text = "×%d" % value
	if value > 0:
		var tw := create_tween()
		_streak_panel.scale = Vector2(1.18, 1.18)
		tw.tween_property(_streak_panel, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_collected(count: int) -> void:
	if _collected_label == null:
		return
	_collected_label.text = "%d / %d" % [count, _total_collectibles]


func set_time(seconds: float) -> void:
	if _time_label == null:
		return
	var text := GameManager.format_time(seconds)
	if text == _last_time_text:
		return
	_last_time_text = text
	_time_label.text = text


func show_checkpoint() -> void:
	if _toast_panel == null:
		return
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_panel.modulate = Color(1, 1, 1, 1)
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.2)
	_toast_tween.tween_property(_toast_panel, "modulate", Color(1, 1, 1, 0), 0.35)


func _on_pause_pressed() -> void:
	pause_requested.emit()
