extends Control
## 按键重绑定面板：从操作说明中打开，点击某一行后按任意键即可替换主键位。
## 额外的方向键 / WASD 备用键与手柄映射会保留。

const UiKit = preload("res://scripts/ui/UiKit.gd")

const ACTIONS := [
	["move_left", "rebind_move_left"],
	["move_right", "rebind_move_right"],
	["jump", "rebind_jump"],
	["restart", "rebind_restart"],
	["pause", "rebind_pause"],
]

var _buttons: Dictionary = {}


func _ready() -> void:
	theme = UiKit.make_theme()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.07, 0.10, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := UiKit.make_panel(UiKit.C_CREAM, UiKit.C_SLATE, 3, 28.0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size.x = 520.0
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	box.add_child(UiKit.make_label(I18n.t("rebind_title"), 32, UiKit.C_SLATE, true))
	var divider := UiKit.make_rect(UiKit.C_ORANGE, Vector2(56, 4))
	divider.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_child(divider)

	for item in ACTIONS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(row)
		var label := UiKit.make_label(I18n.t(item[1]), 19, UiKit.C_TEXT)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		var btn := UiKit.make_button("", false, 150.0, 42.0, 17)
		btn.pressed.connect(_on_row_pressed.bind(item[0], btn))
		row.add_child(btn)
		_buttons[item[0]] = btn

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 14)
	btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(btn_row)
	var reset := UiKit.make_button(I18n.t("rebind_reset"), false, 190.0, 46.0, 17)
	reset.pressed.connect(_on_reset)
	btn_row.add_child(reset)
	var back := UiKit.make_button(I18n.t("rebind_back"), true, 190.0, 46.0, 17)
	back.pressed.connect(close)
	btn_row.add_child(back)
	refresh()


func open() -> void:
	visible = true
	refresh()
	var first = _buttons.get("move_left")
	if first != null:
		first.call_deferred("grab_focus")


func close() -> void:
	GameManager.rebinding_action = ""
	visible = false


func refresh() -> void:
	for action in _buttons.keys():
		if GameManager.rebinding_action != action:
			_buttons[action].text = GameManager.key_name(action)


func _on_row_pressed(action: String, button: Button) -> void:
	GameManager.begin_rebind(action)
	if GameManager.rebinding_action != "":
		button.text = I18n.t("rebind_wait")
		if AudioManager != null:
			AudioManager.play_sfx("click")


func _on_reset() -> void:
	GameManager.reset_key_bindings()
	refresh()
	if AudioManager != null:
		AudioManager.play_sfx("click")


func _input(event: InputEvent) -> void:
	if not visible or GameManager.rebinding_action == "":
		return
	if event is InputEventKey and not event.pressed:
		return
	if event is InputEventKey:
		var key_event: InputEventKey = event
		if key_event.physical_keycode == KEY_ESCAPE:
			GameManager.rebinding_action = ""
			refresh()
			get_viewport().set_input_as_handled()
			return
		GameManager.finish_rebind(key_event.physical_keycode)
		refresh()
		get_viewport().set_input_as_handled()
