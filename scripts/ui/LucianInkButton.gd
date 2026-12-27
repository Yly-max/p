# <!-- Lucian UX/UI Prompt #006 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#006 -->
extends Button
## 移植 Lucian #006 Ink ripple button：
## 在鼠标按下的精确坐标生成墨水扩散（半径 far+4px、.75s ux-ease，对应 u006-ink keyframes）；
## 左侧小图标按下时播放 .9s u006-ring 铃音摆动关键帧（0/18/-15/11/-7/3/0 度）；文字在切换时 .5s spring 上滚。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")
const LucianMotion = preload("res://scripts/ui/LucianMotion.gd")

var font_size := 22
var reduced_motion := false

var _ripples: Array = []
var _ring_t := 99.0
var _prev_text := ""
var _text_roll := 1.0
var _label_now := ""
var _font: Font


func _ready() -> void:
	_font = UiKit.bold_font()
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pivot_offset = size * 0.5
	_label_now = text
	_prev_text = text
	add_theme_font_override("font", _font)
	add_theme_font_size_override("font_size", font_size)
	LucianMotion.attach_button_motion(self, true)
	button_down.connect(_on_button_down_visual)


func _on_button_down_visual() -> void:
	if reduced_motion:
		return
	# 键盘触发时鼠标不在按钮内则从中心起涟漪
	var local := get_local_mouse_position()
	if not Rect2(Vector2.ZERO, size).has_point(local):
		local = size * 0.5
	_add_ripple(local)
	_ring_t = 0.0


func set_label(s: String) -> void:
	if s == text:
		return
	_prev_text = _label_now
	_label_now = s
	text = s
	_text_roll = 1.0 if reduced_motion else 0.0
	queue_redraw()


func _process(delta: float) -> void:
	pivot_offset = size * 0.5
	for i in range(_ripples.size() - 1, -1, -1):
		_ripples[i]["t"] = float(_ripples[i]["t"]) + delta
		if float(_ripples[i]["t"]) >= 0.75:
			_ripples.remove_at(i)
	_ring_t += delta
	if _text_roll < 1.0:
		_text_roll = minf(1.0, _text_roll + delta / 0.5)
	queue_redraw()


func _add_ripple(local_pos: Vector2) -> void:
	var far := maxf(local_pos.x, size.x - local_pos.x) + maxf(local_pos.y, size.y - local_pos.y)
	# 精确使用 hypot 最大边距公式
	far = Vector2(maxf(local_pos.x, size.x - local_pos.x), maxf(local_pos.y, size.y - local_pos.y)).length()
	_ripples.append({"pos": local_pos, "t": 0.0, "r": far + 4.0})


func _draw() -> void:
	var w := size.x
	var h := size.y
	var bg_col := UiKit.C_ORANGE
	if is_hovered():
		bg_col = UiKit.C_ORANGE_HOVER
	if is_pressed():
		bg_col = UiKit.C_ORANGE_PRESSED
	var r := 14.0
	draw_style_box(UiKit.make_style_box(bg_col, UiKit.C_ORANGE_DARK, 2, r, 10.0), Rect2(0, 0, w, h))

	# 墨水扩散圆（裁剪在按钮圆角矩形内：用矩形相交绘制同心窄环带近似圆盘裁切）
	for rp in _ripples:
		var t := clampf(float(rp["t"]) / 0.75, 0.0, 1.0)
		var rad := float(rp["r"]) * MenuAnim.ux_ease(t)
		if rad <= 0.5:
			continue
		# 按水平扫描带绘制墨水圆截面（与矩形内区精确相交）
		var cpos: Vector2 = rp["pos"]
		var ink_col := UiKit.C_ORANGE_PRESSED.darkened(0.12)
		var band := 4.0
		var y0 := maxf(2.0, cpos.y - rad)
		var y1 := minf(h - 2.0, cpos.y + rad)
		var yy := y0
		while yy < y1:
			var ym := minf(yy + band, y1)
			var dy := (yy + ym) * 0.5 - cpos.y
			var half_w := sqrt(maxf(0.0, rad * rad - dy * dy))
			var xl := maxf(2.0, cpos.x - half_w)
			var xr := minf(w - 2.0, cpos.x + half_w)
			if xr > xl:
				draw_rect(Rect2(xl, yy, xr - xl, ym - yy), ink_col)
			yy = ym

	# 左侧方形小图标（带摆动动画）
	var icon_c := Vector2(34.0, h * 0.5)
	var rot := 0.0
	if _ring_t < 0.9 and not reduced_motion:
		# u006-ring keyframes: 0%{0} 15%{18} 30%{-15} 45%{11} 60%{-7} 75%{3} 100%{0}
		var u := _ring_t / 0.9
		rot = deg_to_rad(_ring_key(u))
	var icon_bg := Color("#FFF3E0")
	_draw_rot_rect(icon_c, Vector2(22, 22), rot, icon_bg)
	_draw_rot_rect(icon_c, Vector2(10, 10), rot + 0.25, UiKit.C_ORANGE)

	# 主文字（带 .u006-txt 切换上滚动画）与右侧箭头
	var label_str := _label_now if _label_now != "" else text
	var fsz := font_size
	var tw := _font.get_string_size(label_str, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	var lx := (w - tw) * 0.5 + 8.0
	var ly := h * 0.5 + fsz * 0.35
	var tcol := UiKit.C_ACCENT_FG
	if _text_roll < 1.0 and not reduced_motion:
		var e := MenuAnim.ux_spring(_text_roll)
		var old_w := _font.get_string_size(_prev_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
		draw_string(_font, Vector2(lx - old_w * 0.5, ly - 22.0 * e), _prev_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(tcol.r, tcol.g, tcol.b, 1.0 - e))
		draw_string(_font, Vector2(lx - tw * 0.5, ly + 22.0 * (1.0 - e)), label_str, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, tcol)
	else:
		draw_string(_font, Vector2(lx - tw * 0.5, ly), label_str, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, tcol)

	var ax := w - 32.0 + (3.0 if is_hovered() else 0.0)
	draw_line(Vector2(ax - 7, h * 0.5), Vector2(ax + 5, h * 0.5), tcol, 2.6, true)
	draw_polyline(PackedVector2Array([Vector2(ax - 1, h * 0.5 - 6), Vector2(ax + 5, h * 0.5), Vector2(ax - 1, h * 0.5 + 6)]), tcol, 2.6, true)

	if has_focus():
		draw_rect(Rect2(3, 3, w - 6, h - 6), Color("#FFF3E0"), false, 2.0)


static func _ring_key(u: float) -> float:
	var pts := [[0.0, 0.0], [0.15, 18.0], [0.30, -15.0], [0.45, 11.0], [0.60, -7.0], [0.75, 3.0], [1.0, 0.0]]
	for i in range(pts.size() - 1):
		if u <= float(pts[i + 1][0]):
			var t := (u - float(pts[i][0])) / maxf(0.0001, float(pts[i + 1][0]) - float(pts[i][0]))
			return lerpf(float(pts[i][1]), float(pts[i + 1][1]), MenuAnim.ux_ease(clampf(t, 0.0, 1.0)))
	return 0.0


func _draw_rot_rect(center: Vector2, sz: Vector2, rot: float, col: Color) -> void:
	var hx := sz.x * 0.5
	var hy := sz.y * 0.5
	var pts := PackedVector2Array([
		center + Vector2(-hx, -hy).rotated(rot),
		center + Vector2(hx, -hy).rotated(rot),
		center + Vector2(hx, hy).rotated(rot),
		center + Vector2(-hx, hy).rotated(rot),
	])
	draw_colored_polygon(pts, col)
