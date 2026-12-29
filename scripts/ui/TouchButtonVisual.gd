extends Node2D
## 触屏按键的矩形视觉：半透明深色/橙色方块 + 纯几何箭头图标（左/右/上），不写「左」「右」「跳」文字。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuIcons = preload("res://scripts/ui/MenuIcons.gd")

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


func _draw() -> void:
	var half := button_size * 0.5
	var offset := Vector2(0.0, 3.0 if pressed_state else 0.0)
	draw_set_transform(offset, 0.0, Vector2.ONE)

	var bg: Color
	var border: Color
	var fg: Color
	if primary:
		var acc := UiKit.C_ORANGE_PRESSED if pressed_state else UiKit.C_ORANGE
		bg = Color(acc.r, acc.g, acc.b, 0.92 if pressed_state else 0.86)
		border = UiKit.C_ORANGE_DARK
		fg = UiKit.C_ACCENT_FG
	else:
		bg = Color(0.22, 0.30, 0.40, 0.86) if pressed_state else Color(0.13, 0.19, 0.26, 0.74)
		border = UiKit.C_TEAL if pressed_state else Color(0.60, 0.72, 0.80, 0.55)
		fg = UiKit.C_TEXT_LIGHT

	draw_rect(Rect2(-half.x, -half.y + 5.0, button_size.x, button_size.y), Color(0.05, 0.08, 0.12, 0.22))
	draw_rect(Rect2(-half, button_size), bg)
	draw_rect(Rect2(-half.x, -half.y, button_size.x, button_size.y), border, false, 2.0)
	draw_rect(Rect2(-half.x + 3.0, -half.y + 3.0, button_size.x - 6.0, 3.0), Color(1, 1, 1, 0.14))

	var isz := 46.0 if primary else 44.0
	MenuIcons.draw_icon(self, icon_kind, Vector2.ZERO, isz, fg)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
