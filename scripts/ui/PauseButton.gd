extends Button
## HUD 右上角的暂停按钮：半透明深墨小方片 + 两条奶白暂停条，无文字。

const UiKit = preload("res://scripts/ui/UiKit.gd")

var _bar_left: ColorRect
var _bar_right: ColorRect


func _ready() -> void:
	custom_minimum_size = Vector2(48, 48)
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tooltip_text = I18n.t("pause_tooltip")
	add_theme_stylebox_override("normal", _box(Color(0.11, 0.16, 0.22, 0.88)))
	add_theme_stylebox_override("hover", _box(Color(0.18, 0.26, 0.35, 0.94)))
	add_theme_stylebox_override("pressed", _box(Color(0.09, 0.14, 0.20, 0.96)))

	_bar_left = _make_bar(-11.0, -4.0)
	_bar_right = _make_bar(4.0, 11.0)

	mouse_entered.connect(_update_bar_color)
	mouse_exited.connect(_update_bar_color)
	button_down.connect(_update_bar_color)
	button_up.connect(_update_bar_color)
	_update_bar_color()


func _box(bg: Color) -> StyleBoxFlat:
	var sb := UiKit.make_style_box(bg, Color("#141D28"), 0, 0.0, 0.0)
	sb.border_width_bottom = 3
	return sb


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
	bar.offset_top = -9.0
	bar.offset_right = offset_right
	bar.offset_bottom = 9.0
	return bar


func _update_bar_color() -> void:
	var col := UiKit.C_ORANGE_LIGHT if (is_hovered() or button_pressed) else UiKit.C_TEXT_LIGHT
	if _bar_left != null:
		_bar_left.color = col
	if _bar_right != null:
		_bar_right.color = col
