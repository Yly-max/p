extends Control
## 关卡选择：6 个章节 × 10 关，共 60 关。卡片显示星级、收集与寄语解锁状态。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const BackdropScript = preload("res://scripts/ui/MenuBackdrop.gd")
const Motion = preload("res://scripts/ui/LucianMotion.gd")

## Lucian UX/UI Prompt #039 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#039

const CARD_SIZE := Vector2(222, 112)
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
	header.add_theme_constant_override("margin_top", 20)
	header.add_theme_constant_override("margin_bottom", 0)
	add_child(header)
	header.anchor_left = 0.0
	header.anchor_top = 0.0
	header.anchor_right = 1.0
	header.anchor_bottom = 0.0
	header.offset_bottom = 124.0

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(row)

	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", -2)
	title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(title_box)
	title_box.add_child(UiKit.make_label(I18n.t("select_eyebrow"), 15, UiKit.C_ORANGE_DARK, true))
	title_box.add_child(UiKit.make_label(I18n.t("select_title"), 42, UiKit.C_SLATE, true))
	_chapter_hint = UiKit.make_label("", 16, UiKit.C_MUTED, true)
	title_box.add_child(_chapter_hint)

	var header_spacer := UiKit.make_spacer(Vector2(0, 0))
	header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(header_spacer)

	var right_box := VBoxContainer.new()
	right_box.add_theme_constant_override("separation", 8)
	right_box.alignment = BoxContainer.ALIGNMENT_CENTER
	right_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(right_box)

	var progress_panel := UiKit.make_panel(UiKit.C_SLATE, UiKit.C_SLATE_LIGHT, 2, 12.0)
	right_box.add_child(progress_panel)
	var progress_row := HBoxContainer.new()
	progress_row.add_theme_constant_override("separation", 12)
	progress_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_panel.add_child(progress_row)
	_unlocked_label = UiKit.make_label("", 17, UiKit.C_TEXT_LIGHT, true)
	_collected_label = UiKit.make_label("", 17, UiKit.C_ORANGE_LIGHT, true)
	progress_row.add_child(_unlocked_label)
	var sep := UiKit.make_rect(Color("#566B83"), Vector2(2, 18))
	sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	progress_row.add_child(sep)
	progress_row.add_child(_collected_label)
	_unlocked_label.text = I18n.t("select_unlocked") % [GameManager.unlocked, Catalog.LEVELS.size()]
	_collected_label.text = "★ %d / %d" % [GameManager.get_total_stars(), Catalog.LEVELS.size() * 3]

	var back_button := UiKit.make_button(I18n.t("select_back"), false, 180.0, 40.0, 17)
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
	tab_bar.offset_top = 130.0
	tab_bar.offset_bottom = 222.0

	_tab_box = GridContainer.new()
	_tab_box.columns = TAB_COLS
	_tab_box.add_theme_constant_override("h_separation", 12)
	_tab_box.add_theme_constant_override("v_separation", 8)
	_tab_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab_bar.add_child(_tab_box)
	var slider_host := Control.new()
	slider_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab_bar.add_child(slider_host)
	slider_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tab_slider = UiKit.make_rect(UiKit.C_ORANGE, Vector2(10, 4))
	slider_host.add_child(_tab_slider)

	for i in range(Catalog.chapter_count()):
		var title := I18n.chapter_title(i)
		if GameManager.is_chapter_complete(i):
			title += "  ✓"
		var tab := UiKit.make_button(title, false, 360.0, 38.0, 16)
		tab.add_theme_constant_override("h_separation", 0)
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
	center.offset_top = 232.0
	center.offset_right = -40.0
	center.offset_bottom = -20.0

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 18)
	_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_grid)


func _set_chapter(chapter_index: int, focus_card: bool = true) -> void:
	var direction := 1 if chapter_index > _chapter else -1
	_tab_prev = _chapter
	_chapter = clampi(chapter_index, 0, Catalog.chapter_count() - 1)
	_refresh_tabs()
	call_deferred("_move_slider", true)
	_chapter_hint.text = "%s  ·  %s" % [I18n.chapter_title(_chapter), I18n.chapter_subtitle(_chapter)]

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


## #039：滑动指示条 stretches & glides（0.5s spring），切换时卡片按 45ms 交错从方向滑入。
func _move_slider(animate: bool) -> void:
	if _tab_slider == null or _chapter >= _tab_buttons.size():
		return
	var tab: Button = _tab_buttons[_chapter]
	var target_pos := Vector2(tab.position.x + 8.0, tab.position.y + tab.size.y - 5.0)
	var target_size := Vector2(maxf(10.0, tab.size.x - 16.0), 4.0)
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
		var title := I18n.chapter_title(i)
		if GameManager.is_chapter_complete(i):
			title += "  ✓"
		_tab_buttons[i].text = title
		_apply_tab_style(_tab_buttons[i], i == _chapter)


