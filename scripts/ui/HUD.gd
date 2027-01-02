extends Control
## 关卡内 HUD v3.0「Porcelain」：关卡号圆角小卡 + 圆角进度条；收集品为三枚圆角小方；
## 事件反馈改为顶部居中的白色圆角图标徽章（青=检查点小旗，橙=闸门开启），全程零文字、零厚重深色块。

signal pause_requested

const UiKit = preload("res://scripts/ui/UiKit.gd")
const PauseButton = preload("res://scripts/ui/PauseButton.gd")

const BADGE_DUR := 1.25
const INK := Color("#0B1220")
const LINE := Color(0.06, 0.09, 0.16, 0.09)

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

	_level_label = UiKit.make_label("1-01", 22, INK, true)
	add_child(_level_label)

	_collected_label = UiKit.make_label("0 / 3", 16, INK)
	_collected_label.visible = false
	add_child(_collected_label)

	_time_label = UiKit.make_label("00:00.00", 19, INK, true)
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_time_label)

	_streak_panel = Control.new()
	_streak_panel.visible = false
	_streak_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_streak_panel)
	_streak_label = UiKit.make_label("", 15, UiKit.C_ACCENT_FG, true)
	_streak_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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
	_level_label.position = Vector2(56, 24)
	_time_label.position = Vector2(w - 196, 22)
	_time_label.size = Vector2(112, 30)
	_streak_label.position = Vector2(w - 330, 27)
	_streak_label.size = Vector2(50, 22)
	_pause_button.position = Vector2(w - 62, 16)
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


func _rrect(rect: Rect2, radius: float, fill: Color, border: Color = Color(0, 0, 0, 0), bw: int = 0, shadow: int = 0, shadow_col: Color = Color(0, 0, 0, 0), shadow_off: Vector2 = Vector2.ZERO) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.border_width_left = bw
	sb.border_width_right = bw
	sb.border_width_top = bw
	sb.border_width_bottom = bw
	sb.corner_radius_top_left = int(radius)
	sb.corner_radius_top_right = int(radius)
	sb.corner_radius_bottom_left = int(radius)
	sb.corner_radius_bottom_right = int(radius)
	sb.shadow_size = shadow
	sb.shadow_color = shadow_col
	sb.shadow_offset = shadow_off
	draw_style_box(sb, rect)


func _draw() -> void:
	if not _built:
		return
	var w := size.x if size.x > 10.0 else 1280.0

	# 左上：白色玻璃圆角关卡号卡 + 圆角进度条（青点终点 + 青色检查点刻度）
	_rrect(Rect2(22, 16, 122, 46), 16.0, Color(1, 1, 1, 0.86), LINE, 1, 8, Color(0.04, 0.07, 0.13, 0.10), Vector2(0, 3))
	_rrect(Rect2(35, 34, 10, 10), 5.0, UiKit.C_ORANGE)
	var rail_x := 26.0
	var rail_w := 112.0
	var rail_y := 72.0
	_rrect(Rect2(rail_x, rail_y, rail_w, 6.0), 3.0, Color(0.06, 0.09, 0.16, 0.10))
	if _ratio > 0.004:
		_rrect(Rect2(rail_x, rail_y, rail_w * _ratio, 6.0), 3.0, UiKit.C_ORANGE)
	if _checkpoint_reached:
		var cp_x := rail_x + rail_w * clampf(_checkpoint_ratio, 0.0, 1.0)
		_rrect(Rect2(cp_x - 1.5, rail_y - 3.0, 3.0, 12.0), 1.5, UiKit.C_TEAL)
	_rrect(Rect2(rail_x + rail_w - 2.0, rail_y - 2.0, 10.0, 10.0), 5.0, Color(1, 1, 1, 0.95))
	_rrect(Rect2(rail_x + rail_w - 1.0, rail_y - 1.0, 8.0, 8.0), 4.0, UiKit.C_TEAL)

	# 连胜胶囊（仅 >0 显示）
	if _streak_value > 0:
		var sr := Rect2(w - 334, 19, 58, 38)
		_rrect(Rect2(sr.position.x, sr.position.y + 3.0, sr.size.x, sr.size.y), 14.0, UiKit.C_ORANGE_DARK)
		_rrect(Rect2(sr.position.x, sr.position.y + _streak_pop * 2.0, sr.size.x, sr.size.y - 3.0), 14.0, UiKit.C_ORANGE)
	elif _streak_label != null:
		_streak_label.visible = false

	# 右上：三枚圆角收集小方
	for i in range(mini(_total_collectibles, 6)):
		var sx := w - 286.0 + float(i) * 22.0
		var sy := 28.0
		var pop: float = float(_col_pop[i]) if i < _col_pop.size() else 0.0
		var extra := 5.0 * pop
		var r := Rect2(sx - extra * 0.5, sy - extra * 0.5, 16.0 + extra, 16.0 + extra)
		if i < _collected_now:
			_rrect(r, 5.0, UiKit.C_YELLOW, Color(INK, 0.18), 1, 4, Color(UiKit.C_YELLOW.r, UiKit.C_YELLOW.g, UiKit.C_YELLOW.b, 0.35), Vector2(0, 2))
			_rrect(Rect2(r.position.x + 3, r.position.y + 3, 5, 4), 2.0, Color(1, 1, 1, 0.6))
		else:
			_rrect(r, 5.0, Color(1, 1, 1, 0.55), Color(0.06, 0.09, 0.16, 0.16), 1)

	# 事件徽章：顶部居中白色圆角小卡，图形随进度放大，零文字
	if _badge_t < BADGE_DUR and _badge_kind != "":
		var fade_in := clampf(_badge_t / 0.16, 0.0, 1.0)
		var fade_out := clampf((BADGE_DUR - _badge_t) / 0.40, 0.0, 1.0)
		var a := minf(fade_in, fade_out)
		var s := lerpf(0.78, 1.0, 1.0 - pow(1.0 - fade_in, 3.0))
		var cx := w * 0.5
		var cy := 44.0
		var bw := 68.0 * s
		var bh := 48.0 * s
		var accent: Color = UiKit.C_TEAL if _badge_kind == "checkpoint" else UiKit.C_ORANGE
		_rrect(Rect2(cx - bw * 0.5, cy - bh * 0.5, bw, bh), 16.0, Color(1, 1, 1, 0.94 * a), Color(accent.r, accent.g, accent.b, 0.55 * a), 1, 10, Color(0.04, 0.07, 0.13, 0.16 * a), Vector2(0, 4))
		var col := Color(accent.r, accent.g, accent.b, a)
		if _badge_kind == "checkpoint":
			_rrect(Rect2(cx - 9.0, cy - 13.0, 3.0, 26.0), 1.5, col)
			_rrect(Rect2(cx - 6.0, cy - 13.0, 16.0, 10.0), 3.0, col)
		else:
			_rrect(Rect2(cx - 10.0, cy - 12.0, 4.0, 24.0), 2.0, col)
			_rrect(Rect2(cx + 6.0, cy - 12.0, 4.0, 24.0), 2.0, col)
			_rrect(Rect2(cx - 10.0, cy - 12.0, 20.0, 4.0), 2.0, col)
		var rem := clampf(1.0 - _badge_t / BADGE_DUR, 0.0, 1.0)
		_rrect(Rect2(cx - 20.0, cy + bh * 0.5 - 7.0, 40.0 * rem, 3.0), 1.5, col)


func ink_dark() -> Color:
	return INK


func _on_pause_pressed() -> void:
	pause_requested.emit()
