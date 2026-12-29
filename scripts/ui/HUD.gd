extends Control
## 关卡内 HUD v2.5「纸与方」：没有任何深色块、胶囊与像素图标。
## 墨色数字直接浮在关卡底色上；关卡号下方一道 2px 进度细线，收集品是三枚小方，事件反馈是一道短色线。

signal pause_requested

const UiKit = preload("res://scripts/ui/UiKit.gd")
const PauseButton = preload("res://scripts/ui/PauseButton.gd")

const BADGE_DUR := 1.25

var _built := false
var _total_collectibles := 3
var _collected_now := 0
var _level_label: Label
var _collected_label: Label
var _time_label: Label
var _streak_label: Label
var _streak_panel: Control
var _pause_button: Button

var _ratio := 0.0
var _checkpoint_reached := false
var _checkpoint_ratio := 0.0
var _streak_value := 0
var _streak_pop := 0.0
var _col_pop: Array = []

var _last_badge_kind := ""
var _badge_kind := ""
var _badge_t := 99.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_built()


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	theme = UiKit.make_theme()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)

	_level_label = UiKit.make_label("1-01", 22, UiKit.C_SLATE_DARK, true)
	add_child(_level_label)

	_collected_label = UiKit.make_label("0 / 3", 16, UiKit.C_SLATE_DARK)
	_collected_label.visible = false
	add_child(_collected_label)

	_time_label = UiKit.make_label("00:00.00", 19, UiKit.C_SLATE_DARK, true)
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_time_label)

	_streak_panel = Control.new()
	_streak_panel.visible = false
	_streak_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_streak_panel)
	_streak_label = UiKit.make_label("", 14, UiKit.C_ORANGE_DARK, true)
	_streak_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_streak_label.visible = false
	add_child(_streak_label)

	_pause_button = PauseButton.new()
	_pause_button.name = "PauseButton"
	_pause_button.pressed.connect(_on_pause_pressed)
	add_child(_pause_button)

	resized.connect(_layout_labels)
	_layout_labels()


func _layout_labels() -> void:
	if not _built:
		return
	var w := size.x if size.x > 10.0 else 1280.0
	_level_label.position = Vector2(26, 16)
	_time_label.position = Vector2(w - 196, 20)
	_time_label.size = Vector2(120, 30)
	_streak_label.position = Vector2(w - 288, 24)
	_streak_label.size = Vector2(68, 26)
	_pause_button.position = Vector2(w - 62, 14)
	_pause_button.size = Vector2(46, 46)


func setup(_level_index: int, level_id: String, _level_name: String, total_collectibles: int) -> void:
	_ensure_built()
	_total_collectibles = maxi(total_collectibles, 0)
	_collected_now = 0
	_collected_label.text = "0 / %d" % total_collectibles
	_col_pop.clear()
	for i in range(maxi(_total_collectibles, 1)):
		_col_pop.append(0.0)
	_level_label.text = "D" if GameManager.daily_mode else level_id
	_ratio = 0.0
	_checkpoint_reached = false
	_checkpoint_ratio = 0.0
	_badge_kind = ""
	_badge_t = 99.0
	_last_badge_kind = ""
	set_time(0.0)
	_layout_labels()
	queue_redraw()


func set_streak(value: int) -> void:
	if _streak_label == null:
		return
	if value > _streak_value and value > 0:
		_streak_pop = 1.0
	_streak_value = value
	_streak_panel.visible = value > 0
	_streak_label.visible = value > 0
	_streak_label.text = "×%d" % value
	queue_redraw()


func set_collected(count: int) -> void:
	if _collected_label == null:
		return
	for i in range(_collected_now, mini(count, _col_pop.size())):
		_col_pop[i] = 1.0
	_collected_now = count
	_collected_label.text = "%d / %d" % [count, _total_collectibles]
	queue_redraw()


func set_time(seconds: float) -> void:
	if _time_label == null:
		return
	_time_label.text = GameManager.format_time(seconds)


func set_progress(ratio: float) -> void:
	var r := clampf(ratio, 0.0, 1.0)
	if absf(r - _ratio) > 0.0015:
		_ratio = r
		queue_redraw()


