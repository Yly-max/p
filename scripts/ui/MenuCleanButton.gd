extends Button
## 主菜单几何按键砖 v2.4：外框固定不动，仅内部图标/色块/键面做 120–160ms 微反馈。
## 支持两种布局：content_mode="row"（左图标+文字+右侧铭牌）与 "tile"（上图标+下短签的方形按键砖）。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")
const MenuIcons = preload("res://scripts/ui/MenuIcons.gd")

# primary = 主操作橙色实心；normal = 奶油按键砖；accent = 签到暖底砖；quiet = 低存在小条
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

	if content_mode == "tile":
		_draw_tile(w, h, e, p, font_b)
	else:
		_draw_row(w, h, e, p, font_b)

	if has_focus():
		var fc := UiKit.C_ORANGE_DARK if variant != "primary" else UiKit.C_SLATE
		var L := 10.0
		for s in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
			var cx := -3.0 if s.x == 0 else w + 3.0
			var cy := -3.0 if s.y == 0 else h + 3.0
			var dxs := L if s.x == 0 else -L
			var dys := L if s.y == 0 else -L
			draw_rect(Rect2(minf(cx, cx + dxs), cy - 1.5, absf(dxs), 3), fc)
			draw_rect(Rect2(cx - 1.5, minf(cy, cy + dys), 3, absf(dys)), fc)


func _draw_tile(w: float, h: float, e: float, p: float, font_b: Font) -> void:
	var bg := UiKit.C_CREAM.lerp(UiKit.C_ACCENT_PALE, e * 0.75)
	var border := UiKit.C_ACCENT_PALE_2.lerp(UiKit.C_ORANGE, maxf(e, 0.25 if variant == "accent" else 0.0))
	var lip := UiKit.C_ACCENT_PALE_2.lerp(UiKit.C_ORANGE, e * 0.85)
	if variant == "accent":
		bg = UiKit.C_ACCENT_PALE.lerp(UiKit.C_ACCENT_PALE_2, e * 0.65)
		lip = UiKit.C_ORANGE.lerp(UiKit.C_ORANGE_DARK, e * 0.5)
	if disabled:
		bg = Color("#EFE8DC")
		lip = Color("#D8CFC2")

	var off_y := p * 2.5
	# 固定底部厚唇 + 内层键面
	draw_rect(Rect2(0, h - 5.0, w, 5.0), lip)
	draw_rect(Rect2(0, off_y, w, h - 5.0 - off_y), bg)
	draw_rect(Rect2(0, off_y, w, h - 5.0 - off_y), border, false, 1.5 + e * 0.8)

	# 左上角短刻度：悬停伸长（纯内部变化）
	draw_rect(Rect2(10, off_y + 10, lerpf(10.0, 20.0, e), 3), UiKit.C_ORANGE if (e > 0.05 or variant == "accent") else UiKit.C_ACCENT_PALE_2)

	# 右上提醒黄点 / 左上模式几何小标（无文字）
	if show_dot:
		draw_rect(Rect2(w - 25.0, off_y + 12.0, 11, 11), UiKit.C_YELLOW_DARK)
		draw_rect(Rect2(w - 23.0, off_y + 14.0, 7, 7), UiKit.C_YELLOW)
	if mini_badge == "mirror":
		MenuIcons.draw_icon(self, "mirror", Vector2(24.0, off_y + 18.0), 14.0, UiKit.C_ORANGE_DARK)
	elif mini_badge == "classic":
		draw_rect(Rect2(19.0, off_y + 13.0, 10, 10), UiKit.C_ACCENT_PALE_2, false, 2.0)

	# 中央图标：悬停时背后浮出浅暖方片，图标颜色转主题深橙
	var ic := Vector2(w * 0.5, h * 0.37 + off_y - e * 1.5)
	var plate_a := 0.85 * e
	draw_rect(Rect2(ic.x - 26.0, ic.y - 26.0, 52.0, 52.0), Color(UiKit.C_ACCENT_PALE.r, UiKit.C_ACCENT_PALE.g, UiKit.C_ACCENT_PALE.b, plate_a))
	var icon_col := UiKit.C_SLATE.lerp(UiKit.C_ORANGE_DARK, maxf(e, 0.45 if variant == "accent" else 0.0))
	MenuIcons.draw_icon(self, icon_kind, ic, 40.0, icon_col, UiKit.C_ORANGE)

	# 下方 2 字短签（居中单行）
	var fg := UiKit.C_SLATE if not disabled else UiKit.C_MUTED
	var fsz := font_size
	var max_w := w - 20.0
	var tw := font_b.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
	if tw > max_w:
		fsz = maxi(12, int(floor(float(fsz) * max_w / maxf(1.0, tw))))
	var by := h - 17.0 + off_y + p * 0.0
	draw_string(font_b, Vector2(0, by), text, HORIZONTAL_ALIGNMENT_CENTER, w, fsz, fg)


