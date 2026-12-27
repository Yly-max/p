# <!-- Lucian UX/UI Prompt #009 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#009 -->
extends Button
## 移植 Lucian #009 Rolling label button：
## 悬停时每个字符槽逐字上滚（单字延迟 i*22ms、时长 .55s ux-ease，第二行副字自下方滚入）；
## 右侧徽标内箭头滑出（右上），另一枚箭头自左下延迟 .08s 滑入；按压时颜色自底部涌入（.7s ux-ease）。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")
const LucianMotion = preload("res://scripts/ui/LucianMotion.gd")

var font_size := 20
var dark_mode := true
var show_orb := true
var reduced_motion := false

var _hover_t := 0.0
var _hover_on := false
var _press_fill := 0.0
var _orb_t := 1.0
var _font: Font


func _ready() -> void:
	_font = UiKit.bold_font()
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	pivot_offset = size * 0.5
	mouse_entered.connect(func() -> void:
		_hover_on = true
		if reduced_motion:
			_hover_t = 0.6
	)
	mouse_exited.connect(func() -> void:
		_hover_on = false
	)
	button_down.connect(func() -> void:
		if not reduced_motion:
			_press_fill = 0.0
	)
	LucianMotion.attach_button_motion(self, false)


func _process(delta: float) -> void:
	pivot_offset = size * 0.5
	# 悬停总时长需覆盖最后一个字符的延迟
	var target_max := 0.6
	if _hover_on:
		_hover_t = minf(target_max, _hover_t + delta)
	else:
		_hover_t = maxf(0.0, _hover_t - delta * 1.6)
	var target_fill := 1.0 if is_pressed() else 0.0
	_press_fill = move_toward(_press_fill, target_fill, delta / 0.22)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var ink := Color("#F3F6FB") if dark_mode else UiKit.C_SLATE
	var panel_bg := Color("#182233") if dark_mode else UiKit.C_CREAM
	var line_col := Color(0.85, 0.90, 0.97, 0.22) if dark_mode else UiKit.C_SLATE

	draw_style_box(UiKit.make_style_box(panel_bg, line_col, 1, 14.0, 8.0), Rect2(0, 0, w, h))
	if _press_fill > 0.01:
		var fh := h * MenuAnim.ux_ease(_press_fill)
		draw_rect(Rect2(2, h - fh, w - 4, fh), UiKit.C_ORANGE if dark_mode else UiKit.C_SLATE)
	elif is_hovered():
		draw_rect(Rect2(2, 2, w - 4, h - 4), Color(1, 1, 1, 0.04))

	# 文字区域宽度严格避让右侧 orb 徽标
	var orb_sz := h - 18.0
	var orb_rect := Rect2(w - orb_sz - 9.0, 9.0, orb_sz, orb_sz) if show_orb else Rect2()
	var left_pad := 18.0
	var right_limit := (orb_rect.position.x - 12.0) if show_orb else (w - 18.0)
	var avail := maxf(24.0, right_limit - left_pad)
	var fsz := font_size
	var gap := maxf(0.5, fsz * 0.03)
	var chars: Array = []
	for ch in text:
		chars.append(ch)
	var total_w := 0.0
	for ch in chars:
		total_w += _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x + gap
	total_w = maxf(0.0, total_w - gap)
	if total_w > avail:
		fsz = maxi(12, int(floor(float(fsz) * avail / maxf(1.0, total_w))))
		gap = maxf(0.5, fsz * 0.03)
		total_w = 0.0
		for ch in chars:
			total_w += _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x + gap
		total_w = maxf(0.0, total_w - gap)

	var line_h := float(fsz) + 6.0
	var band_top := (h - line_h) * 0.5
	var base_y := band_top + float(fsz) * 0.88
	var label_col := ink
	if _press_fill > 0.5:
		label_col = UiKit.C_ACCENT_FG if dark_mode else Color("#FFF5E8")

	# 用真实裁剪容器模拟 .u009-word overflow:hidden：通过线段裁剪将文字按像素点阵裁剪过于复杂，
	# 改为仅在字符槽矩形内绘制，超出槽顶的字符裁剪其顶部/底部（用与底色一致的遮罩条覆盖文字带外区域）
	var cur_x := left_pad + (avail - total_w) * 0.5
	for i in range(chars.size()):
		var ch_s: String = chars[i]
		var cw := _font.get_string_size(ch_s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
		var u := clampf((_hover_t - float(i) * 0.022) / 0.55, 0.0, 1.0)
		var e := MenuAnim.ux_ease(u) if not reduced_motion else u
		var y1 := base_y - line_h * e
		var y2 := base_y + line_h - line_h * e
		draw_string(_font, Vector2(cur_x, y1), ch_s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, label_col)
		if u > 0.02:
			draw_string(_font, Vector2(cur_x, y2), ch_s, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, label_col)
		cur_x += cw + gap

	# 文字带外遮罩（避开圆角两侧，裁掉滚出窗口的字形部分）
	draw_rect(Rect2(10, 4, w - 20, maxf(0.0, band_top - 4.0)), panel_bg)
	draw_rect(Rect2(10, band_top + line_h, w - 20, maxf(0.0, h - (band_top + line_h) - 4.0)), panel_bg)
	draw_rect(Rect2(0, 0, w, h), line_col, false, 1.5)

	# 右侧 orb 徽标（箭头严格裁剪在 orb 内区，不溢出按钮）
	if show_orb:
		var orb_c := orb_rect.get_center()
		var orb_col := UiKit.C_ORANGE if _press_fill < 0.5 else ink
		draw_style_box(UiKit.make_style_box(orb_col, orb_col, 0, 10.0, 4.0), orb_rect)
		var u_ar := 0.0 if reduced_motion else clampf(_hover_t / 0.55, 0.0, 1.0)
		var u_ar2 := 0.0 if reduced_motion else clampf((_hover_t - 0.08) / 0.55, 0.0, 1.0)
		var shift1 := orb_sz * 0.75 * MenuAnim.ux_ease(u_ar)
		var shift2 := orb_sz * 0.75 * (1.0 - MenuAnim.ux_ease(u_ar2))
		var arr_col := UiKit.C_ACCENT_FG if _press_fill < 0.5 else panel_bg
		var inner := orb_rect.grow(-4.0)
		_draw_arrow_clipped(orb_c + Vector2(shift1, -shift1), orb_sz * 0.22, inner, arr_col)
		_draw_arrow_clipped(orb_c + Vector2(-shift2, shift2), orb_sz * 0.22, inner, arr_col)

	if has_focus():
		draw_rect(Rect2(2, 2, w - 4, h - 4), UiKit.C_ORANGE, false, 2.0)


func _draw_border_only(w: float, h: float, line_col: Color) -> void:
	draw_rect(Rect2(0, 0, w, h), line_col, false, 1.5)


func _draw_arrow_clipped(c: Vector2, r: float, clip_r: Rect2, col: Color) -> void:
	_clip_seg(c + Vector2(-r * 0.6, r * 0.6), c + Vector2(r * 0.6, -r * 0.6), clip_r, col, 2.0)
	_clip_seg(c + Vector2(-r * 0.5, -r * 0.6), c + Vector2(r * 0.6, -r * 0.6), clip_r, col, 2.0)
	_clip_seg(c + Vector2(r * 0.6, -r * 0.6), c + Vector2(r * 0.6, r * 0.5), clip_r, col, 2.0)


func _clip_seg(a: Vector2, b: Vector2, r: Rect2, col: Color, width: float) -> void:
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
