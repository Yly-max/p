# <!-- Lucian UX/UI Prompt #205 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#205 -->
extends Control
## 移植 Lucian #205 Rippling letter logo：
## 光标附近的字母按高斯钟形权重（SIG）弹起，邻字母随距离衰减跟随；每字母独立弹簧（k=.16, 阻尼 .8）
## 归位，抬升时颜色偏向强调色、底部投影缩小变淡。send_wave() 发送自左向右 1.1s 波浪（幅度 1.35 倍）。

const UiKit = preload("res://scripts/ui/UiKit.gd")

var text := "ORANGE ROLL"
var font_size := 22
var ink_color := Color("#FFF3E0")
var accent_color := Color("#FF8A1F")
var amp := 22.0
var sig := 28.0
var reduced_motion := false

var _chars: Array = []
var _px: float = -9999.0
var _hover := false
var _pulse_t := -1.0
var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_font = UiKit.bold_font()
	_rebuild()


func set_text(t: String) -> void:
	text = t
	_rebuild()


func _rebuild() -> void:
	_chars.clear()
	_font = UiKit.bold_font()
	var gap := maxf(1.0, font_size * 0.04)
	for ch in text:
		var w := _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		_chars.append({"ch": ch, "w": w, "x": 0.0, "y": 0.0, "v": 0.0})
	_layout_positions()
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout_positions()


func _layout_positions() -> void:
	var gap := maxf(1.0, font_size * 0.04)
	var total := 0.0
	for c in _chars:
		total += float(c["w"]) + gap
	total = maxf(0.0, total - gap)
	var cur_x := (size.x - total) * 0.5
	for c in _chars:
		c["x"] = cur_x + float(c["w"]) * 0.5
		cur_x += float(c["w"]) + gap


static func _g(d: float, s: float) -> float:
	return exp(-(d * d) / (2.0 * s * s))


func send_wave() -> void:
	if not reduced_motion:
		_pulse_t = 0.0


func _process(delta: float) -> void:
	if reduced_motion:
		queue_redraw()
		return
	# 每帧 60Hz 基准积分缩放到真实 delta
	var step_scale := minf(delta * 60.0, 3.0)
	var pc: float = -99999.0
	if _pulse_t >= 0.0:
		_pulse_t += delta
		var k := _pulse_t / 1.1
		if k >= 1.0:
			_pulse_t = -1.0
		else:
			pc = -60.0 + (size.x + 120.0) * k

	var mx := get_local_mouse_position().x if get_global_rect().has_point(get_global_mouse_position()) else -9999.0
	var moving := false
	for c in _chars:
		var tgt := 0.0
		if mx > -9000.0:
			tgt -= amp * _g(float(c["x"]) - mx, sig)
		if pc > -9000.0:
			tgt -= amp * 1.35 * _g(float(c["x"]) - pc, sig * 1.2)
		var v := float(c["v"]) + (tgt - float(c["y"])) * 0.16 * step_scale
		v *= pow(0.8, step_scale)
		var y := float(c["y"]) + v * step_scale
		c["v"] = v
		c["y"] = y
		if absf(v) > 0.02 or absf(tgt - y) > 0.05:
			moving = true
	if moving or _pulse_t >= 0.0 or mx > -9000.0:
		queue_redraw()


func _draw() -> void:
	_layout_positions()
	_font = UiKit.bold_font()
	accent_color = UiKit.C_ORANGE
	var baseline := size.y * 0.5 + font_size * 0.36
	for c in _chars:
		var y := float(c["y"])
		var t := clampf(-y / maxf(1.0, amp * 1.47), 0.0, 1.0)
		# 底部投影（随抬升缩小变淡）
		var sw := float(c["w"]) * 0.76 * (1.0 - t * 0.5)
		var sh_a := maxf(0.0, 0.35 - t * 0.28)
		draw_rect(Rect2(float(c["x"]) - sw * 0.5, baseline + 8.0, sw, 3.0), Color(0, 0, 0, sh_a))
		var col := ink_color.lerp(accent_color.lightened(0.25), t)
		draw_string(_font, Vector2(float(c["x"]) - float(c["w"]) * 0.5, baseline + y), str(c["ch"]), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, col)
