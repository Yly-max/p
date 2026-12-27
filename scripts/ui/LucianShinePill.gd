# <!-- Lucian UX/UI Prompt #252 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#252 -->
extends Control
## 移植 Lucian #252 Shining expandable announcement pill：
## 每隔 4s 一道光扫过胶囊（.9s ease-in-out、skewX(-18deg)），滚动信息上翻下一条
## （18px 行高、.5s cubic-bezier(.3,1.2,.5,1)，滚到末尾副本后 .56s 瞬间归位）；
## 悬停边框变亮、箭头前移 3px（.3s cubic-bezier(.3,1.6,.5,1)）；点击展开面板
## （max-height .45s cubic-bezier(.2,.9,.3,1)），三行详情依次下落淡入（.4s cubic-bezier(.3,1.3,.5,1)，delay .08+.07*i）。
## 面板内提供两个可点按钮直接跳转「每日签到」或「每日一关」。

signal checkin_requested
signal daily_requested
signal open_changed(is_open: bool)

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")

var messages: Array = ["公告加载中"]
var items: Array = []
var tag_text := "NEW"
var reduced_motion := false
var is_open := false

var pill_h := 32.0
var panel_h_max := 148.0
var _k := 0
var _cycle_t := 0.0
var _first_delay := 1.6
var _shine_t := -1.0
var _roll_t := 1.0
var _roll_from := 0.0
var _roll_to := 0.0
var _open_t := 0.0
var _hover := false
var _elapsed := 0.0

var _roll_clip: Control
var _strip: Control
var _labels: Array = []
var _panel: Control
var _panel_bg: Control
var _item_rows: Array = []
var _checkin_btn: Button
var _daily_btn: Button
var _font: Font


func _ready() -> void:
	clip_contents = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_font = UiKit.bold_font()

	_roll_clip = Control.new()
	_roll_clip.clip_contents = true
	_roll_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_roll_clip)

	_strip = Control.new()
	_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_roll_clip.add_child(_strip)
	_rebuild_messages()

	# 展开面板（父容器裁切高度变化，内部固定布局）
	_panel = Control.new()
	_panel.clip_contents = true
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.visible = false
	add_child(_panel)

	_panel_bg = ColorRect.new()
	_panel_bg.color = Color("#1A2636")
	_panel_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_panel_bg)

	for i in range(3):
		var row := _make_item_row(i)
		_panel.add_child(row["root"])
		_item_rows.append(row)

	_checkin_btn = UiKit.make_button("每日签到", true, 112.0, 28.0, 12)
	_checkin_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_checkin_btn.pressed.connect(func() -> void: checkin_requested.emit())
	_panel.add_child(_checkin_btn)

	_daily_btn = UiKit.make_button("每日一关", false, 112.0, 28.0, 12)
	_daily_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_daily_btn.pressed.connect(func() -> void: daily_requested.emit())
	_panel.add_child(_daily_btn)

	_layout_children()
	resized.connect(_on_resized)
	mouse_entered.connect(func() -> void: _hover = true; queue_redraw())
	mouse_exited.connect(func() -> void: _hover = false; queue_redraw())
	set_process(true)


func _on_resized() -> void:
	if _roll_clip == null:
		return
	_layout_children()
	_rebuild_messages()


func _make_item_row(i: int) -> Dictionary:
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tag := Label.new()
	tag.add_theme_font_override("font", UiKit.bold_font())
	tag.add_theme_font_size_override("font_size", 10)
	tag.add_theme_color_override("font_color", UiKit.C_ORANGE)
	tag.position = Vector2(12, 2)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tag)
	var title := Label.new()
	title.add_theme_font_override("font", UiKit.bold_font())
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", Color("#F2F6FC"))
	title.position = Vector2(68, 1)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(title)
	var sub := Label.new()
	sub.add_theme_font_override("font", UiKit.regular_font())
	sub.add_theme_font_size_override("font_size", 10)
	sub.add_theme_color_override("font_color", Color("#9FB0C3"))
	sub.position = Vector2(68, 17)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(sub)
	return {"root": root, "tag": tag, "title": title, "sub": sub}


func refresh_content(new_tag: String, new_messages: Array, new_items: Array) -> void:
	tag_text = new_tag
	messages = new_messages if not new_messages.is_empty() else ["..."]
	items = new_items
	_k = 0
	if _strip != null:
		_rebuild_messages()
		_roll_t = 1.0
		_strip.position.y = 0.0
	_refresh_items_text()


