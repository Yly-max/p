extends Node2D
## 触屏按键 v3.0：半透明玻璃圆角方块 + 粗圆角箭头，按下时整体缩放 0.94，无文字。

const UiKit = preload("res://scripts/ui/UiKit.gd")

var label_text := ""
var icon_kind := "up"
var primary := false
var button_size := Vector2(92, 92)
var pressed_state := false


func configure(text: String, is_primary: bool, size_px: Vector2) -> void:
	label_text = text
	primary = is_primary
	button_size = size_px
	if text in ["左", "◀", "←"]:
		icon_kind = "left"
	elif text in ["右", "▶", "→"]:
		icon_kind = "right"
	else:
		icon_kind = "up"
	queue_redraw()


func set_pressed_state(value: bool) -> void:
	if pressed_state == value:
		return
	pressed_state = value
	queue_redraw()


func _box(rect: Rect2, radius: float, fill: Color, border: Color, shadow: int, shadow_col: Color, shadow_off: Vector2) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(int(radius))
	sb.shadow_size = shadow
	sb.shadow_color = shadow_col
	sb.shadow_offset = shadow_off
	draw_style_box(sb, rect)


func _stroke(x0: float, y0: float, x1: float, y1: float, col: Color) -> void:
	var steps := int(maxf(absf(x1 - x0), absf(y1 - y0)) / 2.0) + 1
	for i in range(steps):
		var t := float(i) / maxf(1.0, float(steps - 1))
		var px := int(round(lerpf(x0, x1, t)))
		var py := int(round(lerpf(y0, y1, t)))
		draw_rect(Rect2(px - 2, py - 2, 5, 5), col)


func _draw() -> void:
	var half := button_size * 0.5
	var accent: Color = UiKit.C_ORANGE
	var zoom := 0.94 if pressed_state else 1.0
	draw_set_transform(Vector2(0, 3 if pressed_state else 0), 0.0, Vector2(zoom, zoom))

	var rect := Rect2(-half.x, -half.y, button_size.x, button_size.y)
	if primary:
		var fill := accent.lightened(0.08) if pressed_state else accent
		_box(rect, 24.0, Color(fill.r, fill.g, fill.b, 0.95), Color(1, 1, 1, 0.55), 10, Color(0, 0, 0, 0.22), Vector2(0, 4))
	else:
		var a := 0.30 if pressed_state else 0.16
		var b := 0.62 if pressed_state else 0.38
		_box(rect, 22.0, Color(1, 1, 1, a), Color(1, 1, 1, b), 8, Color(0, 0, 0, 0.18), Vector2(0, 3))

	var col: Color = UiKit.C_ACCENT_FG if primary else Color(1, 1, 1, 0.95)
	match icon_kind:
		"left":
			_stroke(9, -14, -7, 0, col)
			_stroke(9, 14, -7, 0, col)
		"right":
			_stroke(-9, -14, 7, 0, col)
			_stroke(-9, 14, 7, 0, col)
		_:
			_stroke(-14, 9, 0, -11, col)
			_stroke(14, 9, 0, -11, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