func show_checkpoint() -> void:
	_checkpoint_reached = true
	_checkpoint_ratio = _ratio
	_last_badge_kind = "checkpoint"
	_badge_kind = "checkpoint"
	_badge_t = 0.0
	queue_redraw()


func show_switch() -> void:
	_last_badge_kind = "switch"
	_badge_kind = "switch"
	_badge_t = 0.0
	queue_redraw()


func _process(delta: float) -> void:
	var need := false
	if _badge_t < BADGE_DUR + 0.1:
		_badge_t += delta
		need = true
	if _streak_pop > 0.0:
		_streak_pop = maxf(0.0, _streak_pop - delta * 5.0)
		need = true
	for i in range(_col_pop.size()):
		if float(_col_pop[i]) > 0.0:
			_col_pop[i] = maxf(0.0, float(_col_pop[i]) - delta * 5.5)
			need = true
	if need:
		queue_redraw()


func _draw() -> void:
	if not _built:
		return
	var w := size.x if size.x > 10.0 else 1280.0
	var ink := UiKit.C_SLATE_DARK
	var ink_soft := Color(ink.r, ink.g, ink.b, 0.24)

	# 左上：关卡号 + 2px 进度细线（含检查点刻度与右端青色终点小方）
	var rail_x := 26.0
	var rail_w := 108.0
	var rail_y := 54.0
	draw_rect(Rect2(rail_x, rail_y, rail_w, 2.0), ink_soft)
	draw_rect(Rect2(rail_x, rail_y, rail_w * _ratio, 2.0), UiKit.C_ORANGE)
	if _checkpoint_reached:
		var cp_x := rail_x + rail_w * clampf(_checkpoint_ratio, 0.0, 1.0)
		draw_rect(Rect2(cp_x - 1.0, rail_y - 3.0, 2.0, 8.0), UiKit.C_TEAL)
	draw_rect(Rect2(rail_x + rail_w - 1.0, rail_y - 2.0, 6.0, 6.0), UiKit.C_TEAL)

	# 右上：三枚小方直接表示收集进度（无 0/3 文字、无底片）
	for i in range(mini(_total_collectibles, 6)):
		var sx := w - 278.0 + float(i) * 18.0
		var sy := 27.0
		var pop: float = float(_col_pop[i]) if i < _col_pop.size() else 0.0
		var extra := 4.0 * pop
		var r := Rect2(sx - extra * 0.5, sy - extra * 0.5, 10.0 + extra, 10.0 + extra)
		if i < _collected_now:
			draw_rect(r, UiKit.C_YELLOW)
			draw_rect(r, Color(ink.r, ink.g, ink.b, 0.72), false, 1.0)
		else:
			draw_rect(r, Color(ink.r, ink.g, ink.b, 0.24), false, 1.0)

	# 事件反馈：顶部居中一道短色线 + 一枚极简图形（青=旗，橙=闸），无文字与面板
	if _badge_t < BADGE_DUR and _badge_kind != "":
		var fade_in := clampf(_badge_t / 0.16, 0.0, 1.0)
		var fade_out := clampf((BADGE_DUR - _badge_t) / 0.40, 0.0, 1.0)
		var a := minf(fade_in, fade_out)
		var cx := w * 0.5
		var accent: Color = UiKit.C_TEAL if _badge_kind == "checkpoint" else UiKit.C_ORANGE
		var col := Color(accent.r, accent.g, accent.b, 0.9 * a)
		var half_len := 48.0 * (1.0 - pow(1.0 - fade_in, 3.0))
		draw_rect(Rect2(cx - half_len, 31.0, half_len * 2.0, 2.0), col)
		if _badge_kind == "checkpoint":
			draw_rect(Rect2(cx - 1.0, 22.0, 2.0, 20.0), col)
			draw_rect(Rect2(cx + 1.0, 22.0, 10.0, 7.0), col)
		else:
			draw_rect(Rect2(cx - 9.0, 22.0, 2.0, 20.0), col)
			draw_rect(Rect2(cx + 7.0, 22.0, 2.0, 20.0), col)
			draw_rect(Rect2(cx - 3.0, 26.0, 6.0, 2.0), col)


func _on_pause_pressed() -> void:
	pause_requested.emit()
