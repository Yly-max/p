extends Control
## 关卡内图形化 HUD v2.4：不写「LEVEL」、关卡名与「0/3」长句，只保留必要数字与几何符号。
## 左上：关卡号 + 到终点的进度细轨（带检查点刻度）；右上：3 枚收集方槽、计时胶囊、纯图标暂停键。
## 检查点与开闸反馈改为顶部居中的纯图标徽章 + 扩散方环（旗标=存档，闸门=开闸），全程无文字弹窗。

signal pause_requested

const UiKit = preload("res://scripts/ui/UiKit.gd")
const PauseButton = preload("res://scripts/ui/PauseButton.gd")
const MenuIcons = preload("res://scripts/ui/MenuIcons.gd")

const CHIP_BG := Color(0.11, 0.16, 0.22, 0.88)
const CHIP_BORDER := Color(0.55, 0.66, 0.76, 0.26)
const BADGE_DUR := 1.45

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

	_level_label = UiKit.make_label("1-01", 22, UiKit.C_TEXT_LIGHT, true)
	add_child(_level_label)

	_collected_label = UiKit.make_label("0 / 3", 18, UiKit.C_TEXT_LIGHT, true)
	_collected_label.visible = false
	add_child(_collected_label)

	_time_label = UiKit.make_label("00:00.00", 20, UiKit.C_TEXT_LIGHT, true)
	add_child(_time_label)

	_streak_panel = Control.new()
	_streak_panel.visible = false
	_streak_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_streak_panel)
	_streak_label = UiKit.make_label("", 18, UiKit.C_ACCENT_FG, true)
	_streak_label.visible = false
	add_child(_streak_label)

	_pause_button = PauseButton.new()
	_pause_button.name = "PauseButton"
	_pause_button.position = Vector2(1188, 18)
	_pause_button.size = Vector2(48, 48)
	_pause_button.pressed.connect(_on_pause_pressed)
	add_child(_pause_button)

	resized.connect(_layout_labels)
	_layout_labels()


func _chip_width_col() -> float:
	return 16.0 + float(maxi(_total_collectibles, 1)) * 26.0


func _timer_rect() -> Rect2:
	var w := size.x if size.x > 10.0 else 1280.0
	var px := w - 70.0
	var tx := px - 10.0 - 150.0
	return Rect2(tx, 18, 150, 48)


func _col_rect() -> Rect2:
	var tr := _timer_rect()
	return Rect2(tr.position.x - 10.0 - _chip_width_col(), 18, _chip_width_col(), 48)


func _streak_rect() -> Rect2:
	var cr := _col_rect()
	return Rect2(cr.position.x - 10.0 - 74.0, 18, 74, 48)


func _layout_labels() -> void:
	if not _built:
		return
	_level_label.position = Vector2(54, 28)
	var tr := _timer_rect()
	_time_label.position = Vector2(tr.position.x + 36, tr.position.y + 11)
	var sr := _streak_rect()
	_streak_label.position = Vector2(sr.position.x + 33, sr.position.y + 12)
	if _pause_button != null:
		var pw := size.x if size.x > 10.0 else 1280.0
		_pause_button.position = Vector2(pw - 70.0, 18.0)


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
	# 开闸用独立的闸门图标徽章，不与检查点小旗混淆，也不弹文字框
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


func _chip(rect: Rect2, accent_bottom: Color = Color(0, 0, 0, 0)) -> void:
	draw_rect(rect, CHIP_BG)
	draw_rect(rect, CHIP_BORDER, false, 1.0)
	if accent_bottom.a > 0.0:
		draw_rect(Rect2(rect.position.x, rect.end.y - 3.0, rect.size.x, 3.0), accent_bottom)


