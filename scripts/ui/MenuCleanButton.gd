extends Button
## 大厂圆角按钮 v3.0：所有按钮带 Lucian #002 风格 scale 微交互（悬停 1.032 / 按下 0.958），
## 圆角、柔光阴影、内容轻移；外框位置不变，缩放围绕自身中心。
## variant: primary（主题色主按钮）/ normal（白色圆角卡片）/ accent（浅主题色卡片）/ quiet（透明轻按钮）

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")

var variant := "normal"
var content_mode := "row"
var icon_kind := ""
var mini_badge := ""
var tag_text := ""
var show_dot := false
var font_size := 15
var reduced_motion := false

var _hover := 0.0
var _hover_flag := false
var _press := 0.0
var _down_hold := false


func _ready() -> void:
	for col_key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
		add_theme_color_override(col_key, Color(1, 1, 1, 0))
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	flat = true
	focus_mode = Control.FOCUS_ALL
	pivot_offset = size * 0.5
	resized.connect(func() -> void: pivot_offset = size * 0.5)
	mouse_entered.connect(func() -> void: _hover_flag = true; queue_redraw())
	mouse_exited.connect(func() -> void: _hover_flag = false; queue_redraw())
	focus_entered.connect(func() -> void: queue_redraw())
	focus_exited.connect(func() -> void: queue_redraw())
	button_down.connect(func() -> void: _down_hold = true; queue_redraw())
	button_up.connect(func() -> void: _down_hold = false; queue_redraw())


func _process(delta: float) -> void:
	var ht := 1.0 if (_hover_flag or is_hovered() or has_focus()) and not disabled else 0.0
	var pt := 1.0 if (is_pressed() or _down_hold) else 0.0
	var nh := move_toward(_hover, ht, delta / (MenuAnim.T_HOVER if ht > _hover else 0.2))
	var np := move_toward(_press, pt, delta / MenuAnim.T_PRESS)
	if absf(nh - _hover) > 0.001 or absf(np - _press) > 0.001:
		_hover = nh
		_press = np
		queue_redraw()
	if not reduced_motion:
		var e := MenuAnim.emil_out(_hover)
		var p := MenuAnim.emil_out(_press)
		var s := lerpf(1.0 + 0.032 * e, 0.958, p)
		scale = Vector2(s, s)


func _bg(rect: Rect2, radius: float, fill: Color, border: Color, bw: int, shadow: int, shadow_col: Color, shadow_off: Vector2) -> void:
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
	var w := size.x
	var h := size.y
	var e := _hover if reduced_motion else MenuAnim.emil_out(_hover)
	var p := _press if reduced_motion else MenuAnim.emil_out(_press)
	var font_b := UiKit.bold_font()

	match variant:
		"primary":
			_draw_primary(w, h, e, p, font_b)
		"quiet":
			_draw_quiet(w, h, e, p, font_b)
		_:
			_draw_card(w, h, e, p, font_b)

	if has_focus():
		var fc: Color = Color(0.04, 0.07, 0.13, 0.45) if variant == "primary" else Color(UiKit.C_ORANGE.r, UiKit.C_ORANGE.g, UiKit.C_ORANGE.b, 0.8)
		_bg(Rect2(-4, -4, w + 8, h + 8), 18.0, Color(0, 0, 0, 0), fc, 2, 0, Color(0, 0, 0, 0), Vector2.ZERO)


