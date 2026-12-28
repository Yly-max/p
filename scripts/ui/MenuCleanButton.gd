extends Button
## 主菜单精密矩形按钮：纯直角几何，外框位置尺寸固定不动（遵循 emil-design-eng 防止光标下抖动）。
## 动效令牌遵循大厂规则：悬停 150ms 强 ease-out (0.23,1,0.32,1)，按压 120ms，reduced motion 仅保留颜色变化。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")

# primary = 主操作橙色实心；normal = 奶油白细框；accent = 签到浅暖底主题框；quiet = 低存在退出条
var variant := "normal"
var tag_text := ""
var show_dot := false
var font_size := 17
var reduced_motion := false

var _hover := 0.0
var _hover_flag := false
var _press := 0.0


func _ready() -> void:
	# 隐藏原生 Button 自带文字绘制，完全由脚本 _draw() 绘制，避免半透明底时叠出残影双字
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

	var bg := UiKit.C_CREAM
	var border := UiKit.C_ACCENT_PALE_2
	var border_w := 2.0
	var fg := UiKit.C_SLATE

	match variant:
		"primary":
			bg = UiKit.C_ORANGE.lerp(UiKit.C_ORANGE_HOVER, e)
			border = UiKit.C_ORANGE_DARK
			fg = UiKit.C_ACCENT_FG
		"accent":
			bg = UiKit.C_ACCENT_PALE.lerp(UiKit.C_ACCENT_PALE_2, e * 0.6)
			border = UiKit.C_ORANGE.lerp(UiKit.C_ORANGE_DARK, e)
			fg = Color("#1E2836")
		"quiet":
			bg = Color(UiKit.C_CREAM.r, UiKit.C_CREAM.g, UiKit.C_CREAM.b, 0.5 + 0.4 * e)
			border = Color(UiKit.C_ACCENT_PALE_2.r, UiKit.C_ACCENT_PALE_2.g, UiKit.C_ACCENT_PALE_2.b, 0.7)
			fg = UiKit.C_MUTED
		_:
			bg = UiKit.C_CREAM.lerp(UiKit.C_ACCENT_PALE, e * 0.7)
			border = UiKit.C_ACCENT_PALE_2.lerp(UiKit.C_ORANGE, e)
			border_w = 1.5 + 0.5 * e

	if disabled:
		bg = Color("#E8E1D7")
		fg = UiKit.C_MUTED

	# 静态底部暗唇线制造轻微立体厚度，按压时内层下移 2px
	if variant == "primary":
		draw_rect(Rect2(0, 3, w, h - 3), UiKit.C_ORANGE_DARK)
		draw_rect(Rect2(0, p * 3.0, w, h - 4.0 - p * 3.0), bg)
		draw_rect(Rect2(0, p * 3.0, w, h - 4.0 - p * 3.0), border, false, 2.0)
	else:
		draw_rect(Rect2(0, p * 2.0, w, h - p * 2.0), bg)
		draw_rect(Rect2(0, p * 2.0, w, h - p * 2.0), border, false, border_w)

	var off := Vector2(0, p * 2.5)
	var font_b := UiKit.bold_font()
	var fsz := font_size

	# 左侧小方标：悬停时展开为短竖条（只改内部绘制，不动按钮外框）
	if variant != "quiet":
		var marker_w := lerpf(6.0, 4.0, e)
		var marker_h := lerpf(6.0, float(fsz) + 2.0, e)
		var mc := Vector2(20.0, h * 0.5) + off
		var mcol := UiKit.C_ORANGE_DARK if variant == "primary" else (UiKit.C_ORANGE if e > 0.05 or variant == "accent" else UiKit.C_ACCENT_PALE_2)
		draw_rect(Rect2(mc.x - marker_w * 0.5, mc.y - marker_h * 0.5, marker_w, marker_h), mcol)

	# 右侧 tag 与提醒方点：先算右端位置，再限制主文案最大宽度，彻底杜绝文字重叠
	var dot_x := w - 22.0
	if show_dot:
		draw_rect(Rect2(dot_x, h * 0.5 - 5.0 + off.y, 10, 10), UiKit.C_YELLOW)
		draw_rect(Rect2(dot_x, h * 0.5 - 5.0 + off.y, 10, 10), UiKit.C_YELLOW_DARK, false, 1.0)

	var right_limit := (dot_x - 8.0) if show_dot else (w - 14.0)
	if tag_text != "":
		var tfsz := 12 if variant != "primary" else 13
		var tw := font_b.get_string_size(tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz).x
		var tcol := Color(fg.r, fg.g, fg.b, 0.76) if variant == "primary" else UiKit.C_ORANGE_DARK
		draw_string(font_b, Vector2(right_limit - tw, h * 0.5 + tfsz * 0.36 + off.y), tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz, tcol)
		right_limit -= tw + 12.0

	# 主文案左对齐
	var left_x := 34.0
	var max_w := maxf(28.0, right_limit - left_x)
	var use_fsz := fsz
	var tw0 := font_b.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, use_fsz).x
	if tw0 > max_w:
		use_fsz = maxi(13, int(floor(float(use_fsz) * max_w / maxf(1.0, tw0))))
	var baseline := h * 0.5 + float(use_fsz) * 0.35 + off.y
	draw_string(font_b, Vector2(left_x, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, use_fsz, fg)

	# 键盘焦点：四角细方括号（精密仪器感）
	if has_focus():
		var fc := UiKit.C_ORANGE_DARK if variant == "primary" else UiKit.C_SLATE
		var L := 9.0
		for s in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
			var cx := -3.0 if s.x == 0 else w + 3.0
			var cy := -3.0 if s.y == 0 else h + 3.0
			var dxs := L if s.x == 0 else -L
			var dys := L if s.y == 0 else -L
			draw_rect(Rect2(minf(cx, cx + dxs), cy - 1, absf(dxs), 2), fc)
			draw_rect(Rect2(cx - 1, minf(cy, cy + dys), 2, absf(dys)), fc)
