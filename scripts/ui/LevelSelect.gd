extends Control
## 关卡选择 v3.0「Porcelain」：白色胶囊页签 + 圆角卡片网格；每张卡只留编号、三枚圆角星点与最佳时间。
## 每个页签与卡片都挂载 Lucian 按钮 scale 动效；卡片切换沿用 #039 的弹簧滑入 + 45ms 交错。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const BackdropScript = preload("res://scripts/ui/MenuBackdrop.gd")
const MenuCleanButton = preload("res://scripts/ui/MenuCleanButton.gd")
const Motion = preload("res://scripts/ui/LucianMotion.gd")

## Lucian UX/UI Prompt #039 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#039

const CARD_SIZE := Vector2(222, 108)
const TAB_COLS := 3

var _chapter := 0
var _cards: Array = []
var _tab_buttons: Array = []
var _tab_box: GridContainer
var _grid: GridContainer
var _chapter_hint: Label
var _unlocked_label: Label
var _collected_label: Label
var _tab_slider: ColorRect
var _tab_prev := 0


func _ready() -> void:
	theme = UiKit.make_theme()
	_chapter = clampi((maxi(GameManager.unlocked, 1) - 1) / Catalog.LEVELS_PER_CHAPTER, 0, Catalog.chapter_count() - 1)
	_build_backdrop()
	_build_header()
	_build_tabs()
	_build_grid()
	_set_chapter(_chapter, false)


func _build_backdrop() -> void:
	var bg: Control = BackdropScript.new()
	bg.set("show_hero", false)
	bg.set("animate_hero", false)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _build_header() -> void:
	var header := MarginContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_theme_constant_override("margin_left", 64)
	header.add_theme_constant_override("margin_right", 64)
	header.add_theme_constant_override("margin_top", 24)
	add_child(header)
	header.anchor_left = 0.0
	header.anchor_top = 0.0
	header.anchor_right = 1.0
	header.anchor_bottom = 0.0
	header.offset_bottom = 116.0

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(row)

	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", 2)
	title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(title_box)
	title_box.add_child(UiKit.make_label(I18n.t("select_title"), 36, UiKit.C_SLATE_DARK, true))
	_chapter_hint = UiKit.make_label("", 14, UiKit.C_MUTED, true)
	title_box.add_child(_chapter_hint)

	var header_spacer := UiKit.make_spacer(Vector2.ZERO)
	header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(header_spacer)

	var right_box := VBoxContainer.new()
	right_box.add_theme_constant_override("separation", 10)
	right_box.alignment = BoxContainer.ALIGNMENT_CENTER
	right_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(right_box)

	var stat_pill := PanelContainer.new()
	stat_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stat_pill.size_flags_horizontal = Control.SIZE_SHRINK_END
	var spsb := StyleBoxFlat.new()
	spsb.bg_color = UiKit.C_CREAM
	spsb.border_color = Color(0.06, 0.09, 0.16, 0.08)
	spsb.set_border_width_all(1)
	spsb.set_corner_radius_all(14)
	spsb.content_margin_left = 16.0
	spsb.content_margin_right = 16.0
	spsb.content_margin_top = 6.0
	spsb.content_margin_bottom = 6.0
	spsb.shadow_size = 6
	spsb.shadow_color = Color(0.04, 0.07, 0.13, 0.07)
	spsb.shadow_offset = Vector2(0, 2)
	stat_pill.add_theme_stylebox_override("panel", spsb)
	right_box.add_child(stat_pill)

	var progress_row := HBoxContainer.new()
	progress_row.add_theme_constant_override("separation", 12)
	progress_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stat_pill.add_child(progress_row)
	_unlocked_label = UiKit.make_label("", 15, UiKit.C_SLATE_DARK, true)
	_collected_label = UiKit.make_label("", 14, UiKit.C_MUTED, true)
	progress_row.add_child(_unlocked_label)
	var sep := UiKit.make_rect(UiKit.C_ACCENT_PALE_2, Vector2(1, 14))
	sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	progress_row.add_child(sep)
	progress_row.add_child(_collected_label)
	_unlocked_label.text = "%d/%d" % [GameManager.unlocked, Catalog.LEVELS.size()]
	_collected_label.text = "★ %d" % GameManager.get_total_stars()

	var back_button := MenuCleanButton.new()
	back_button.text = "←  " + I18n.t("mc_back_short")
	back_button.variant = "quiet"
	back_button.font_size = 14
	back_button.custom_minimum_size = Vector2(120, 34)
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	back_button.pressed.connect(_on_back_pressed)
	right_box.add_child(back_button)


