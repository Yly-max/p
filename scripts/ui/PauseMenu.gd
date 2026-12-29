extends Control
## 暂停菜单：暂停时由本节点（ALWAYS 处理模式）响应 Esc 继续。

signal resume_requested
signal retry_requested
signal level_select_requested
signal main_menu_requested

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuCleanButton = preload("res://scripts/ui/MenuCleanButton.gd")
const MenuIcons = preload("res://scripts/ui/MenuIcons.gd")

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

	var panel := UiKit.make_panel(UiKit.C_SLATE_DARK, UiKit.C_SLATE, 2, 30.0)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size.x = 380.0
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	# 顶部纯图标行 + 关卡号，去掉英文眉标与底部按键提示长句
	var head_row := HBoxContainer.new()
	head_row.alignment = BoxContainer.ALIGNMENT_CENTER
	head_row.add_theme_constant_override("separation", 12)
	head_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(head_row)
	var icon_c := Control.new()
	icon_c.custom_minimum_size = Vector2(28, 28)
	icon_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_row.add_child(icon_c)
	icon_c.draw.connect(func() -> void:
		MenuIcons.draw_icon(icon_c, "pause", Vector2(14, 14), 26.0, UiKit.C_ORANGE)
	)
	_level_label = UiKit.make_label("", 24, UiKit.C_TEXT_LIGHT, true)
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head_row.add_child(_level_label)
	box.add_child(UiKit.make_spacer(Vector2(0, 4)))

	_continue_button = _make_pbtn(I18n.t("mc_go_short"), "primary", "play")
	_continue_button.pressed.connect(_on_continue)
	box.add_child(_continue_button)

	_retry_button = _make_pbtn(I18n.t("mc_retry_short"), "normal", "restart")
	_retry_button.pressed.connect(_on_retry)
	box.add_child(_retry_button)

	_select_button = _make_pbtn(I18n.t("mc_select_short"), "normal", "grid")
	_select_button.pressed.connect(_on_select)
	box.add_child(_select_button)

	_menu_button = _make_pbtn(I18n.t("mc_menu_short"), "normal", "cube")
	_menu_button.pressed.connect(_on_menu)
	box.add_child(_menu_button)


func _make_pbtn(txt: String, variant: String, icon: String) -> Button:
	var b := MenuCleanButton.new()
	b.text = txt
	b.variant = variant
	b.icon_kind = icon
	b.font_size = 20
	b.custom_minimum_size = Vector2(380, 54)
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
