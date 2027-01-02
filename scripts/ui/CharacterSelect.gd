extends Control
## 角色选择：8 位预设角色 + 自由自定义颜色（色相 / 饱和度 / 明度 + 推荐色）。
## 造型固定为原版 5 矩形方块，只改变配色；主角颜色与界面、关卡背景主题色实时联动并自动保存。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const Characters = preload("res://scripts/data/CharacterCatalog.gd")
const ThemePalette = preload("res://scripts/data/ThemePalette.gd")
const LucianMotion = preload("res://scripts/ui/LucianMotion.gd")
const BackdropScript = preload("res://scripts/ui/MenuBackdrop.gd")
const HeroPreview = preload("res://scripts/ui/HeroPreview.gd")
const ColorBar = preload("res://scripts/ui/ColorBar.gd")

const CARD_SIZE := Vector2(138, 96)
const PREVIEW_W := 528.0

var _backdrop: Control
var _content: Control
var _apply_timer: Timer
var _hero: Control
var _name_label: Label
var _tag_label: Label
var _chip: ColorRect
var _hex_label: Label
var _custom_badge: PanelContainer
var _bars: Dictionary = {}
var _sliders: Dictionary = {}
var _value_labels: Dictionary = {}
var _back_button: Button
var _working := Color("#FF8A1F")
var _syncing := false


func _ready() -> void:
	theme = UiKit.make_theme()
	_build_backdrop()
	_apply_timer = Timer.new()
	_apply_timer.one_shot = true
	_apply_timer.wait_time = 0.28
	add_child(_apply_timer)
	_apply_timer.timeout.connect(_commit_working_color)
	_working = GameManager.active_color()
	_rebuild()


func _build_backdrop() -> void:
	_backdrop = BackdropScript.new()
	_backdrop.set("show_hero", false)
	_backdrop.set("animate_hero", false)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_backdrop)
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _rebuild() -> void:
	GameManager.apply_character_theme()
	_working = GameManager.active_color()
	if _backdrop != null:
		_backdrop.queue_redraw()
	if _content != null:
		remove_child(_content)
		_content.queue_free()
	_content = Control.new()
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_content)
	_bars.clear()
	_sliders.clear()
	_value_labels.clear()
	_build_header()
	_build_left()
	_build_preview()
	if _back_button != null:
		call_deferred("_grab_focus_safe")


# ---------------------------------------------------------------------------
# 顶部标题
# ---------------------------------------------------------------------------
func _build_header() -> void:
	var header := MarginContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_theme_constant_override("margin_left", 64)
	header.add_theme_constant_override("margin_right", 64)
	header.add_theme_constant_override("margin_top", 20)
	_content.add_child(header)
	header.anchor_left = 0.0
	header.anchor_top = 0.0
	header.anchor_right = 1.0
	header.anchor_bottom = 0.0
	header.offset_bottom = 122.0

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(row)

	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", -2)
	title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(title_box)
	title_box.add_child(UiKit.make_label(I18n.t("char_eyebrow"), 15, UiKit.C_ORANGE_DARK, true))
	title_box.add_child(UiKit.make_label(I18n.t("char_title"), 42, UiKit.C_SLATE, true))
	title_box.add_child(UiKit.make_label(I18n.t("char_sub"), 16, UiKit.C_MUTED))

	var spacer := UiKit.make_spacer(Vector2(0, 0))
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	var right_box := VBoxContainer.new()
	right_box.add_theme_constant_override("separation", 8)
	right_box.alignment = BoxContainer.ALIGNMENT_CENTER
	right_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(right_box)

	var theme_panel := UiKit.make_panel(UiKit.C_SLATE, UiKit.C_SLATE_LIGHT, 2, 10.0)
	theme_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	right_box.add_child(theme_panel)
	var theme_row := HBoxContainer.new()
	theme_row.add_theme_constant_override("separation", 10)
	theme_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme_panel.add_child(theme_row)
	theme_row.add_child(UiKit.make_label(I18n.t("char_theme_note").substr(0, 0) + "主题色" if GameManager.language == "zh_CN" else "Theme", 15, Color("#B9C6D6"), true))
	var swatch := UiKit.make_rect(GameManager.active_color(), Vector2(18, 18))
	swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	theme_row.add_child(swatch)
	var hex := UiKit.make_label("#" + GameManager.active_color().to_html(false).to_upper(), 16, UiKit.C_ORANGE_LIGHT, true)
	theme_row.add_child(hex)

	_back_button = UiKit.make_button(I18n.t("char_back"), false, 190.0, 40.0, 17)
	_back_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_back_button.pressed.connect(_on_back_pressed)
	right_box.add_child(_back_button)


