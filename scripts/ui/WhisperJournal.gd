extends Control
## 寄语册：已通关关卡的寄语逐句解锁，集齐一章解锁章节尾语；构成 60 关的叙事收集线。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const BackdropScript = preload("res://scripts/ui/MenuBackdrop.gd")
const Motion = preload("res://scripts/ui/LucianMotion.gd")

## Lucian UX/UI Prompt #386 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#386


func _ready() -> void:
	theme = UiKit.make_theme()
	if AudioManager != null:
		AudioManager.play_bgm("calm")
	var bg: Control = BackdropScript.new()
	bg.set("show_hero", false)
	bg.set("animate_hero", false)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var header := MarginContainer.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_theme_constant_override("margin_left", 64)
	header.add_theme_constant_override("margin_right", 64)
	header.add_theme_constant_override("margin_top", 20)
	add_child(header)
	header.anchor_left = 0.0
	header.anchor_top = 0.0
	header.anchor_right = 1.0
	header.anchor_bottom = 0.0
	header.offset_bottom = 112.0

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 18)
	hrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(hrow)
	var title_box := VBoxContainer.new()
	title_box.add_theme_constant_override("separation", -1)
	title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hrow.add_child(title_box)
	title_box.add_child(UiKit.make_label(I18n.t("journal_eyebrow"), 14, UiKit.C_ORANGE_DARK, true))
	title_box.add_child(UiKit.make_label(I18n.t("journal_title"), 38, UiKit.C_SLATE, true))
	var unlocked_cnt := 0
	for i in range(Catalog.LEVELS.size()):
		if GameManager.is_whisper_unlocked(i):
			unlocked_cnt += 1
	title_box.add_child(UiKit.make_label(I18n.t("journal_sub") + "  ·  " + I18n.t("journal_progress") % [unlocked_cnt, Catalog.LEVELS.size()], 15, UiKit.C_MUTED))

	var spacer := UiKit.make_spacer(Vector2(0, 0))
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hrow.add_child(spacer)
	var back := UiKit.make_button(I18n.t("journal_back"), false, 180.0, 42.0, 17)
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(_on_back)
	hrow.add_child(back)

	var scroll := ScrollContainer.new()
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(scroll)
	scroll.anchor_left = 0.0
	scroll.anchor_top = 0.0
	scroll.anchor_right = 1.0
	scroll.anchor_bottom = 1.0
	scroll.offset_left = 64.0
	scroll.offset_right = -64.0
	scroll.offset_top = 120.0
	scroll.offset_bottom = -24.0

	var holder := VBoxContainer.new()
	holder.add_theme_constant_override("separation", 14)
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.add_child(holder)

	for ci in range(Catalog.chapter_count()):
		holder.add_child(_make_chapter(ci))


func _make_chapter(chapter: int) -> PanelContainer:
	var panel := UiKit.make_panel(UiKit.C_CREAM, UiKit.C_SLATE, 2, 18.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	var ch_title := "%s  ·  %d / %d" % [I18n.chapter_title(chapter), GameManager.chapter_cleared_count(chapter), Catalog.LEVELS_PER_CHAPTER]
	box.add_child(UiKit.make_label(ch_title, 22, UiKit.C_SLATE, true))

	var note_panel := UiKit.make_panel(UiKit.C_ACCENT_PALE, UiKit.C_ORANGE, 2, 10.0)
	note_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(note_panel)
	var note_label := UiKit.make_label("", 16, UiKit.C_SLATE, true)
	note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_panel.add_child(note_label)
	if GameManager.is_chapter_complete(chapter):
		note_label.text = I18n.t("result_chapter_note") + "  ·  " + I18n.chapter_note(chapter)
		var tw := note_panel.create_tween()
		tw.tween_property(note_panel, "modulate", Color(1.15, 1.12, 1.0, 1.0), 0.25).set_trans(Motion.EASE_TRANS).set_ease(Motion.EASE_MODE)
		tw.tween_property(note_panel, "modulate", Color(1, 1, 1, 1), 0.65).set_trans(Motion.EASE_TRANS).set_ease(Motion.EASE_MODE)
	else:
		note_label.text = I18n.t("journal_note_locked")
		note_label.add_theme_color_override("font_color", UiKit.C_MUTED)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 6)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(grid)

	for index in Catalog.chapter_indices(chapter):
		var idx := int(index)
		var info: Dictionary = Catalog.LEVELS[idx]
		var cell := UiKit.make_panel(Color("#F3E7D6"), Color("#E0CFB8"), 1, 8.0)
		cell.custom_minimum_size.x = 520.0
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		grid.add_child(cell)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 9)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(row)
		row.add_child(UiKit.make_label(str(info["id"]), 14, UiKit.C_ORANGE_DARK, true))
		if GameManager.is_whisper_unlocked(idx):
			var nm := UiKit.make_label(str(info["name"]), 14, UiKit.C_MUTED, true)
			nm.custom_minimum_size.x = 92.0
			nm.clip_text = true
			row.add_child(nm)
			var w := UiKit.make_label(I18n.level_whisper(idx), 14, UiKit.C_SLATE)
			w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			w.clip_text = true
			w.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			row.add_child(w)
		else:
			row.add_child(UiKit.make_label(I18n.t("journal_locked"), 14, Color("#A99B8A")))
	return panel


func _on_back() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		GameManager.goto_menu()
		get_viewport().set_input_as_handled()
