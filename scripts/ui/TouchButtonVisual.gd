extends Node2D
## 触屏按键的矩形视觉：半透明深色/橙色块 + 3px 边框 + 大号中文标签，按下时下沉并缩小。

const UiKit = preload("res://scripts/ui/UiKit.gd")

var label_text := ""
var primary := false
var button_size := Vector2(92, 92)
var pressed_state := false


func configure(text: String, is_primary: bool, size_px: Vector2) -> void:
	label_text = text
	primary = is_primary
	button_size = size_px
	queue_redraw()


func set_pressed_state(value: bool) -> void:
	if pressed_state == value:
		return
	pressed_state = value
	queue_redraw()


func _draw() -> void:
	var half := button_size * 0.5
	var offset := Vector2(0.0, 3.0 if pressed_state else 0.0)
	var zoom := 0.96 if pressed_state else 1.0
	draw_set_transform(offset, 0.0, Vector2(zoom, zoom))

	var bg: Color
	var border: Color
	var fg: Color
	var top_highlight: Color
	if primary:
		var acc := UiKit.C_ORANGE_PRESSED if pressed_state else UiKit.C_ORANGE
		bg = Color(acc.r, acc.g, acc.b, 0.92 if pressed_state else 0.88)
		border = UiKit.C_ORANGE_DARK
		fg = UiKit.C_ACCENT_FG
		var hl := UiKit.C_ORANGE_LIGHT
		top_highlight = Color(hl.r, hl.g, hl.b, 0.35 if pressed_state else 0.9)
	else:
		bg = Color("#3A4C63") if pressed_state else Color(0.176, 0.227, 0.294, 0.78)
		border = UiKit.C_TEAL if pressed_state else Color(0.48, 0.62, 0.72, 0.9)
		fg = UiKit.C_TEXT_LIGHT
		top_highlight = Color(0.72, 0.84, 0.92, 0.22 if pressed_state else 0.38)

	# 底部投影
	draw_rect(Rect2(-half.x, -half.y + 5.0, button_size.x, button_size.y), Color(0.05, 0.08, 0.12, 0.22))
	# 主体
	draw_rect(Rect2(-half, button_size), bg)
	# 顶部内侧高光
	draw_rect(Rect2(-half.x + 3.0, -half.y + 3.0, button_size.x - 6.0, 3.0), top_highlight)
	# 3px 边框
	draw_rect(Rect2(-half.x, -half.y, button_size.x, 3.0), border)
	draw_rect(Rect2(-half.x, half.y - 3.0, button_size.x, 3.0), border)
	draw_rect(Rect2(-half.x, -half.y, 3.0, button_size.y), border)
	draw_rect(Rect2(half.x - 3.0, -half.y, 3.0, button_size.y), border)

	# 居中文字
	var font_size := 34 if label_text.length() <= 1 else 26
	var font := UiKit.bold_font()
	var baseline := font_size * 0.36
	draw_string(font, Vector2(-half.x, baseline), label_text, HORIZONTAL_ALIGNMENT_CENTER, button_size.x, font_size, fg)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