func _rebuild_messages() -> void:
	for ch in _strip.get_children():
		ch.queue_free()
	_labels.clear()
	# 原实现 NEWS.concat(NEWS[0])：末尾追加一条首消息副本用于无缝循环滚动
	for i in range(messages.size() + 1):
		var l := Label.new()
		l.text = str(messages[i % messages.size()])
		l.add_theme_font_override("font", UiKit.bold_font())
		l.add_theme_font_size_override("font_size", 12)
		l.add_theme_color_override("font_color", Color("#EDF3FC"))
		l.position = Vector2(0, 18.0 * i)
		l.size = Vector2(maxf(100.0, size.x - 130.0), 18.0)
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_strip.add_child(l)
		_labels.append(l)


func _refresh_items_text() -> void:
	for i in range(_item_rows.size()):
		var row: Dictionary = _item_rows[i]
		if i < items.size():
			var it: Dictionary = items[i]
			row["tag"].text = str(it.get("tag", ""))
			row["title"].text = str(it.get("title", ""))
			row["sub"].text = str(it.get("sub", ""))


func _layout_children() -> void:
	_roll_clip.position = Vector2(66.0, (pill_h - 18.0) * 0.5)
	_roll_clip.size = Vector2(maxf(60.0, size.x - 100.0), 18.0)
	_strip.size = Vector2(_roll_clip.size.x, 18.0 * (messages.size() + 1))
	for i in range(_labels.size()):
		_labels[i].size = Vector2(_strip.size.x, 18.0)
	_panel.position = Vector2(0, pill_h + 6.0)
	_panel.size = Vector2(size.x, panel_h_max * _open_t)
	_panel_bg.size = _panel.size
	for i in range(_item_rows.size()):
		var row: Dictionary = _item_rows[i]
		row["root"].position = Vector2(0, 10.0 + float(i) * 31.0)
		row["root"].size = Vector2(size.x, 30.0)
	_checkin_btn.position = Vector2(12.0, panel_h_max - 36.0)
	_daily_btn.position = Vector2(size.x - 124.0, panel_h_max - 36.0)
	queue_redraw()


func toggle_open(force: bool = false) -> void:
	var target := (not is_open) if not force else true
	if target == is_open:
		return
	is_open = target
	if is_open and reduced_motion:
		_open_t = 1.0
	elif is_open:
		_open_t = 0.0
	if is_open:
		_panel.visible = true
		_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_refresh_items_text()
	# 更新按钮主题文字以匹配语言
	_checkin_btn.text = I18n.t("menu_checkin")
	_daily_btn.text = I18n.t("menu_daily")
	_layout_children()
	open_changed.emit(is_open)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var pos := (event as InputEventMouseButton).position
		if pos.y <= pill_h + 4.0:
			toggle_open()
			accept_event()


func _process(delta: float) -> void:
	_elapsed += delta
	# 光扫（.9s ease-in-out）
	if _shine_t >= 0.0 and not reduced_motion:
		_shine_t += delta / 0.9
		if _shine_t >= 1.0:
			_shine_t = -1.0

	# 4s 周期滚动与光扫（展开时暂停轮换，对应 if (open ...) return）
	if not is_open and not reduced_motion:
		_cycle_t += delta
		var wait_t := 4.0 if _first_delay < 0.0 else 1.6
		if _cycle_t >= wait_t:
			_first_delay = -1.0
			_cycle_t = 0.0
			_shine_t = 0.0
			_roll_from = -18.0 * float(_k)
			_k += 1
			_roll_to = -18.0 * float(_k)
			_roll_t = 0.0

	if _roll_t < 1.0:
		_roll_t = minf(1.0, _roll_t + delta / 0.5)
		var e := MenuAnim.pill_roll_curve(_roll_t)
		_strip.position.y = lerpf(_roll_from, _roll_to, e)
		if _roll_t >= 1.0 and _k >= messages.size():
			_k = 0
			_strip.position.y = 0.0

	# 展开/收起动画（.45s unfold_curve 与 .25s 透明度）
	var target_t := 1.0 if is_open else 0.0
	if reduced_motion:
		_open_t = target_t
	else:
		var dur := 0.45 if is_open else 0.28
		_open_t = move_toward(_open_t, target_t, delta / dur)
	_panel.visible = _open_t > 0.005
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP if is_open else Control.MOUSE_FILTER_IGNORE
	if _panel.visible:
		var eh := unfold_t_to_h(_open_t)
		_panel.size.y = eh
		_panel_bg.size = Vector2(size.x, eh)
		_panel.modulate.a = clampf(_open_t * 2.5, 0.0, 1.0)
		for i in range(_item_rows.size()):
			var row: Dictionary = _item_rows[i]
			var delay := 0.08 + float(i) * 0.07
			var local_t := clampf((_open_t - delay) / 0.35, 0.0, 1.0)
			if not is_open:
				local_t = 1.0
			row["root"].modulate.a = local_t
			row["root"].position.y = (10.0 + float(i) * 31.0) - 6.0 * (1.0 - MenuAnim.drop_curve(local_t))
	queue_redraw()