func _build_tabs() -> void:
	var tab_bar := MarginContainer.new()
	tab_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab_bar.add_theme_constant_override("margin_left", 64)
	tab_bar.add_theme_constant_override("margin_right", 64)
	add_child(tab_bar)
	tab_bar.anchor_left = 0.0
	tab_bar.anchor_top = 0.0
	tab_bar.anchor_right = 1.0
	tab_bar.anchor_bottom = 0.0
	tab_bar.offset_top = 122.0
	tab_bar.offset_bottom = 214.0

	_tab_box = GridContainer.new()
	_tab_box.columns = TAB_COLS
	_tab_box.add_theme_constant_override("h_separation", 10)
	_tab_box.add_theme_constant_override("v_separation", 10)
	_tab_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab_bar.add_child(_tab_box)

	for i in range(Catalog.chapter_count()):
		var tab := Button.new()
		tab.text = I18n.chapter_title(i)
		tab.custom_minimum_size = Vector2(370.0, 38.0)
		tab.focus_mode = Control.FOCUS_ALL
		tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tab.add_theme_font_override("font", UiKit.bold_font())
		tab.add_theme_font_size_override("font_size", 14)
		tab.pressed.connect(_on_tab_pressed.bind(i))
		_tab_box.add_child(tab)
		_tab_buttons.append(tab)
		Motion.attach_button_motion(tab)


func _build_grid() -> void:
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.anchor_left = 0.0
	center.anchor_top = 0.0
	center.anchor_right = 1.0
	center.anchor_bottom = 1.0
	center.offset_left = 40.0
	center.offset_top = 220.0
	center.offset_right = -40.0
	center.offset_bottom = -20.0

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 16)
	_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_grid)


func _set_chapter(chapter_index: int, focus_card: bool = true) -> void:
	var direction := 1 if chapter_index > _chapter else -1
	_tab_prev = _chapter
	_chapter = clampi(chapter_index, 0, Catalog.chapter_count() - 1)
	_refresh_tabs()
	_chapter_hint.text = I18n.chapter_title(_chapter)
	_chapter_hint.tooltip_text = I18n.chapter_subtitle(_chapter)

	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_cards.clear()

	var indices: Array = Catalog.chapter_indices(_chapter)
	for index in indices:
		var card := _make_card(int(index), Catalog.LEVELS[int(index)])
		_grid.add_child(card)
		_cards.append(card)

	animate_cards(direction)
	if focus_card and not _cards.is_empty():
		for card in _cards:
			if not card.disabled:
				card.call_deferred("grab_focus")
				break


func animate_cards(direction: int) -> void:
	call_deferred("_animate_cards_deferred", direction)


func _animate_cards_deferred(direction: int) -> void:
	for i in range(_cards.size()):
		var card: Control = _cards[i]
		var base := card.position
		card.position = base + Vector2(direction * 70.0, 0.0)
		card.modulate.a = 0.0
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(card, "position", base, 0.55 + float(i) * 0.01).set_trans(Motion.SPRING_TRANS).set_ease(Motion.SPRING_MODE).set_delay(float(i) * Motion.STAGGER)
		tw.tween_property(card, "modulate:a", 1.0, 0.35).set_trans(Motion.EASE_TRANS).set_ease(Motion.EASE_MODE).set_delay(float(i) * Motion.STAGGER)


func _refresh_tabs() -> void:
	for i in range(_tab_buttons.size()):
		_tab_buttons[i].text = I18n.chapter_title(i)
		_apply_tab_style(_tab_buttons[i], i == _chapter)