func _apply_tab_style(button: Button, selected: bool) -> void:
	if selected:
		button.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_ORANGE, UiKit.C_ORANGE_DARK, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("hover", UiKit.make_style_box(UiKit.C_ORANGE_HOVER, UiKit.C_ORANGE_DARK, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("pressed", UiKit.make_style_box(UiKit.C_ORANGE_PRESSED, UiKit.C_ORANGE_DARK, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_SLATE, 3, 10.0, 6.0))
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(state, UiKit.C_ACCENT_FG)
	else:
		button.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_SLATE, UiKit.C_SLATE_LIGHT, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("hover", UiKit.make_style_box(Color("#3A4C63"), UiKit.C_TEAL, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("pressed", UiKit.make_style_box(Color("#222D3C"), UiKit.C_TEAL, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_ORANGE, 3, 10.0, 6.0))
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(state, UiKit.C_TEXT_LIGHT)


func _make_card(index: int, info: Dictionary) -> Button:
	var unlocked := index < GameManager.unlocked
	var completed := GameManager.get_best_time(index) >= 0.0
	var best_collected := GameManager.get_best_collected(index)
	var best_time := GameManager.get_best_time(index)
	var got_stars := GameManager.get_stars(index)

	var card := Button.new()
	card.custom_minimum_size = CARD_SIZE
	card.disabled = not unlocked
	card.focus_mode = Control.FOCUS_ALL if unlocked else Control.FOCUS_NONE
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW

	if unlocked:
		card.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_SLATE, UiKit.C_SLATE_LIGHT, 2, 0.0, 0.0))
		card.add_theme_stylebox_override("hover", UiKit.make_style_box(Color("#3A4C63"), UiKit.C_TEAL, 2, 0.0, 0.0))
		card.add_theme_stylebox_override("pressed", UiKit.make_style_box(Color("#222D3C"), UiKit.C_TEAL, 2, 0.0, 0.0))
		card.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_ORANGE, 3, 0.0, 0.0))
	else:
		card.add_theme_stylebox_override("normal", UiKit.make_style_box(Color("#E6DBCB"), Color("#CBBBA5"), 2, 0.0, 0.0))
		card.add_theme_stylebox_override("disabled", UiKit.make_style_box(Color("#E6DBCB"), Color("#CBBBA5"), 2, 0.0, 0.0))

	var col_id := UiKit.C_ORANGE if unlocked else Color("#A99B8A")
	var col_name := UiKit.C_TEXT_LIGHT if unlocked else Color("#8A7D6E")
	var col_tag := Color("#B9C6D6") if unlocked else Color("#9A8D7D")
	var col_info := Color("#D7E1EC") if unlocked else Color("#9A8D7D")

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 13)
	margin.add_theme_constant_override("margin_right", 13)
	margin.add_theme_constant_override("margin_top", 9)
	margin.add_theme_constant_override("margin_bottom", 9)
	card.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(box)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 7)
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(top_row)
	top_row.add_child(UiKit.make_label(str(info["id"]), 19, col_id, true))
	var name_label := UiKit.make_label(I18n.level_name(index), 18, col_name, true)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.clip_text = true
	top_row.add_child(name_label)

	var star_row := HBoxContainer.new()
	star_row.add_theme_constant_override("separation", 4)
	star_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(star_row)
	for j in range(3):
		var sc: Color
		if not unlocked:
			sc = Color("#C5B7A5")
		elif j < got_stars:
			sc = UiKit.C_YELLOW
		else:
			sc = Color("#566B83")
		var star := UiKit.make_rect(sc, Vector2(12, 12))
		star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		star_row.add_child(star)
	if completed:
		var wm := UiKit.make_label(I18n.t("result_whisper"), 11, UiKit.C_TEAL_LIGHT, true)
		wm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		star_row.add_child(wm)

	var tag := UiKit.make_label(I18n.level_tagline(index), 12, col_tag)
	tag.clip_text = true
	tag.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tag.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tag.custom_minimum_size.y = 32
	box.add_child(tag)

	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 5)
	bottom_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(bottom_row)
	var bottom_spacer := UiKit.make_spacer(Vector2(0, 0))
	bottom_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_row.add_child(bottom_spacer)
	var best_text := ""
	if completed:
		best_text = I18n.t("select_best_fmt") % GameManager.format_time(best_time)
	elif unlocked:
		best_text = I18n.t("select_not_cleared")
	else:
		best_text = I18n.t("select_locked_hint")
	bottom_row.add_child(UiKit.make_label(best_text, 12, col_info))

	if unlocked:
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