# ---------------------------------------------------------------------------
# 左侧：角色阵容 + 自定义颜色
# ---------------------------------------------------------------------------
func _build_left() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(box)
	box.position = Vector2(64, 120)
	box.size = Vector2(600, 580)

	box.add_child(UiKit.make_label(I18n.t("char_roster"), 15, UiKit.C_ORANGE_DARK, true))

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(grid)
	for c in Characters.CHARACTERS:
		grid.add_child(_make_char_card(c))

	box.add_child(UiKit.make_label(I18n.t("ci_reward_title") + "  ·  " + I18n.t("ci_reward_sub"), 12, UiKit.C_ORANGE_DARK, true))
	var rgrid := GridContainer.new()
	rgrid.columns = 4
	rgrid.add_theme_constant_override("h_separation", 12)
	rgrid.add_theme_constant_override("v_separation", 6)
	rgrid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(rgrid)
	for rc in Characters.reward_characters():
		rgrid.add_child(_make_reward_char_card(rc))

	box.add_child(UiKit.make_spacer(Vector2(0, 2)))
	box.add_child(_build_color_panel())


func _make_reward_char_card(rc: Dictionary) -> Button:
	var id := str(rc["id"])
	var unlocked: bool = GameManager.is_character_unlocked(id)
	var selected := id == GameManager.character_id
	var color: Color = rc["color"]
	var card := Button.new()
	card.custom_minimum_size = Vector2(138, 62)
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW
	card.disabled = not unlocked
	card.tooltip_text = I18n.t(str(rc["tag_key"]))

	if selected:
		card.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_ORANGE, UiKit.C_ORANGE_DARK, 2, 0.0, 0.0))
		card.add_theme_stylebox_override("disabled", UiKit.make_style_box(UiKit.C_ORANGE, UiKit.C_ORANGE_DARK, 2, 0.0, 0.0))
	else:
		var bg := UiKit.C_SLATE if unlocked else Color("#CFC5B6")
		var bd := UiKit.C_SLATE_LIGHT if unlocked else Color("#B7AC9C")
		card.add_theme_stylebox_override("normal", UiKit.make_style_box(bg, bd, 2, 0.0, 0.0))
		card.add_theme_stylebox_override("disabled", UiKit.make_style_box(bg, bd, 2, 0.0, 0.0))
	card.add_theme_stylebox_override("hover", UiKit.make_style_box(UiKit.C_SLATE_LIGHT if unlocked else Color("#CFC5B6"), UiKit.C_ORANGE, 2, 0.0, 0.0))
	card.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_ORANGE, 3, 0.0, 0.0))

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 6)
	hrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(hrow)
	hrow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hrow.offset_left = 6.0
	hrow.offset_right = -4.0

	var hero: Control = HeroPreview.new()
	hero.hero_size = 26.0
	hero.custom_minimum_size = Vector2(32, 52)
	hero.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var pal: Dictionary = ThemePalette.from_body(color)
	var body_c: Color = pal["body"] if unlocked else pal["body"].lerp(Color("#9E968A"), 0.55)
	hero.call("set_colors", body_c, pal["outline"], pal["highlight"])
	hrow.add_child(hero)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 1)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hrow.add_child(col)
	var ncol := UiKit.C_ACCENT_FG if selected else (UiKit.C_TEXT_LIGHT if unlocked else Color("#5C554C"))
	var ncol_fg: Color = ncol
	col.add_child(UiKit.make_label(I18n.t(str(rc["name_key"])), 11, ncol_fg, true))
	var sub_txt := I18n.t("ci_reward_using") if selected else (I18n.t("ci_reward_equip") if unlocked else I18n.t("ci_reward_locked") % int(rc["unlock_days"]))
	var sub_col := UiKit.C_ACCENT_FG if selected else (UiKit.C_ORANGE_LIGHT if unlocked else Color("#7D7368"))
	col.add_child(UiKit.make_label(sub_txt, 9, sub_col, true))

	if unlocked:
		card.pressed.connect(_on_char_pressed.bind(id))
	LucianMotion.attach_button_motion(card)
	return card


