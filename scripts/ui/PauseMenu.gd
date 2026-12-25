extends Control
## 暂停菜单：暂停时由本节点（ALWAYS 处理模式）响应 Esc 继续。

signal resume_requested
signal retry_requested
signal level_select_requested
signal main_menu_requested

const UiKit = preload("res://scripts/ui/UiKit.gd")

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
	dim.color = Color(0.07, 0.10, 0.14, 0.68)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := UiKit.make_panel(UiKit.C_SLATE, UiKit.C_SLATE_LIGHT, 3, 36.0)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	box.custom_minimum_size.x = 460.0
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	var eyebrow := UiKit.make_label(I18n.t("pause_eyebrow"), 14, UiKit.C_ORANGE_LIGHT, true)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(eyebrow)
	var title := UiKit.make_label(I18n.t("pause_title"), 42, UiKit.C_TEXT_LIGHT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_level_label = UiKit.make_label("", 18, UiKit.C_ORANGE_LIGHT)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_level_label)
	box.add_child(UiKit.make_spacer(Vector2(0, 10)))

	_continue_button = UiKit.make_button(I18n.t("pause_resume"), true, 460.0, 56.0, 22)
	_continue_button.pressed.connect(_on_continue)
	box.add_child(_continue_button)

	_retry_button = UiKit.make_button(I18n.t("pause_retry"), false, 460.0, 54.0, 21)
	_retry_button.pressed.connect(_on_retry)
	box.add_child(_retry_button)

	_select_button = UiKit.make_button(I18n.t("pause_select"), false, 460.0, 54.0, 21)
	_select_button.pressed.connect(_on_select)
	box.add_child(_select_button)

	_menu_button = UiKit.make_button(I18n.t("pause_main"), false, 460.0, 54.0, 21)
	_menu_button.pressed.connect(_on_menu)
	box.add_child(_menu_button)

	box.add_child(UiKit.make_spacer(Vector2(0, 4)))
	var hint := UiKit.make_label(I18n.t("pause_hint"), 15, Color("#9FB0C3"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)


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
