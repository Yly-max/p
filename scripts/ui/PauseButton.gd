extends Button
## HUD 右上角的暂停键：透明底 + 悬停白色玻璃圆角底，两道墨色竖线，带 Lucian scale 按下反馈。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const LucianMotion = preload("res://scripts/ui/LucianMotion.gd")

var _bar_left: ColorRect
var _bar_right: ColorRect


func _ready() -> void:
	custom_minimum_size = Vector2(46, 46)
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tooltip_text = I18n.t("pause_tooltip")
	var blank := StyleBoxFlat.new()
	blank.bg_color = Color(0, 0, 0, 0)
	var glass := StyleBoxFlat.new()
	glass.bg_color = Color(1, 1, 1, 0.72)
	glass.border_color = Color(0.06, 0.09, 0.16, 0.10)
	glass.set_border_width_all(1)
	glass.set_corner_radius_all(14)
	glass.shadow_size = 6
	glass.shadow_color = Color(0.04, 0.07, 0.13, 0.12)
	glass.shadow_offset = Vector2(0, 2)
	add_theme_stylebox_override("normal", blank)
	add_theme_stylebox_override("hover", glass)
	add_theme_stylebox_override("pressed", glass)

	_bar_left = _make_bar(-6.0, -3.0)
	_bar_right = _make_bar(3.0, 6.0)
	mouse_entered.connect(_update_bar_color)
	mouse_exited.connect(_update_bar_color)
	button_down.connect(_update_bar_color)
	button_up.connect(_update_bar_color)
	_update_bar_color()
	LucianMotion.attach_button_motion(self)


func _make_bar(offset_left: float, offset_right: float) -> ColorRect:
	var bar := ColorRect.new()
	bar.color = UiKit.C_SLATE_DARK
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	bar.anchor_left = 0.5
	bar.anchor_top = 0.5
	bar.anchor_right = 0.5
	bar.anchor_bottom = 0.5
	bar.offset_left = offset_left
	bar.offset_top = -8.0
	bar.offset_right = offset_right
	bar.offset_bottom = 8.0
	return bar


func _update_bar_color() -> void:
	var col := UiKit.C_ORANGE if (is_hovered() or button_pressed) else UiKit.C_SLATE_DARK
	if _bar_left != null:
		_bar_left.color = col
	if _bar_right != null:
		_bar_right.color = col