func _draw() -> void:
	if not _built:
		return
	# 1) 左上关卡号小片 + 进度细轨
	_chip(Rect2(22, 18, 114, 48), UiKit.C_ORANGE)
	draw_rect(Rect2(35, 36, 12, 12), UiKit.C_ORANGE_DARK)
	draw_rect(Rect2(36, 35, 10, 10), UiKit.C_ORANGE)

	var rail_x := 22.0
	var rail_w := 112.0
	var rail_y := 75.0
	draw_rect(Rect2(rail_x, rail_y, rail_w, 4), Color(0.11, 0.16, 0.22, 0.36))
	draw_rect(Rect2(rail_x, rail_y, rail_w * _ratio, 4), UiKit.C_ORANGE)
	if _checkpoint_reached:
		var cx := rail_x + rail_w * clampf(_checkpoint_ratio, 0.0, 1.0)
		draw_rect(Rect2(cx - 1.5, rail_y - 4.0, 3, 12), UiKit.C_TEAL)
	var cursor_x := rail_x + (rail_w - 8.0) * _ratio
	draw_rect(Rect2(cursor_x - 1, rail_y - 2, 10, 8), UiKit.C_SLATE_DARK)
	draw_rect(Rect2(cursor_x, rail_y - 1, 8, 6), UiKit.C_ORANGE)
	# 右端终点青色目标方标
	draw_rect(Rect2(rail_x + rail_w - 2.0, rail_y - 4.0, 12, 12), UiKit.C_SLATE_DARK)
	draw_rect(Rect2(rail_x + rail_w - 1.0, rail_y - 3.0, 10, 10), UiKit.C_TEAL)

	# 2) 右上收集方槽（0/3 文字隐藏，直接点亮方块）
	var cr := _col_rect()
	_chip(cr)
	for i in range(maxi(_total_collectibles, 1)):
		if i >= 6:
			break
		var pos := Vector2(cr.position.x + 14.0 + float(i) * 26.0, cr.position.y + 15.0)
		var pop: float = float(_col_pop[i]) if i < _col_pop.size() else 0.0
		if i < _collected_now:
			var extra := 5.0 * pop
			var r := Rect2(pos.x - extra * 0.5, pos.y - extra * 0.5, 18.0 + extra, 18.0 + extra)
			draw_rect(r, UiKit.C_YELLOW_DARK)
			draw_rect(r.grow(-1.5), UiKit.C_YELLOW)
			draw_rect(Rect2(r.position.x + 3, r.position.y + 3, 5, 5), UiKit.C_YELLOW_LIGHT)
		else:
			draw_rect(Rect2(pos.x, pos.y, 18, 18), Color(0.05, 0.08, 0.12, 0.45))
			draw_rect(Rect2(pos.x, pos.y, 18, 18), Color(1, 0.95, 0.86, 0.45), false, 1.5)

	# 3) 计时胶囊
	var tr := _timer_rect()
	_chip(tr)
	MenuIcons.draw_icon(self, "clock", tr.position + Vector2(20, 24), 18.0, UiKit.C_ORANGE_LIGHT)

	# 4) 连胜小片（仅 >0 时出现，只有闪电图标与 ×N）
	if _streak_value > 0:
		var sr := _streak_rect()
		draw_rect(Rect2(sr.position.x, sr.position.y + 3.0, sr.size.x, sr.size.y), UiKit.C_ORANGE_DARK)
		draw_rect(Rect2(sr.position.x, sr.position.y + _streak_pop * 2.0, sr.size.x, sr.size.y - 3.0), UiKit.C_ORANGE)
		_streak_label.position.y = sr.position.y + 12.0 + _streak_pop * 2.0
		MenuIcons.draw_icon(self, "bolt", sr.position + Vector2(19, 24 + _streak_pop * 2.0), 18.0, UiKit.C_ACCENT_FG)
	elif _streak_label != null:
		_streak_label.visible = false

	# 5) 纯图标事件徽章（顶部居中，方环扩散）
	if _badge_t < BADGE_DUR and _badge_kind != "":
		var fade_in := clampf(_badge_t / 0.14, 0.0, 1.0)
		var fade_out := clampf((BADGE_DUR - _badge_t) / 0.35, 0.0, 1.0)
		var a := minf(fade_in, fade_out)
		var s := lerpf(0.72, 1.0, 1.0 - pow(1.0 - fade_in, 3.0))
		var cx := size.x * 0.5
		var cy := 48.0
		var accent: Color = UiKit.C_TEAL if _badge_kind == "checkpoint" else UiKit.C_ORANGE

		for k in range(2):
			var p := fmod(_badge_t * 1.1 + float(k) * 0.5, 1.0)
			var rs := 58.0 + p * 54.0
			draw_rect(Rect2(cx - rs * 0.5, cy - rs * 0.5, rs, rs), Color(accent.r, accent.g, accent.b, (1.0 - p) * 0.38 * a), false, 2.0)

		var bw := 64.0 * s
		var bh := 52.0 * s
		var br := Rect2(cx - bw * 0.5, cy - bh * 0.5, bw, bh)
		draw_rect(br, Color(0.11, 0.16, 0.22, 0.92 * a))
		draw_rect(br, Color(accent.r, accent.g, accent.b, 0.95 * a), false, 2.0)
		var isz := 28.0 * s
		MenuIcons.draw_icon(self, "flag" if _badge_kind == "checkpoint" else "gate", Vector2(cx, cy - 2.0), isz, Color(UiKit.C_TEXT_LIGHT.r, UiKit.C_TEXT_LIGHT.g, UiKit.C_TEXT_LIGHT.b, a), Color(accent.r, accent.g, accent.b, a))
		draw_rect(Rect2(cx - bw * 0.32, br.end.y - 6.0, bw * 0.64 * clampf(1.0 - _badge_t / BADGE_DUR, 0.0, 1.0), 2.5), Color(accent.r, accent.g, accent.b, a))


func _on_pause_pressed() -> void:
	pause_requested.emit()
