extends RefCounted
## 矩形几何风格的 UI 工具：统一调色板、字体、按钮与面板样式。
## 主题强调色（C_ORANGE 系列、C_BG、C_CREAM 等）会随当前角色颜色动态变化。

const ThemePalette = preload("res://scripts/data/ThemePalette.gd")
const LucianMotion = preload("res://scripts/ui/LucianMotion.gd")

## Lucian UX/UI Prompt #002 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#002
## Lucian UX/UI Prompt #372 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#372
## Lucian UX/UI Prompt #435 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#435

static var C_BG := Color("#FFF3E0")
static var C_CREAM := Color("#FFF5E8")
static var C_ORANGE := Color("#FF8A1F")
static var C_ORANGE_HOVER := Color("#FF9D45")
static var C_ORANGE_PRESSED := Color("#E67610")
static var C_ORANGE_DARK := Color("#8F4F04")
static var C_ORANGE_LIGHT := Color("#FFC46B")
static var C_ACCENT_PALE := Color("#FBE5C8")
static var C_ACCENT_PALE_2 := Color("#F6D7B0")
static var C_ACCENT_FG := Color("#2A1A12")
const C_SLATE := Color("#2D3A4B")
const C_SLATE_LIGHT := Color("#4C6078")
const C_SLATE_DARK := Color("#1E2836")
const C_TEXT := Color("#2A1A12")
const C_TEXT_LIGHT := Color("#FFF3E0")
const C_MUTED := Color("#7D7368")
const C_RED := Color("#E63946")
const C_RED_DARK := Color("#8D1B26")
const C_YELLOW := Color("#FFD23F")
const C_YELLOW_DARK := Color("#B8860B")
const C_YELLOW_LIGHT := Color("#FFF1A8")
const C_TEAL := Color("#2EC4B6")
const C_TEAL_DARK := Color("#1B7F76")
const C_TEAL_LIGHT := Color("#8FE3DB")

static var _theme: Theme
static var _bold_font: SystemFont
static var _regular_font: SystemFont


static func apply_accent(body: Color) -> void:
	var p: Dictionary = ThemePalette.from_body(body)
	C_BG = p["bg"]
	C_CREAM = p["cream"]
	C_ORANGE = p["body"]
	C_ORANGE_HOVER = p["hover"]
	C_ORANGE_PRESSED = p["pressed"]
	C_ORANGE_DARK = p["dark"]
	C_ORANGE_LIGHT = p["light"]
	C_ACCENT_PALE = p["pale"]
	C_ACCENT_PALE_2 = p["pale2"]
	C_ACCENT_FG = p["fg"]


static func _make_font(weight: int) -> SystemFont:
	var f := SystemFont.new()
	f.font_names = PackedStringArray([
		"Microsoft YaHei UI",
		"Microsoft YaHei",
		"Noto Sans SC",
		"PingFang SC",
		"Hiragino Sans GB",
		"SimHei",
		"Arial",
	])
	f.font_weight = weight
	return f


static func regular_font() -> Font:
	if _regular_font == null:
		_regular_font = _make_font(400)
	return _regular_font


static func bold_font() -> Font:
	if _bold_font == null:
		_bold_font = _make_font(700)
	return _bold_font


static func make_theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = regular_font()
	t.default_font_size = 20
	_theme = t
	return _theme


static func make_label(text: String, size: int = 20, color: Color = C_TEXT, bold: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if bold:
		l.add_theme_font_override("font", bold_font())
	else:
		l.add_theme_font_override("font", regular_font())
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func make_style_box(bg: Color, border: Color, border_width: int = 2, margin_h: float = 22.0, margin_v: float = 12.0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = border_width
	sb.border_width_right = border_width
	sb.border_width_top = border_width
	sb.border_width_bottom = border_width
	sb.content_margin_left = margin_h
	sb.content_margin_right = margin_h
	sb.content_margin_top = margin_v
	sb.content_margin_bottom = margin_v
	sb.corner_radius_top_left = 0
	sb.corner_radius_top_right = 0
	sb.corner_radius_bottom_left = 0
	sb.corner_radius_bottom_right = 0
	sb.shadow_size = 0
	return sb


static func make_button(text: String, primary: bool = false, min_width: float = 300.0, height: float = 58.0, font_size: int = 22) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_width, height)
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", bold_font())
	b.add_theme_font_size_override("font_size", font_size)

	var normal: StyleBoxFlat
	var hover: StyleBoxFlat
	var pressed: StyleBoxFlat
	var focus: StyleBoxFlat
	var disabled: StyleBoxFlat
	var fg: Color
	var fg_hover: Color
	var fg_pressed: Color
	var fg_disabled := Color("#8F8578")

	if primary:
		normal = make_style_box(C_ORANGE, C_ORANGE_DARK, 2, 24.0, 12.0)
		hover = make_style_box(C_ORANGE_HOVER, C_ORANGE_DARK, 2, 24.0, 12.0)
		pressed = make_style_box(C_ORANGE_PRESSED, C_ORANGE_DARK, 2, 24.0, 12.0)
		focus = make_style_box(Color(0, 0, 0, 0), C_CREAM, 3, 24.0, 12.0)
		disabled = make_style_box(Color("#D9CFC2"), Color("#B8AC9C"), 2, 24.0, 12.0)
		fg = C_TEXT
		fg_hover = C_TEXT
		fg_pressed = C_TEXT
	else:
		normal = make_style_box(C_SLATE, C_SLATE_LIGHT, 2, 24.0, 12.0)
		hover = make_style_box(Color("#3A4C63"), C_TEAL, 2, 24.0, 12.0)
		pressed = make_style_box(Color("#222D3C"), C_TEAL, 2, 24.0, 12.0)
		focus = make_style_box(Color(0, 0, 0, 0), C_ORANGE, 3, 24.0, 12.0)
		disabled = make_style_box(Color("#3B3F46"), Color("#555B64"), 2, 24.0, 12.0)
		fg = C_TEXT_LIGHT
		fg_hover = C_TEXT_LIGHT
		fg_pressed = C_TEXT_LIGHT
		fg_disabled = Color("#8B8F96")

	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", focus)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg_hover)
	b.add_theme_color_override("font_pressed_color", fg_pressed)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_color_override("font_disabled_color", fg_disabled)
	LucianMotion.attach_button_motion(b, primary)
	return b


static func make_panel_style(bg: Color, border: Color, border_width: int = 2, margin: float = 28.0) -> StyleBoxFlat:
	return make_style_box(bg, border, border_width, margin, margin)


static func make_panel(bg: Color, border: Color, border_width: int = 2, margin: float = 28.0) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", make_panel_style(bg, border, border_width, margin))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


static func make_rect(color: Color, min_size: Vector2) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.custom_minimum_size = min_size
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func make_spacer(min_size: Vector2 = Vector2.ZERO) -> Control:
	var c := Control.new()
	c.custom_minimum_size = min_size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func full_rect(node: Control) -> void:
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