func _make_char_card(c: Dictionary) -> Button:
	var id := str(c["id"])
	var selected := id == GameManager.character_id
	var card := Button.new()
	card.custom_minimum_size = CARD_SIZE
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if selected:
		card.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_ORANGE, UiKit.C_ORANGE_DARK, 2, 0.0, 0.0))
		card.add_theme_stylebox_override("hover", UiKit.make_style_box(UiKit.C_ORANGE_HOVER, UiKit.C_ORANGE_DARK, 2, 0.0, 0.0))
		card.add_theme_stylebox_override("pressed", UiKit.make_style_box(UiKit.C_ORANGE_PRESSED, UiKit.C_ORANGE_DARK, 2, 0.0, 0.0))
		card.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_SLATE, 3, 0.0, 0.0))
	else:
		card.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_SLATE, UiKit.C_SLATE_LIGHT, 2, 0.0, 0.0))
		card.add_theme_stylebox_override("hover", UiKit.make_style_box(Color("#3A4C63"), UiKit.C_TEAL, 2, 0.0, 0.0))
		card.add_theme_stylebox_override("pressed", UiKit.make_style_box(Color("#222D3C"), UiKit.C_TEAL, 2, 0.0, 0.0))
		card.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_ORANGE, 3, 0.0, 0.0))

	var color: Color = GameManager.character_colors.get(id, c["color"])
	var pal: Dictionary = ThemePalette.from_body(color)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 6)
	margin.add_theme_constant_override("margin_right", 6)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 4)
	card.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(col)

	var hero: Control = HeroPreview.new()
	hero.hero_size = 34.0
	hero.custom_minimum_size = Vector2(0, 36)
	hero.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	hero.call("set_colors", pal["body"], pal["outline"], pal["highlight"])
	col.add_child(hero)

	var name_col := UiKit.C_ACCENT_FG if selected else UiKit.C_TEXT_LIGHT
	var name_label := UiKit.make_label(I18n.t(str(c["name_key"])), 14, name_col, true)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(name_label)

	var sub_text := I18n.t("char_using") if selected else I18n.t("char_custom_badge") if GameManager.character_colors.has(id) else "#" + color.to_html(false).to_upper()
	var sub_col := Color(UiKit.C_ACCENT_FG.r, UiKit.C_ACCENT_FG.g, UiKit.C_ACCENT_FG.b, 0.78) if selected else (UiKit.C_ORANGE_LIGHT if GameManager.character_colors.has(id) else Color("#9FB0C2"))
	var sub_label := UiKit.make_label(sub_text, 10, sub_col, true)
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sub_label)

	var strip := UiKit.make_rect(color, Vector2(0, 4))
	strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(UiKit.make_spacer(Vector2(0, 1)))
	col.add_child(strip)

	card.pressed.connect(_on_char_pressed.bind(id))
	LucianMotion.attach_button_motion(card)
	return card


