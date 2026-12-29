extends Button
## 主菜单排版式按键 v2.5「纸与方」：没有盒子、厚唇、图标贴纸与焦点括号。
## primary = 一条深墨平涂主操作条；normal / accent / quiet = 一道细线 + 极小的方形引导点，外框固定、内部轻移。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")

var variant := "normal"
var content_mode := "row"
var icon_kind := ""
var mini_badge := ""
var tag_text := ""
var show_dot := false
var font_size := 17
var reduced_motion := false

var _hover := 0.0
var _hover_flag := false
var _press := 0.0


func _ready() -> void:
	for col_key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
		add_theme_color_override(col_key, Color(1, 1, 1, 0))
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	flat = true
	focus_mode = Control.FOCUS_ALL
	mouse_entered.connect(func() -> void: _hover_flag = true; queue_redraw())
	mouse_exited.connect(func() -> void: _hover_flag = false; queue_redraw())
	focus_entered.connect(func() -> void: queue_redraw())
	focus_exited.connect(func() -> void: queue_redraw())
	button_down.connect(func() -> void: queue_redraw())
	button_up.connect(func() -> void: queue_redraw())


func _process(delta: float) -> void:
	var ht := 1.0 if (_hover_flag or is_hovered() or has_focus()) and not disabled else 0.0
	var pt := 1.0 if is_pressed() else 0.0
	var nh := move_toward(_hover, ht, delta / (MenuAnim.T_HOVER if ht > _hover else 0.2))
	var np := move_toward(_press, pt, delta / MenuAnim.T_PRESS)
	if absf(nh - _hover) > 0.001 or absf(np - _press) > 0.001:
		_hover = nh
		_press = np
		queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var e := _hover if reduced_motion else MenuAnim.emil_out(_hover)
	var p := _press if reduced_motion else MenuAnim.emil_out(_press)
	var font_b := UiKit.bold_font()

	if variant == "primary" and content_mode == "row":
		_draw_primary(w, h, e, p, font_b)
	else:
		_draw_line(w, h, e, p, font_b)

	if has_focus():
		draw_rect(Rect2(0, h - 2.0, minf(w, 44.0), 2.0), UiKit.C_ORANGE)


func _draw_primary(w: float, h: float, e: float, p: float, font_b: Font) -> void:
	var bg := UiKit.C_SLATE_DARK.lerp(UiKit.C_SLATE, e * 0.55)
	draw_rect(Rect2(0, 0, w, h), bg)
	# 左侧只在悬停时浮出一道 3px 橙色边线，其余全平
	draw_rect(Rect2(0, 0, 3.0 * e, h), UiKit.C_ORANGE)

	var left_x := 28.0 + e * 5.0 + p * 2.0
	var right_x := w - 28.0
	if tag_text != "":
		var tfsz := 18
		var tw := font_b.get_string_size(tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz).x
		draw_rect(Rect2(right_x - tw - 20.0, h * 0.28, 1.0, h * 0.44), Color(1, 1, 1, 0.2))
		draw_string(font_b, Vector2(right_x - tw, h * 0.5 + tfsz * 0.34), tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz, UiKit.C_ORANGE_LIGHT)
		right_x -= tw + 34.0

	var fsz := font_size
	var max_w := maxf(24.0, right_x - left_x)
	var tw0 := font_b.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	if tw0 > max_w:
		fsz = maxi(13, int(floor(float(fsz) * max_w / maxf(1.0, tw0))))
	draw_string(font_b, Vector2(left_x, h * 0.5 + float(fsz) * 0.35 + p * 2.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, UiKit.C_TEXT_LIGHT)


func _draw_line(w: float, h: float, e: float, p: float, font_b: Font) -> void:
	var base_line: Color = UiKit.C_ACCENT_PALE_2
	if variant == "quiet":
		base_line = Color(UiKit.C_ACCENT_PALE_2.r, UiKit.C_ACCENT_PALE_2.g, UiKit.C_ACCENT_PALE_2.b, e * 0.9)
	else:
		base_line = base_line.lerp(UiKit.C_ORANGE, e)
	draw_rect(Rect2(0, h - 1.0, w, 1.0), base_line)

	if variant != "quiet":
		# 一枚极小的方形引导点：悬停时从方点拉伸成短竖线
		var mh := lerpf(5.0, 13.0, e)
		var mc := Color(UiKit.C_ACCENT_PALE_2.r, UiKit.C_ACCENT_PALE_2.g, UiKit.C_ACCENT_PALE_2.b, 0.9).lerp(UiKit.C_ORANGE, maxf(e, 0.25 if variant == "accent" else 0.0))
		draw_rect(Rect2(0, h * 0.5 - mh * 0.5, 4.0, mh), mc)

	var fg := UiKit.C_SLATE if variant != "quiet" else UiKit.C_MUTED
	if disabled:
		fg = UiKit.C_MUTED
	fg = fg.lerp(UiKit.C_ORANGE_DARK, e * 0.5)
	var left_x := 18.0 + e * 5.0 + p * 1.5
	var right_x := w - 8.0

	if show_dot:
		draw_rect(Rect2(right_x - 6.0, h * 0.5 - 3.0, 6, 6), UiKit.C_ORANGE)
		right_x -= 18.0
	if mini_badge == "mirror":
		draw_rect(Rect2(right_x - 12.0, h * 0.5 - 4.0, 2, 8), UiKit.C_ORANGE_DARK)
		draw_rect(Rect2(right_x - 7.0, h * 0.5 - 4.0, 2, 8), UiKit.C_ORANGE)
		right_x -= 22.0
	elif mini_badge == "classic":
		draw_rect(Rect2(right_x - 9.0, h * 0.5 - 3.0, 6, 6), UiKit.C_ACCENT_PALE_2, false, 1.0)
		right_x -= 18.0
	if tag_text != "":
		var tfsz := 12
		var tw := font_b.get_string_size(tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz).x
		draw_string(font_b, Vector2(right_x - tw, h * 0.5 + tfsz * 0.34), tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz, UiKit.C_MUTED)
		right_x -= tw + 12.0

	var fsz := font_size
	var max_w := maxf(24.0, right_x - left_x)
	var tw0 := font_b.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	if tw0 > max_w:
		fsz = maxi(12, int(floor(float(fsz) * max_w / maxf(1.0, tw0))))
	draw_string(font_b, Vector2(left_x, h * 0.5 + float(fsz) * 0.35 + p * 1.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, fg)