func _pill(bg: Color, border: Color, shadow: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	sb.shadow_size = shadow
	sb.shadow_color = Color(0.04, 0.07, 0.13, 0.08)
	sb.shadow_offset = Vector2(0, 2)
	return sb


func _apply_tab_style(button: Button, selected: bool) -> void:
	var normal: StyleBoxFlat
	var hover: StyleBoxFlat
	var active: StyleBoxFlat
	if selected:
		normal = _pill(UiKit.C_CREAM, Color(UiKit.C_ORANGE.r, UiKit.C_ORANGE.g, UiKit.C_ORANGE.b, 0.45), 8)
		hover = normal
		active = normal
	else:
		normal = _pill(Color(1, 1, 1, 0.28), Color(0, 0, 0, 0), 0)
		hover = _pill(Color(1, 1, 1, 0.72), Color(0.06, 0.09, 0.16, 0.08), 4)
		active = _pill(Color(1, 1, 1, 0.86), Color(0.06, 0.09, 0.16, 0.10), 4)
	var focus := _pill(Color(0, 0, 0, 0), UiKit.C_ORANGE, 0)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", active)
	button.add_theme_stylebox_override("focus", focus)
	var fg: Color = UiKit.C_SLATE_DARK if selected else UiKit.C_MUTED
	for col_state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(col_state, fg)


func _card_style(bg: Color, border: Color, shadow: int) -> StyleBoxFlat:
	var sb := UiKit.make_style_box(bg, border, 1, 0.0, 0.0)
	sb.set_corner_radius_all(18)
	sb.shadow_size = shadow
	sb.shadow_color = Color(0.04, 0.07, 0.13, 0.08)
	sb.shadow_offset = Vector2(0, 4)
	return sb


func _make_card(index: int, info: Dictionary) -> Button:
	var unlocked := index < GameManager.unlocked
	var completed := GameManager.get_best_time(index) >= 0.0
	var best_time := GameManager.get_best_time(index)
	var got_stars := GameManager.get_stars(index)
	var ink := UiKit.C_SLATE_DARK
	var accent: Color = UiKit.C_ORANGE

	var card := Button.new()
	card.custom_minimum_size = CARD_SIZE
	card.disabled = not unlocked
	card.focus_mode = Control.FOCUS_ALL if unlocked else Control.FOCUS_NONE
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW
	card.tooltip_text = "%s  %s\n%s" % [str(info["id"]), I18n.level_name(index), I18n.level_tagline(index)]

	if unlocked:
		card.add_theme_stylebox_override("normal", _card_style(UiKit.C_CREAM, Color(0.06, 0.09, 0.16, 0.08), 8))
		card.add_theme_stylebox_override("hover", _card_style(UiKit.C_CREAM, Color(accent.r, accent.g, accent.b, 0.55), 14))
		card.add_theme_stylebox_override("pressed", _card_style(UiKit.C_CREAM, Color(accent.r, accent.g, accent.b, 0.75), 10))
		card.add_theme_stylebox_override("focus", _card_style(UiKit.C_CREAM, Color(accent.r, accent.g, accent.b, 0.85), 12))
	else:
		var locked := _card_style(Color("#EEF1F6"), Color(0.06, 0.09, 0.16, 0.05), 0)
		card.add_theme_stylebox_override("normal", locked)
		card.add_theme_stylebox_override("disabled", locked)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	card.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(box)

	var num_col: Color = accent.darkened(0.12) if completed else ink
	if not unlocked:
		num_col = Color("#A3AEC0")
	box.add_child(UiKit.make_label(str(info["id"]), 26, num_col, true))

	if unlocked:
		var star_row := HBoxContainer.new()
		star_row.add_theme_constant_override("separation", 6)
		star_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(star_row)
		for j in range(3):
			var dot := Panel.new()
			dot.custom_minimum_size = Vector2(10, 10)
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var dsb := StyleBoxFlat.new()
			dsb.bg_color = UiKit.C_YELLOW if j < got_stars else Color(0.76, 0.80, 0.87)
			dsb.set_corner_radius_all(5)
			dot.add_theme_stylebox_override("panel", dsb)
			star_row.add_child(dot)
		if completed:
			box.add_child(UiKit.make_label(GameManager.format_time(best_time), 13, UiKit.C_MUTED))
	else:
		var lock_bar := Panel.new()
		lock_bar.custom_minimum_size = Vector2(30, 5)
		lock_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var lsb := StyleBoxFlat.new()
		lsb.bg_color = Color(0.64, 0.68, 0.75)
		lsb.set_corner_radius_all(2)
		lock_bar.add_theme_stylebox_override("panel", lsb)
		box.add_child(lock_bar)

	card.pressed.connect(_on_card_pressed.bind(index))
	if unlocked:
		Motion.attach_button_motion(card)
	return card


func _on_tab_pressed(chapter_index: int) -> void:
	if chapter_index == _chapter:
		return
	if AudioManager != null:
		AudioManager.play_sfx("click")
	_set_chapter(chapter_index, true)


func _on_card_pressed(index: int) -> void:
	if index >= GameManager.unlocked:
		return
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.start_level(index)


func _on_back_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		GameManager.goto_menu()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		var focused := get_viewport().gui_get_focus_owner()
		if focused != null and _tab_buttons.has(focused):
			var delta := -1 if event.is_action_pressed("ui_left") else 1
			var next := wrapi(_chapter + delta, 0, _tab_buttons.size())
			_set_chapter(next, false)
			_tab_buttons[next].call_deferred("grab_focus")
			get_viewport().set_input_as_handled()