func _build_color_panel() -> PanelContainer:
	var panel := UiKit.make_panel(UiKit.C_CREAM, UiKit.C_SLATE, 2, 12.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(top_row)
	top_row.add_child(UiKit.make_label(I18n.t("char_custom"), 15, UiKit.C_SLATE, true))
	var top_spacer := UiKit.make_spacer(Vector2(0, 0))
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(top_spacer)
	var reset_btn := UiKit.make_button(I18n.t("char_reset"), false, 124.0, 28.0, 13)
	reset_btn.disabled = not GameManager.is_custom_color()
	reset_btn.pressed.connect(_on_reset_pressed)
	top_row.add_child(reset_btn)

	# 推荐色
	var sw_row := HBoxContainer.new()
	sw_row.add_theme_constant_override("separation", 6)
	sw_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(sw_row)
	var current := GameManager.active_color()
	for sc in Characters.SWATCHES:
		var b := Button.new()
		b.custom_minimum_size = Vector2(27, 22)
		b.focus_mode = Control.FOCUS_ALL
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var is_cur := _colors_close(sc, current)
		b.add_theme_stylebox_override("normal", UiKit.make_style_box(sc, UiKit.C_SLATE if is_cur else Color("#00000033"), 3 if is_cur else 2, 0.0, 0.0))
		b.add_theme_stylebox_override("hover", UiKit.make_style_box(sc.lightened(0.12), UiKit.C_SLATE, 3, 0.0, 0.0))
		b.add_theme_stylebox_override("pressed", UiKit.make_style_box(sc.darkened(0.12), UiKit.C_SLATE, 3, 0.0, 0.0))
		b.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_ORANGE, 3, 0.0, 0.0))
		b.pressed.connect(_on_swatch_pressed.bind(sc))
		sw_row.add_child(b)
		LucianMotion.attach_button_motion(b)

	# HSV 滑杆
	var hsv := _working
	var specs := [["hue", I18n.t("char_hue"), 0.0, 360.0, hsv.h * 360.0, 0],
		["sat", I18n.t("char_sat"), 0.0, 100.0, hsv.s * 100.0, 0],
		["val", I18n.t("char_val"), 0.0, 100.0, hsv.v * 100.0, 0]]
	for spec in specs:
		var key: String = spec[0]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(row)
		var lab := UiKit.make_label(str(spec[1]), 15, UiKit.C_MUTED, true)
		lab.custom_minimum_size = Vector2(58, 0)
		lab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(lab)

		var holder := Control.new()
		holder.custom_minimum_size = Vector2(380, 22)
		holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(holder)

		var bar: Control = ColorBar.new()
		bar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bar.offset_left = 8.0
		bar.offset_right = -8.0
		bar.offset_top = 4.0
		bar.offset_bottom = -4.0
		bar.call("configure", key, _working)
		holder.add_child(bar)
		_bars[key] = bar

		var slider := HSlider.new()
		slider.min_value = float(spec[2])
		slider.max_value = float(spec[3])
		slider.step = 1.0
		slider.value = float(spec[4])
		slider.focus_mode = Control.FOCUS_ALL
		slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		slider.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		slider.offset_left = 2.0
		slider.offset_right = -2.0
		var empty := StyleBoxEmpty.new()
		slider.add_theme_stylebox_override("slider", empty)
		slider.add_theme_stylebox_override("grabber_area", empty)
		slider.add_theme_stylebox_override("grabber_area_highlight", empty)
		holder.add_child(slider)
		_sliders[key] = slider

		var vlab := UiKit.make_label(_fmt_value(key, slider.value), 14, UiKit.C_SLATE, true)
		vlab.custom_minimum_size = Vector2(46, 0)
		vlab.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		vlab.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(vlab)
		_value_labels[key] = vlab

		slider.value_changed.connect(_on_slider_changed.bind(key))
		slider.drag_ended.connect(_on_slider_drag_ended)
	return panel


func _fmt_value(key: String, value: float) -> String:
	if key == "hue":
		return "%d°" % int(round(value))
	return "%d" % int(round(value))


# ---------------------------------------------------------------------------
# 右侧：当前角色预览
# ---------------------------------------------------------------------------
func _build_preview() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(box)
	box.position = Vector2(688, 122)
	box.size = Vector2(PREVIEW_W, 580)

	var panel := UiKit.make_panel(UiKit.C_SLATE, UiKit.C_ORANGE, 3, 20.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(panel)

	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 8)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.custom_minimum_size.x = PREVIEW_W - 46.0
	panel.add_child(inner)

	var info: Dictionary = Characters.get_character(GameManager.character_id)
	var pal: Dictionary = ThemePalette.from_body(_working)

	var eyebrow := UiKit.make_label(I18n.t("char_preview"), 13, UiKit.C_ORANGE_LIGHT, true)
	inner.add_child(eyebrow)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(name_row)
	_name_label = UiKit.make_label(I18n.t(str(info["name_key"])), 30, UiKit.C_TEXT_LIGHT, true)
	name_row.add_child(_name_label)
	_custom_badge = UiKit.make_panel(UiKit.C_ORANGE, UiKit.C_ORANGE_DARK, 2, 6.0)
	_custom_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_custom_badge.add_child(UiKit.make_label(I18n.t("char_custom_badge"), 12, UiKit.C_ACCENT_FG, true))
	_custom_badge.visible = GameManager.is_custom_color()
	name_row.add_child(_custom_badge)

	_tag_label = UiKit.make_label(I18n.t(str(info["tag_key"])), 15, Color("#C9D5E3"))
	inner.add_child(_tag_label)

	# 预览舞台
	var stage := PanelContainer.new()
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_theme_stylebox_override("panel", UiKit.make_style_box(UiKit.C_ACCENT_PALE, UiKit.C_ACCENT_PALE_2, 2, 0.0, 0.0))
	stage.custom_minimum_size = Vector2(0, 224)
	inner.add_child(stage)
	_hero = HeroPreview.new()
	_hero.hero_size = 96.0
	_hero.animate = true
	_hero.show_floor = true
	_hero.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hero.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hero.call("set_colors", pal["body"], pal["outline"], pal["highlight"])
	stage.add_child(_hero)

	# 颜色信息行
	var info_row := HBoxContainer.new()
	info_row.add_theme_constant_override("separation", 10)
	info_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(info_row)
	_chip = UiKit.make_rect(pal["body"], Vector2(22, 22))
	_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_row.add_child(_chip)
	_hex_label = UiKit.make_label("#" + _working.to_html(false).to_upper(), 17, UiKit.C_TEXT_LIGHT, true)
	_hex_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_row.add_child(_hex_label)
	var row_spacer := UiKit.make_spacer(Vector2(0, 0))
	row_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_row.add_child(row_spacer)
	var note := UiKit.make_label(I18n.t("char_theme_note"), 14, UiKit.C_ORANGE_LIGHT, true)
	note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_row.add_child(note)

	var footer := UiKit.make_label(I18n.t("char_footer"), 14, Color("#AFC0D2"))
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	footer.custom_minimum_size.y = 42
	inner.add_child(footer)

	var done_btn := UiKit.make_button(I18n.t("char_back"), true, PREVIEW_W, 48.0, 19)
	done_btn.pressed.connect(_on_back_pressed)
	box.add_child(done_btn)


