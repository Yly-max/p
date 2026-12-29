extends CanvasLayer
## 触屏操作层：左下「左」「右」、右下「跳」，支持多指同时按。
## 使用 TouchScreenButton 直接驱动 InputMap 动作，与键盘操作共用同一套 Player 输入逻辑。

const TouchButtonVisual = preload("res://scripts/ui/TouchButtonVisual.gd")

const MOVE_VISUAL := Vector2(92, 92)
const MOVE_HIT := Vector2(108, 104)
const JUMP_VISUAL := Vector2(136, 104)
const JUMP_HIT := Vector2(152, 118)
const EDGE_MARGIN := 24.0

var _active := false
var _btn_left: TouchScreenButton
var _btn_right: TouchScreenButton
var _btn_jump: TouchScreenButton
var _vis_left: Node2D
var _vis_right: Node2D
var _vis_jump: Node2D


func _ready() -> void:
	layer = 4
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_build()
	var vp := get_viewport()
	if vp != null:
		vp.size_changed.connect(_layout)
	_layout()
	visible = false


func _build() -> void:
	_btn_left = _make_button("BtnLeft", "move_left", I18n.t("touch_left"), false, MOVE_VISUAL, MOVE_HIT, true, "left")
	_btn_right = _make_button("BtnRight", "move_right", I18n.t("touch_right"), false, MOVE_VISUAL, MOVE_HIT, true, "right")
	_btn_jump = _make_button("BtnJump", "jump", I18n.t("touch_jump"), true, JUMP_VISUAL, JUMP_HIT, false, "up")
	_vis_left = _btn_left.get_meta("visual")
	_vis_right = _btn_right.get_meta("visual")
	_vis_jump = _btn_jump.get_meta("visual")


func _make_button(node_name: String, action: String, text: String, primary: bool, visual_size: Vector2, hit_size: Vector2, passby: bool, p_icon: String = "") -> TouchScreenButton:
	var btn := TouchScreenButton.new()
	btn.name = node_name
	btn.action = StringName(action)
	btn.passby_press = passby
	btn.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
	var shape := RectangleShape2D.new()
	shape.size = hit_size
	btn.shape = shape
	btn.shape_centered = true
	btn.shape_visible = false

	var vis: Node2D = TouchButtonVisual.new()
	vis.call("configure", text, primary, visual_size)
	if p_icon != "":
		vis.set("icon_kind", p_icon)
	btn.add_child(vis)
	btn.set_meta("visual", vis)
	add_child(btn)

	btn.pressed.connect(_on_button_pressed.bind(vis))
	btn.released.connect(_on_button_released.bind(vis))
	return btn


func _on_button_pressed(vis: Node2D) -> void:
	vis.call("set_pressed_state", true)


func _on_button_released(vis: Node2D) -> void:
	vis.call("set_pressed_state", false)


## 关卡加载时调用 set_active(true)；暂停、结算、死亡时调用 set_active(false) 隐藏并释放输入。
func set_active(active: bool) -> void:
	_active = active
	var should_show := _active and GameManager.should_use_touch_controls()
	if not should_show:
		_release_all()
	visible = should_show


func _layout() -> void:
	if _btn_left == null:
		return
	var vp_size := get_viewport().get_visible_rect().size
	var insets := _safe_insets(vp_size)
	var bottom_y := vp_size.y - float(insets["bottom"]) - EDGE_MARGIN
	var left_x := float(insets["left"]) + EDGE_MARGIN
	var right_x := vp_size.x - float(insets["right"]) - EDGE_MARGIN

	_btn_left.position = Vector2(left_x + MOVE_VISUAL.x * 0.5, bottom_y - MOVE_VISUAL.y * 0.5)
	_btn_right.position = Vector2(left_x + MOVE_VISUAL.x * 0.5 + 104.0, bottom_y - MOVE_VISUAL.y * 0.5)
	_btn_jump.position = Vector2(right_x - JUMP_VISUAL.x * 0.5, bottom_y - JUMP_VISUAL.y * 0.5)


## 读取移动端安全区（刘海、圆角、手势条），换算到当前逻辑坐标；桌面端直接返回 0。
func _safe_insets(vp_size: Vector2) -> Dictionary:
	var result := {"left": 0.0, "right": 0.0, "bottom": 0.0}
	if not GameManager.is_mobile_device():
		return result
	var win_size := Vector2(DisplayServer.window_get_size())
	if win_size.x <= 1.0 or win_size.y <= 1.0:
		return result
	var safe := DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return result
	var scale_x := vp_size.x / win_size.x
	var scale_y := vp_size.y / win_size.y
	var left_px := maxf(0.0, float(safe.position.x))
	var right_px := maxf(0.0, win_size.x - float(safe.position.x + safe.size.x))
	var bottom_px := maxf(0.0, win_size.y - float(safe.position.y + safe.size.y))
	result["left"] = clampf(left_px * scale_x, 0.0, 96.0)
	result["right"] = clampf(right_px * scale_x, 0.0, 96.0)
	result["bottom"] = clampf(bottom_px * scale_y, 0.0, 72.0)
	return result


func _release_all() -> void:
	for action in ["move_left", "move_right", "jump"]:
		Input.action_release(action)
	for vis in [_vis_left, _vis_right, _vis_jump]:
		if vis != null:
			vis.call("set_pressed_state", false)


func _exit_tree() -> void:
	_release_all()