var _roll_base := 0.0

func unfold_t_to_h(t: float) -> float:
	return panel_h_max * MenuAnim.unfold_curve(t)


func _draw() -> void:
	var w := size.x
	var pl_rect := Rect2(0, 0, w, pill_h)
	var accent := UiKit.C_ORANGE
	# 胶囊主体（矩形几何：柔和圆角 10px）
	draw_style_box(UiKit.make_style_box(Color("#1A2636"), accent if _hover else Color("#34475F"), 2 if _hover else 1, 10.0, 8.0), pl_rect)

	# 标签徽章 .u252-tg
	draw_style_box(UiKit.make_style_box(accent, accent, 0, 8.0, 4.0), Rect2(4, 4, 56, pill_h - 8.0))
	var tag_col := UiKit.C_ACCENT_FG
	var tw := _font.get_string_size(tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	draw_string(_font, Vector2(4 + (56 - tw) * 0.5, pill_h * 0.5 + 4.0), tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, tag_col)

	# 扫光（每 4s 一次，0.9s 横掠胶囊；线段精确裁剪在胶囊内区）
	if _shine_t >= 0.0 and not reduced_motion:
		var x_pos := lerpf(-60.0, w + 60.0, _shine_t)
		for s in range(7):
			var off := (float(s) - 3.0) * 8.0
			var alpha := (1.0 - absf(float(s) - 3.0) / 4.0) * 0.24
			var p_a := Vector2(x_pos + off + pill_h * 0.32, 2.0)
			var p_b := Vector2(x_pos + off - pill_h * 0.32, pill_h - 2.0)
			_clip_draw_line(p_a, p_b, Rect2(4, 2, w - 8, pill_h - 4), Color(1, 1, 1, alpha), 6.0)

	# 右侧箭头（悬停右移 3px 并变主题色）
	var ax := w - 16.0 + (3.0 if _hover else 0.0)
	var ay := pill_h * 0.5
	var acol := accent if _hover else Color("#9FB0C3")
	draw_line(Vector2(ax - 4, ay), Vector2(ax + 4, ay), acol, 1.8, true)
	draw_polyline(PackedVector2Array([Vector2(ax, ay - 3.5), Vector2(ax + 4, ay), Vector2(ax, ay + 3.5)]), acol, 1.8, true)

	# 面板描边
	if _panel.visible and _open_t > 0.01:
		draw_rect(Rect2(0, pill_h + 6.0, w, _panel.size.y), Color(1, 1, 1, 0.10), false, 1.0)



func _clip_draw_line(a: Vector2, b: Vector2, r: Rect2, col: Color, width: float) -> void:
	# Liang-Barsky 线段裁剪到矩形
	var dx := b.x - a.x
	var dy := b.y - a.y
	var u1 := 0.0
	var u2 := 1.0
	var p := [-dx, dx, -dy, dy]
	var q := [a.x - r.position.x, r.end.x - a.x, a.y - r.position.y, r.end.y - a.y]
	for i in range(4):
		if absf(p[i]) < 1e-6:
			if q[i] < 0.0:
				return
		else:
			var t: float = float(q[i]) / float(p[i])
			if p[i] < 0.0:
				if t > u2: return
				if t > u1: u1 = t
			else:
				if t < u1: return
				if t < u2: u2 = t
	if u1 <= u2:
		draw_line(a + Vector2(dx, dy) * u1, a + Vector2(dx, dy) * u2, col, width)