func _draw_row(w: float, h: float, e: float, p: float, font_b: Font) -> void:
	var bg := UiKit.C_CREAM
	var border := UiKit.C_ACCENT_PALE_2
	var fg := UiKit.C_SLATE
	var lip_h := 3.0

	if variant == "primary":
		bg = UiKit.C_ORANGE.lerp(UiKit.C_ORANGE_HOVER, e)
		border = UiKit.C_ORANGE_DARK
		lip_h = 5.0
	elif variant == "accent":
		bg = UiKit.C_ACCENT_PALE.lerp(UiKit.C_ACCENT_PALE_2, e * 0.6)
		border = UiKit.C_ORANGE
	elif variant == "quiet":
		bg = Color(UiKit.C_CREAM.r, UiKit.C_CREAM.g, UiKit.C_CREAM.b, 0.65 + 0.3 * e)
		border = UiKit.C_ACCENT_PALE_2.lerp(UiKit.C_ORANGE, e * 0.6)
		fg = UiKit.C_MUTED.lerp(UiKit.C_SLATE, e)
		lip_h = 0.0
	else:
		bg = UiKit.C_CREAM.lerp(UiKit.C_ACCENT_PALE, e * 0.7)
		border = UiKit.C_ACCENT_PALE_2.lerp(UiKit.C_ORANGE, e)

	if disabled:
		bg = Color("#E8E1D7")
		fg = UiKit.C_MUTED

	if variant == "primary":
		draw_rect(Rect2(0, h - lip_h, w, lip_h), UiKit.C_ORANGE_DARK)
		draw_rect(Rect2(0, p * 2.5, w, h - lip_h - p * 2.5), bg)
		draw_rect(Rect2(0, p * 2.5, w, h - lip_h - p * 2.5), border, false, 2.0)
	elif lip_h > 0.0:
		draw_rect(Rect2(0, h - lip_h, w, lip_h), UiKit.C_ACCENT_PALE_2)
		draw_rect(Rect2(0, p * 2.0, w, h - lip_h - p * 2.0), bg)
		draw_rect(Rect2(0, p * 2.0, w, h - lip_h - p * 2.0), border, false, 1.5 + e * 0.5)
	else:
		draw_rect(Rect2(0, p * 1.5, w, h - p * 1.5), bg)
		draw_rect(Rect2(0, p * 1.5, w, h - p * 1.5), border, false, 1.5)

	var off_y := p * 2.5
	var left_x := 24.0
	var right_limit := w - 18.0
	var face_h := h - lip_h

	# 右侧关卡铭牌（深墨方块铭牌，零多余文字）
	if tag_text != "" and variant == "primary":
		var tfsz := 24
		var tw := font_b.get_string_size(tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, tfsz).x
		var pw := maxf(104.0, tw + 32.0)
		var ph := face_h - 26.0
		var px := w - pw - 14.0
		var py := off_y + (face_h - ph) * 0.5 - 1.0
		draw_rect(Rect2(px, py, pw, ph), UiKit.C_SLATE_DARK.lerp(UiKit.C_SLATE, e * 0.5))
		draw_rect(Rect2(px, py, pw, 2.0), UiKit.C_ORANGE_LIGHT)
		draw_string(font_b, Vector2(px, py + ph * 0.5 + tfsz * 0.35), tag_text, HORIZONTAL_ALIGNMENT_CENTER, pw, tfsz, UiKit.C_TEXT_LIGHT)
		right_limit = px - 16.0
	elif tag_text != "":
		var tw2 := font_b.get_string_size(tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		draw_string(font_b, Vector2(right_limit - tw2, h * 0.5 + 5 + off_y), tag_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiKit.C_ORANGE_DARK)
		right_limit -= tw2 + 12.0

	if show_dot:
		draw_rect(Rect2(right_limit - 14.0, h * 0.5 - 5.0 + off_y, 10, 10), UiKit.C_YELLOW)
		right_limit -= 24.0

	# 左侧图标：primary 放在深色/深橙方块内槽，其他直接绘制
	if icon_kind != "":
		if variant == "primary":
			var box := face_h - 26.0
			var bx := 14.0
			var by := off_y + (face_h - box) * 0.5 - 1.0
			draw_rect(Rect2(bx, by, box, box), UiKit.C_ORANGE_PRESSED)
			MenuIcons.draw_icon(self, icon_kind, Vector2(bx + box * 0.5 + e * 3.0, by + box * 0.5), box * 0.66, UiKit.C_ACCENT_FG)
			left_x = bx + box + 18.0
		else:
			MenuIcons.draw_icon(self, icon_kind, Vector2(26.0, h * 0.5 + off_y), minf(22.0, h * 0.5), UiKit.C_ORANGE_DARK if e > 0.05 else UiKit.C_SLATE_LIGHT)
			left_x = 46.0

	var use_fsz := font_size
	var max_w := maxf(24.0, right_limit - left_x)
	var tw0 := font_b.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, use_fsz).x
	if tw0 > max_w:
		use_fsz = maxi(12, int(floor(float(use_fsz) * max_w / maxf(1.0, tw0))))
	draw_string(font_b, Vector2(left_x, h * 0.5 + float(use_fsz) * 0.35 + off_y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, use_fsz, fg)
