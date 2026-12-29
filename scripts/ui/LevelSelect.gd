extends Control
## 关卡选择 v2.5「纸与方」：暖纸卡片 + 细线章节页签，每张卡只留编号、三枚星块与最佳时间。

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
	title_box.add_child(UiKit.make_label(I18n.t("select_title"), 38, UiKit.C_SLATE_DARK, true))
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

	var progress_row := HBoxContainer.new()
	progress_row.add_theme_constant_override("separation", 12)
	progress_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_row.size_flags_horizontal = Control.SIZE_SHRINK_END
	right_box.add_child(progress_row)
	_unlocked_label = UiKit.make_label("", 16, UiKit.C_SLATE_DARK, true)
	_collected_label = UiKit.make_label("", 15, UiKit.C_MUTED, true)
	progress_row.add_child(_unlocked_label)
	var sep := UiKit.make_rect(UiKit.C_ACCENT_PALE_2, Vector2(1, 15))
	sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	progress_row.add_child(sep)
	progress_row.add_child(_collected_label)
	_unlocked_label.text = "%d/%d" % [GameManager.unlocked, Catalog.LEVELS.size()]
	_collected_label.text = "★ %d" % GameManager.get_total_stars()

	var back_button := MenuCleanButton.new()
	back_button.text = "←  " + I18n.t("mc_back_short")
	back_button.variant = "quiet"
	back_button.content_mode = "line"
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
	tab_bar.offset_top = 126.0
	tab_bar.offset_bottom = 206.0

	_tab_box = GridContainer.new()
	_tab_box.columns = TAB_COLS
	_tab_box.add_theme_constant_override("h_separation", 10)
	_tab_box.add_theme_constant_override("v_separation", 2)
	_tab_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab_bar.add_child(_tab_box)
	var slider_host := Control.new()
	slider_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab_bar.add_child(slider_host)
	slider_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tab_slider = UiKit.make_rect(UiKit.C_ORANGE, Vector2(10, 2))
	slider_host.add_child(_tab_slider)

	for i in range(Catalog.chapter_count()):
		var tab := Button.new()
		tab.text = I18n.chapter_title(i)
		tab.custom_minimum_size = Vector2(360.0, 36.0)
		tab.focus_mode = Control.FOCUS_ALL
		tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tab.add_theme_font_override("font", UiKit.regular_font())
		tab.add_theme_font_size_override("font_size", 15)
		tab.pressed.connect(_on_tab_pressed.bind(i))
		_tab_box.add_child(tab)
		_tab_buttons.append(tab)


func _build_grid() -> void:
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.anchor_left = 0.0
	center.anchor_top = 0.0
	center.anchor_right = 1.0
	center.anchor_bottom = 1.0
	center.offset_left = 40.0
	center.offset_top = 216.0
	center.offset_right = -40.0
	center.offset_bottom = -24.0

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 14)
	_grid.add_theme_constant_override("v_separation", 14)
	_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_grid)


func _set_chapter(chapter_index: int, focus_card: bool = true) -> void:
	var direction := 1 if chapter_index > _chapter else -1
	_tab_prev = _chapter
	_chapter = clampi(chapter_index, 0, Catalog.chapter_count() - 1)
	_refresh_tabs()
	call_deferred("_move_slider", true)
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


func _move_slider(animate: bool) -> void:
	if _tab_slider == null or _chapter >= _tab_buttons.size():
		return
	var tab: Button = _tab_buttons[_chapter]
	var target_pos := Vector2(tab.position.x, tab.position.y + tab.size.y - 3.0)
	var target_size := Vector2(maxf(10.0, tab.size.x - 12.0), 2.0)
	if not animate:
		_tab_slider.position = target_pos
		_tab_slider.size = target_size
		return
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_tab_slider, "position", target_pos, Motion.DUR_SPRING).set_trans(Motion.SPRING_TRANS).set_ease(Motion.SPRING_MODE)
	tw.tween_property(_tab_slider, "size", target_size, Motion.DUR_SPRING).set_trans(Motion.SPRING_TRANS).set_ease(Motion.SPRING_MODE)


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


func _tab_style(line_col: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.border_width_bottom = 1
	sb.border_color = line_col
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	return sb


func _apply_tab_style(button: Button, selected: bool) -> void:
	var line: Color = UiKit.C_ORANGE if selected else UiKit.C_ACCENT_PALE_2
	var fg: Color = UiKit.C_ORANGE_DARK if selected else UiKit.C_MUTED
	for state in ["normal", "hover", "pressed", "focus"]:
		button.add_theme_stylebox_override(state, _tab_style(line))
		for col_state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(col_state, fg)


func _card_style(bg: Color, border: Color) -> StyleBoxFlat:
	return UiKit.make_style_box(bg, border, 1, 0.0, 0.0)


func _make_card(index: int, info: Dictionary) -> Button:
	var unlocked := index < GameManager.unlocked
	var completed := GameManager.get_best_time(index) >= 0.0
	var best_time := GameManager.get_best_time(index)
	var got_stars := GameManager.get_stars(index)
	var ink := UiKit.C_SLATE_DARK

	var card := Button.new()
	card.custom_minimum_size = CARD_SIZE
	card.disabled = not unlocked
	card.focus_mode = Control.FOCUS_ALL if unlocked else Control.FOCUS_NONE
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW
	card.tooltip_text = "%s  %s\n%s" % [str(info["id"]), I18n.level_name(index), I18n.level_tagline(index)]

	if unlocked:
		card.add_theme_stylebox_override("normal", _card_style(UiKit.C_CREAM, UiKit.C_ACCENT_PALE_2))
		card.add_theme_stylebox_override("hover", _card_style(UiKit.C_CREAM, UiKit.C_ORANGE))
		card.add_theme_stylebox_override("pressed", _card_style(UiKit.C_ACCENT_PALE, UiKit.C_ORANGE))
		card.add_theme_stylebox_override("focus", _card_style(UiKit.C_CREAM, ink))
	else:
		var locked := _card_style(Color("#F6ECDF"), Color("#E7D8C3"))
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
	box.add_theme_constant_override("separation", 9)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(box)

	var num_col: Color = ink if unlocked else Color("#BCAE9B")
	box.add_child(UiKit.make_label(str(info["id"]), 26, num_col, true))

	if unlocked:
		var star_row := HBoxContainer.new()
		star_row.add_theme_constant_override("separation", 6)
		star_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(star_row)
		for j in range(3):
			var sc: Color = UiKit.C_YELLOW if j < got_stars else UiKit.C_ACCENT_PALE_2
			star_row.add_child(UiKit.make_rect(sc, Vector2(9, 9)))
		if completed:
			box.add_child(UiKit.make_label(GameManager.format_time(best_time), 13, UiKit.C_MUTED))
	else:
		box.add_child(UiKit.make_rect(Color("#DCCCB6"), Vector2(28, 1)))

	card.pressed.connect(_on_card_pressed.bind(index))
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
