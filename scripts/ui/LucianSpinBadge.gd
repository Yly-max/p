# <!-- Lucian UX/UI Prompt #348 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#348 -->
extends Button
## 移植 Lucian #348 Spinning circular text badge（作为可点击的功能入口按钮）：
## 文字沿圆周排布缓慢旋转，基础角速度 18°/s；悬停目标 150°/s 加速、离开回落 18°/s（惯性趋近 .06/.025）。
## 按下时中心方块弹性收缩（keyframes u348-pop 30% scale(.78)，.6s spring），速度额外 +120°/s，
## 新环形文字逐字淡入（120 + i*22 ms 延迟、.25s 透明度过渡）。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")

var ring_text := "DAILY CHECK IN · 签到有礼 · "
var reduced_motion := false
var show_dot := false

var _ang := 0.0
var _vel := 18.0
var _target := 18.0
var _hover := false
var _press_t := 10.0
var _text_gen := 0
var _char_delays: Array = []
var _elapsed := 0.0
var _font: Font


func _ready() -> void:
	text = ""
	flat = true
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_font = UiKit.bold_font()
	for st in ["normal", "hover", "pressed", "focus"]:
		add_theme_stylebox_override(st, UiKit.make_style_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 8.0, 0.0))
	mouse_entered.connect(func() -> void: _hover = true; _target = 150.0; queue_redraw())
	mouse_exited.connect(func() -> void: _hover = false; _target = 18.0; queue_redraw())
	button_down.connect(func() -> void: _press_t = 0.0; _vel += 120.0)
	pressed.connect(_cycle_text)
	_setup_delays()
	queue_redraw()


func set_ring_text(s: String, animate_in: bool = true) -> void:
	ring_text = s
	_setup_delays()
	if not animate_in:
		_elapsed = 99.0
	queue_redraw()


func _cycle_text() -> void:
	# 只负责翻转字符入场动画；外部 pressed 回调负责场景跳转或业务动作
	_text_gen += 1
	_setup_delays()
	_press_t = 0.0


func _setup_delays() -> void:
	_char_delays.clear()
	for i in range(ring_text.length()):
		_char_delays.append(0.12 + float(i) * 0.022)
	if reduced_motion:
		_char_delays.clear()


func _process(delta: float) -> void:
	_elapsed += delta
	_press_t += delta
	var step_scale := minf(delta * 60.0, 3.0)
	if not reduced_motion:
		_vel += (_target - _vel) * (0.06 if _target > _vel else 0.025) * step_scale
		_ang = fmod(_ang + _vel * delta, 360.0)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var c := Vector2(w * 0.5, h * 0.5)
	var radius := minf(w, h) * 0.5 - 4.0

	# 外圆盘与细环（.u348-b）
	draw_circle(c, radius, Color("#111B29"))
	draw_arc(c, radius - 1.0, 0.0, TAU, 64, Color(1, 1, 1, 0.10), 1.2, true)

	# 圆周文字逐字绘制并沿切线方向旋转
	var n := maxi(1, ring_text.length())
	var r_txt := radius * 0.77
	for i in range(ring_text.length()):
		var ch := ring_text[i]
		var a := deg_to_rad(_ang) + TAU * float(i) / float(n)
		var pos := c + Vector2(cos(a), sin(a)) * r_txt
		var delay := float(_char_delays[i]) if i < _char_delays.size() else 0.0
		var alpha := 1.0 if reduced_motion else clampf((_elapsed - delay) / 0.25, 0.0, 1.0)
		# 顶部正中起笔（原 textPath 从圆周左侧起笔，相位平移 -90° 使对称美观）
		draw_set_transform(pos, a + PI * 0.5, Vector2.ONE)
		var col := Color("#E8F0FA")
		col.a = alpha
		draw_string(_font, Vector2(-4.0, 4.0), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 中心圆/方章（.u348-c：56px 或随尺寸缩放）
	var pop := 1.0
	if _press_t < 0.6 and not reduced_motion:
		var t := _press_t / 0.6
		# 0 -> 30% 缩到 .78，30% -> 100% 弹回 1（spring 曲线）
		if t < 0.3:
			pop = lerpf(1.0, 0.78, t / 0.3)
		else:
			var e := MenuAnim.ux_spring((t - 0.3) / 0.7)
			pop = lerpf(0.78, 1.0, e)
	if _hover:
		pop *= 1.06
	var box_sz := radius * 0.76 * pop
	draw_rect(Rect2(c.x - box_sz * 0.5 - 3, c.y - box_sz * 0.5 - 3, box_sz + 6, box_sz + 6), UiKit.C_ORANGE.darkened(0.25))
	draw_rect(Rect2(c.x - box_sz * 0.5, c.y - box_sz * 0.5, box_sz, box_sz), UiKit.C_ORANGE)

	# 中心箭头（未悬停 rotate(-45deg)，悬停回正 0°，对应 .u348-b:hover .u348-c svg）
	var arr_ang := deg_to_rad(-45.0) if not _hover else 0.0
	var k := box_sz * 0.28
	var p0 := (Vector2(-k, 0)).rotated(arr_ang) + c
	var p1 := (Vector2(k, 0)).rotated(arr_ang) + c
	var h1 := (Vector2(k * 0.2 - k * 0.6, -k * 0.7)).rotated(arr_ang) + c
	var h2 := (Vector2(k * 0.2 - k * 0.6, k * 0.7)).rotated(arr_ang) + c
	# 精确箭头头部两翼
	var tip_off := Vector2(k, 0).rotated(arr_ang)
	var w1 := Vector2(k * 0.45, -k * 0.65).rotated(arr_ang)
	var w2 := Vector2(k * 0.45, k * 0.65).rotated(arr_ang)
	draw_line(p0, p1, Color.WHITE, 2.6, true)
	draw_polyline(PackedVector2Array([p1 - w1, p1, p1 - w2]), Color.WHITE, 2.6, true)

	# 可签到提醒角标
	if show_dot:
		var pulse := 1.0 + 0.18 * sin(_elapsed * 5.0)
		var dp := c + Vector2(radius * 0.68, -radius * 0.68)
		draw_rect(Rect2(dp.x - 7 * pulse, dp.y - 7 * pulse, 14 * pulse, 14 * pulse), Color("#FFD43B"))
		draw_rect(Rect2(dp.x - 10 * pulse, dp.y - 10 * pulse, 20 * pulse, 20 * pulse), Color(1, 0.83, 0.23, 0.22))

	if has_focus():
		draw_arc(c, radius + 3.0, 0.0, TAU, 64, UiKit.C_ORANGE_LIGHT, 2.0, true)
