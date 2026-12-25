extends Button
## HUD 右上角的暂停按钮：深色方形面板 + 两条矩形暂停条，鼠标与触屏均可点击。
## 图标使用两个 ColorRect 子节点，保证绘制在按钮样式之上。

const UiKit = preload("res://scripts/ui/UiKit.gd")

const PANEL_BG := Color(0.176, 0.227, 0.294, 0.94)

var _bar_left: ColorRect
var _bar_right: ColorRect


func _ready() -> void:
	custom_minimum_size = Vector2(50, 50)
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tooltip_text = I18n.t("pause_tooltip")
	add_theme_stylebox_override("normal", UiKit.make_style_box(PANEL_BG, UiKit.C_SLATE_LIGHT, 2, 0.0, 0.0))
	add_theme_stylebox_override("hover", UiKit.make_style_box(Color("#3A4C63"), UiKit.C_TEAL, 2, 0.0, 0.0))
	add_theme_stylebox_override("pressed", UiKit.make_style_box(Color("#222D3C"), UiKit.C_TEAL, 2, 0.0, 0.0))

	_bar_left = _make_bar(-12.0, -5.0)
	_bar_right = _make_bar(1.0, 8.0)

	mouse_entered.connect(_update_bar_color)
	mouse_exited.connect(_update_bar_color)
	button_down.connect(_update_bar_color)
	button_up.connect(_update_bar_color)
	_update_bar_color()


func _make_bar(offset_left: float, offset_right: float) -> ColorRect:
	var bar := ColorRect.new()
	bar.color = UiKit.C_TEXT_LIGHT
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	bar.anchor_left = 0.5
	bar.anchor_top = 0.5
	bar.anchor_right = 0.5
	bar.anchor_bottom = 0.5
	bar.offset_left = offset_left
	bar.offset_top = -10.0
	bar.offset_right = offset_right
	bar.offset_bottom = 10.0
	return bar


func _update_bar_color() -> void:
	var col := UiKit.C_ORANGE_LIGHT if (is_hovered() or button_pressed) else UiKit.C_TEXT_LIGHT
	if _bar_left != null:
		_bar_left.color = col
	if _bar_right != null:
		_bar_right.color = col