# ---------------------------------------------------------------------------
# 交互
# ---------------------------------------------------------------------------
func _on_char_pressed(id: String) -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	if id == GameManager.character_id:
		return
	GameManager.set_character(id)
	_rebuild()


func _on_swatch_pressed(color: Color) -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	_apply_color(color, true)


func _on_reset_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.reset_character_color()
	_rebuild()


func _on_slider_changed(value: float, key: String) -> void:
	if _syncing:
		return
	if _value_labels.has(key):
		_value_labels[key].text = _fmt_value(key, value)
	var h := float(_sliders["hue"].value) / 360.0
	var s := float(_sliders["sat"].value) / 100.0
	var v := float(_sliders["val"].value) / 100.0
	var color := Color.from_hsv(h, s, v)
	_preview_color(color)
	_apply_timer.start()


func _on_slider_drag_ended(_changed: bool) -> void:
	_commit_working_color()


func _commit_working_color() -> void:
	if _syncing:
		return
	var h := float(_sliders["hue"].value) / 360.0
	var s := float(_sliders["sat"].value) / 100.0
	var v := float(_sliders["val"].value) / 100.0
	var color := Color.from_hsv(h, s, v)
	if _colors_close(color, _working) and _colors_close(color, GameManager.active_color()):
		return
	GameManager.set_character_color(color)
	_rebuild()


func _apply_color(color: Color, rebuild: bool) -> void:
	GameManager.set_character_color(color)
	if rebuild:
		if AudioManager != null:
			AudioManager.play_sfx("click")
		_rebuild()


## 拖动滑杆时的即时预览：更新主角、颜色信息、渐变条与全局主题色（不重建界面）。
func _preview_color(color: Color) -> void:
	_working = color
	var pal: Dictionary = ThemePalette.from_body(color)
	if _hero != null:
		_hero.call("set_colors", pal["body"], pal["outline"], pal["highlight"])
	if _chip != null:
		_chip.color = pal["body"]
	if _hex_label != null:
		_hex_label.text = "#" + color.to_html(false).to_upper()
	if _custom_badge != null:
		_custom_badge.visible = not _colors_close(color, Characters.default_color(GameManager.character_id))
	if _bars.has("sat"):
		_bars["sat"].call("configure", "sat", color)
		_bars["val"].call("configure", "val", color)
	GameManager.character_colors[GameManager.character_id] = color
	GameManager.apply_character_theme()
	if _backdrop != null:
		_backdrop.queue_redraw()


func _colors_close(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.012 and absf(a.g - b.g) < 0.012 and absf(a.b - b.b) < 0.012


func _grab_focus_safe() -> void:
	if is_instance_valid(_back_button) and _back_button.is_inside_tree() and is_inside_tree():
		_back_button.grab_focus()


func _on_back_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		GameManager.goto_menu()
		get_viewport().set_input_as_handled()
