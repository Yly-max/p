# <!-- Lucian UX/UI Prompt #245 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#245 -->
extends Control
## 移植 Lucian #245 Scramble-decoding headline：
## 每字符槽先进入随机符号乱码态（GLYPH 字符集、55ms 换字），按从左到右的 r 时间依次定格并闪一次强调色。
## 时长预设 SPEED = [1800, 1100, 640]ms；悬停在非运行态时重新解码。附带解码状态指示点与脉冲环。

const UiKit = preload("res://scripts/ui/UiKit.gd")

const GLYPH := "!<>-_/[]{}=+~^?#%&@$01"
const SPEEDS := [1.8, 1.1, 0.64]

var lines: Array = []
var speed_idx := 1
var font_size := 15
var text_color := Color("#2D3A4B")
var accent_color := Color("#FF8A1F")
var reduced_motion := false

var _cur := 0
var _cells: Array = []
var _running := false
var _elapsed := 0.0
var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	_font = UiKit.regular_font()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		next_line()
		accept_event()


func set_lines(new_lines: Array, auto_start: bool = true) -> void:
	lines = new_lines
	if lines.is_empty():
		lines = [""]
	_cur = clampi(_cur, 0, lines.size() - 1)
	_build_cells(str(lines[_cur]))
	if auto_start:
		run_decode()
	else:
		_finish_instant()


func next_line() -> void:
	if lines.is_empty():
		return
	_cur = (_cur + 1) % lines.size()
	_build_cells(str(lines[_cur]))
	run_decode()


func _build_cells(s: String) -> void:
	_cells.clear()
	for ch in s:
		var w := _font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		# 固定槽宽取原字宽与代表乱码字符宽较大者，避免解码时布局抖动
		var gw := _font.get_string_size("@", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x * 0.78
		_cells.append({"ch": ch, "w": maxf(w, gw) if ch != " " else 8.0, "a": 0.0, "r": 0.0, "n": 0.0, "g": "", "done": true, "flash": 0.0, "started": true})


func run_decode() -> void:
	if _cells.is_empty():
		return
	if reduced_motion:
		_finish_instant()
		return
	var dur := float(SPEEDS[clampi(speed_idx, 0, SPEEDS.size() - 1)])
	var n := _cells.size()
	for i in range(n):
		var c: Dictionary = _cells[i]
		c["a"] = randf() * dur * 0.3
		c["r"] = dur * (0.32 + 0.68 * float(i) / maxf(1.0, float(n - 1))) + randf() * 0.09
		c["n"] = 0.0
		c["done"] = false
		c["started"] = false
		c["flash"] = 0.0
		c["g"] = GLYPH[randi() % GLYPH.length()]
	_running = true
	_elapsed = 0.0


func _finish_instant() -> void:
	for c in _cells:
		c["done"] = true
		c["flash"] = 0.0
	_running = false


func _process(delta: float) -> void:
	# 鼠标悬停且当前未在解码时，触发一次重新解码（对应 pointerenter -> if (!running) run()）
	if get_global_rect().has_point(get_global_mouse_position()) and not _running:
		run_decode()
	if not _running:
		return
	_elapsed += delta
	var left := 0
	for c in _cells:
		if bool(c["done"]):
			c["flash"] = maxf(0.0, float(c["flash"]) - delta)
			continue
		var t_ms := _elapsed * 1000.0
		if t_ms >= float(c["r"]) * 1000.0:
			c["done"] = true
			c["flash"] = 0.04
		else:
			left += 1
			if t_ms >= float(c["a"]) * 1000.0:
				c["started"] = true
				if _elapsed - float(c["n"]) > 0.055:
					c["n"] = _elapsed
					c["g"] = GLYPH[randi() % GLYPH.length()]
	if left == 0:
		_running = false
	queue_redraw()


func _draw() -> void:
	_font = UiKit.regular_font()
	accent_color = UiKit.C_ORANGE
	var total_w := 0.0
	for c in _cells:
		total_w += float(c["w"])
	# 左侧状态小方块（运行态橙色并带扩散脉冲环，完成态青色）
	var sx := (size.x - total_w) * 0.5 - 22.0
	var sy := size.y * 0.5 - 3.0
	var dot_col := accent_color if _running else UiKit.C_TEAL
	if _running:
		var ping := fmod(_elapsed, 1.0)
		var ring_w := 8.0 + ping * 12.0
		draw_rect(Rect2(sx + 3.0 - ring_w * 0.5, sy + 3.0 - ring_w * 0.5, ring_w, ring_w), Color(dot_col.r, dot_col.g, dot_col.b, (1.0 - ping) * 0.55), false, 1.2)
	draw_rect(Rect2(sx, sy, 6, 6), dot_col)

	var x := (size.x - total_w) * 0.5
	var baseline := size.y * 0.5 + font_size * 0.36
	for c in _cells:
		var ch: String = str(c["ch"])
		if bool(c["done"]):
			var col := text_color
			if float(c["flash"]) > 0.0:
				col = accent_color
			draw_string(_font, Vector2(x, baseline), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, col)
		elif bool(c["started"]):
			var gw := _font.get_string_size(str(c["g"]), HORIZONTAL_ALIGNMENT_LEFT, -1, int(font_size * 0.82)).x
			draw_string(_font, Vector2(x + (float(c["w"]) - gw) * 0.5, baseline), str(c["g"]), HORIZONTAL_ALIGNMENT_LEFT, -1, int(font_size * 0.82), accent_color)
		x += float(c["w"])
