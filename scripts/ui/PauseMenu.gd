extends Control
## 暂停菜单 v2.5「纸与方」：一张暖纸卡片 + 墨色标题与细线短签，无图标贴纸。

signal resume_requested
signal retry_requested
signal level_select_requested
signal main_menu_requested

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuCleanButton = preload("res://scripts/ui/MenuCleanButton.gd")

var _level_label: Label
var _continue_button: Button
var _retry_button: Button
var _select_button: Button
var _menu_button: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UiKit.make_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.16, 0.19, 0.23, 0.42)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := UiKit.make_panel(UiKit.C_BG.lightened(0.012), UiKit.C_ACCENT_PALE_2, 1, 36.0)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.custom_minimum_size.x = 360.0
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	var title := UiKit.make_label(I18n.t("pause_title"), 32, UiKit.C_SLATE_DARK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_level_label = UiKit.make_label("", 13, UiKit.C_MUTED, true)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_level_label)
	box.add_child(UiKit.make_spacer(Vector2(0, 12)))
	var rule := UiKit.make_rect(UiKit.C_ACCENT_PALE_2, Vector2(360, 1))
	box.add_child(rule)
	box.add_child(UiKit.make_spacer(Vector2(0, 8)))

	_continue_button = _make_pbtn(I18n.t("mc_go_short"), "primary")
	_continue_button.pressed.connect(_on_continue)
	box.add_child(_continue_button)

	_retry_button = _make_pbtn(I18n.t("mc_retry_short"), "normal")
	_retry_button.pressed.connect(_on_retry)
	box.add_child(_retry_button)

	_select_button = _make_pbtn(I18n.t("mc_select_short"), "normal")
	_select_button.pressed.connect(_on_select)
	box.add_child(_select_button)

	_menu_button = _make_pbtn(I18n.t("mc_menu_short"), "normal")
	_menu_button.pressed.connect(_on_menu)
	box.add_child(_menu_button)


func _make_pbtn(txt: String, variant: String) -> Button:
	var b := MenuCleanButton.new()
	b.text = txt
	b.variant = variant
	b.content_mode = "row" if variant == "primary" else "line"
	b.font_size = 18
	b.custom_minimum_size = Vector2(360, 50)
	return b


func open(level_title: String) -> void:
	_level_label.text = level_title
	visible = true
	_continue_button.call_deferred("grab_focus")


func close() -> void:
	visible = false


func _on_continue() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	resume_requested.emit()


func _on_retry() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	retry_requested.emit()


func _on_select() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	level_select_requested.emit()


func _on_menu() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	main_menu_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		resume_requested.emit()
		get_viewport().set_input_as_handled()