func _draw_primary(w: float, h: float, e: float, p: float, font_b: Font) -> void:
	var accent: Color = UiKit.C_ORANGE
	var top: Color = accent.lerp(UiKit.C_ORANGE_HOVER, 0.45 + 0.45 * e)
	var sh := 14 + int(round(6.0 * e))
	_bg(Rect2(0, 0, w, h), 20.0, top, Color(1, 1, 1, 0.26), 1, sh, Color(accent.r, accent.g, accent.b, 0.30 + 0.12 * e), Vector2(0, 8 + 2.0 * e))
	# 顶部柔光条
	_bg(Rect2(2, 2, w - 4, h * 0.46), 18.0, Color(1, 1, 1, 0.13), Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), Vector2.ZERO)

	var fg: Color = UiKit.C_ACCENT_FG
	var left_x := 28.0 + e * 4.0 + p * 1.5
	var right_x := w - 22.0
	if tag_text != "":
		var tfsz := 17
		var tw := font_b.get_string_size(tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz).x
		var pw := tw + 26.0
		var ph := minf(38.0, h - 30.0)
		var pr := Rect2(right_x - pw, (h - ph) * 0.5, pw, ph)
		_bg(pr, 12.0, Color(1, 1, 1, 0.24), Color(1, 1, 1, 0.30), 1, 0, Color(0, 0, 0, 0), Vector2.ZERO)
		draw_string(font_b, Vector2(pr.position.x, pr.position.y + ph * 0.5 + tfsz * 0.35), tag_text, HORIZONTAL_ALIGNMENT_CENTER, pw, tfsz, fg)
		right_x = pr.position.x - 14.0

	var fsz := font_size
	var max_w := maxf(24.0, right_x - left_x)
	var tw0 := font_b.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	if tw0 > max_w:
		fsz = maxi(13, int(floor(float(fsz) * max_w / maxf(1.0, tw0))))
	draw_string(font_b, Vector2(left_x, h * 0.5 + float(fsz) * 0.35 + p * 1.2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, fg)


func _draw_card(w: float, h: float, e: float, p: float, font_b: Font) -> void:
	var accent: Color = UiKit.C_ORANGE
	var base_bg: Color = UiKit.C_CREAM
	if variant == "accent":
		base_bg = UiKit.C_CREAM.lerp(UiKit.C_ACCENT_PALE, 0.72)
	var bg := base_bg.lerp(UiKit.C_ACCENT_PALE, e * 0.65)
	var border := Color(0.06, 0.09, 0.16, 0.08).lerp(Color(accent.r, accent.g, accent.b, 0.55), e)
	if variant == "accent":
		border = border.lerp(Color(accent.r, accent.g, accent.b, 0.28), 1.0 - e)
	if disabled:
		bg = Color(0.94, 0.95, 0.97, 0.8)
		border = Color(0.06, 0.09, 0.16, 0.05)
	var sh := 8 + int(round(7.0 * e))
	_bg(Rect2(0, 0, w, h), 14.0, bg, border, 1, sh, Color(0.05, 0.08, 0.15, 0.07 + 0.07 * e), Vector2(0, 3 + 2.0 * e))

	# 左侧引导点：悬停时从圆点拉成短竖胶囊
	var dot_h := lerpf(8.0, 18.0, e)
	var dot_col := Color(accent.r, accent.g, accent.b, maxf(0.45, e))
	_bg(Rect2(18.0, h * 0.5 - dot_h * 0.5, 8.0, dot_h), 4.0, dot_col, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), Vector2.ZERO)

	var fg: Color = UiKit.C_SLATE_DARK
	if disabled:
		fg = UiKit.C_MUTED
	else:
		fg = fg.lerp(UiKit.C_ORANGE_DARK, e * 0.28)
	var left_x := 38.0 + e * 3.0 + p * 1.5
	var right_x := w - 16.0

	if show_dot:
		_bg(Rect2(right_x - 10.0, h * 0.5 - 5.0, 10.0, 10.0), 5.0, accent, Color(1, 1, 1, 0.9), 2, 0, Color(0, 0, 0, 0), Vector2.ZERO)
		right_x -= 22.0
	if mini_badge == "mirror":
		_bg(Rect2(right_x - 14.0, h * 0.5 - 4.0, 3.0, 8.0), 1.5, _accent_dark(accent), Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), Vector2.ZERO)
		_bg(Rect2(right_x - 8.0, h * 0.5 - 4.0, 3.0, 8.0), 1.5, accent, Color(0, 0, 0, 0), 0, 0, Color(0, 0, 0, 0), Vector2.ZERO)
		right_x -= 24.0
	elif mini_badge == "classic":
		_bg(Rect2(right_x - 10.0, h * 0.5 - 4.0, 8.0, 8.0), 2.0, Color(0, 0, 0, 0), Color(0.39, 0.45, 0.55, 0.55), 1, 0, Color(0, 0, 0, 0), Vector2.ZERO)
		right_x -= 20.0
	if tag_text != "":
		var tfsz := 12
		var tw := font_b.get_string_size(tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz).x
		draw_string(font_b, Vector2(right_x - tw, h * 0.5 + tfsz * 0.35), tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz, UiKit.C_MUTED)
		right_x -= tw + 12.0

	var fsz := font_size
	var max_w := maxf(24.0, right_x - left_x)
	var tw0 := font_b.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	if tw0 > max_w:
		fsz = maxi(12, int(floor(float(fsz) * max_w / maxf(1.0, tw0))))
	draw_string(font_b, Vector2(left_x, h * 0.5 + float(fsz) * 0.35 + p * 1.2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, fg)


func _accent_dark(accent: Color) -> Color:
	return accent.darkened(0.28)


func _draw_quiet(w: float, h: float, e: float, p: float, font_b: Font) -> void:
	if e > 0.01:
		_bg(Rect2(0, 0, w, h), 12.0, Color(1, 1, 1, 0.55 * e), Color(0.06, 0.09, 0.16, 0.08 * e), 1, 0, Color(0, 0, 0, 0), Vector2.ZERO)
	var fg := UiKit.C_MUTED.lerp(UiKit.C_SLATE_DARK, e)
	var fsz := font_size
	var tw := font_b.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	var left_x := 14.0 + e * 3.0 + p * 1.0
	var right_x := w - 14.0
	if tag_text != "":
		var tfsz := 11
		var tw2 := font_b.get_string_size(tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz).x
		draw_string(font_b, Vector2(right_x - tw2, h * 0.5 + tfsz * 0.35), tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz, UiKit.C_MUTED)
	draw_string(font_b, Vector2(left_x, h * 0.5 + float(fsz) * 0.35 + p * 1.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, fg)
