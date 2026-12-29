extends Node2D
## 触屏按键 v2.5：极细墨线方框 + 两笔细箭头，无厚底、无投影、无文字。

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


func _stroke(x0: float, y0: float, x1: float, y1: float, col: Color) -> void:
	var steps := int(maxf(absf(x1 - x0), absf(y1 - y0)) / 2.0) + 1
	for i in range(steps):
		var t := float(i) / maxf(1.0, float(steps - 1))
		var px := int(round(lerpf(x0, x1, t)))
		var py := int(round(lerpf(y0, y1, t)))
		draw_rect(Rect2(px - 1, py - 1, 3, 3), col)


func _draw() -> void:
	var half := button_size * 0.5
	var ink := UiKit.C_SLATE_DARK
	var accent := UiKit.C_ORANGE
	var frame := Color(ink.r, ink.g, ink.b, 0.85 if pressed_state else 0.38)
	if primary:
		frame = Color(accent.r, accent.g, accent.b, 0.9 if pressed_state else 0.55)
	draw_rect(Rect2(-half.x, -half.y, button_size.x, button_size.y), Color(UiKit.C_CREAM.r, UiKit.C_CREAM.g, UiKit.C_CREAM.b, 0.24))
	draw_rect(Rect2(-half.x, -half.y, button_size.x, button_size.y), frame, false, 1.0)

	var col := accent if (primary or pressed_state) else ink
	match icon_kind:
		"left":
			_stroke(8, -14, -8, 0, col)
			_stroke(8, 14, -8, 0, col)
		"right":
			_stroke(-8, -14, 8, 0, col)
			_stroke(-8, 14, 8, 0, col)
		_:
			_stroke(-14, 8, 0, -12, col)
			_stroke(14, 8, 0, -12, col)
