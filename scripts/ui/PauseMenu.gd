extends Control
## 暂停菜单 v3.0「Porcelain」：白色圆角卡片 + 主题色主按钮与圆角卡片按钮，全部带 scale 反馈。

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

	var panel := UiKit.make_panel(UiKit.C_CREAM, Color(0.06, 0.09, 0.16, 0.08), 1, 32.0)
	var psb := panel.get_theme_stylebox("panel") as StyleBoxFlat
	psb.set_corner_radius_all(26)
	psb.shadow_size = 34
	psb.shadow_color = Color(0.04, 0.07, 0.13, 0.22)
	psb.shadow_offset = Vector2(0, 14)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size.x = 360.0
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	var title := UiKit.make_label(I18n.t("pause_title"), 32, UiKit.C_SLATE_DARK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_level_label = UiKit.make_label("", 13, UiKit.C_MUTED, true)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_level_label)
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
	b.content_mode = "row"
	b.font_size = 17
	b.custom_minimum_size = Vector2(360, 52)
	return b


func open(level_title: String) -> void:
	_level_label.text = level_title
	visible = true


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
