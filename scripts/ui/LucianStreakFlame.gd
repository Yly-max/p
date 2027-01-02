# Lucian UX/UI Prompt #379 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#379
extends Control
## Lucian #379 Growing streak flame 的 Godot 4 移植：
## 近 7 日 7 个格子填满（可补签漏签）时勾选弹入、中央三层火苗窜起后定格放大并溅出更多火星；
## 连签数字纵向滚动 +1，7 格填满时满周徽章闪亮弹出。
## 保留原版的 PRO 轮廓、三层参数、摆动频率、flare 衰减、火星物理与动效时长/曲线；
## 外框改为项目的矩形几何造型，并将主题描边接入 UiKit 动态色。

signal day_slot_pressed(key: String)
signal check_button_pressed

const UiKit = preload("res://scripts/ui/UiKit.gd")
const LucianMotion = preload("res://scripts/ui/LucianMotion.gd")
const Motion = preload("res://scripts/ui/LucianMotion.gd")

# #379 三层火苗参数：outer / middle / core
const LAYERS := [
	{"w": 40.0, "h": 126.0, "ph": 0.0, "sw": 1.0},
	{"w": 28.0, "h": 88.0, "ph": 1.7, "sw": 0.8},
	{"w": 15.0, "h": 48.0, "ph": 3.1, "sw": 0.55},
]
const GRADS := [
	[Color("#FF7A1A"), Color("#F5462A"), Color("#D9262B"), 0.55],
	[Color("#FFC24A"), Color("#FF8A1F"), Color("#FF8A1F"), 1.0],
	[Color("#FFFBEA"), Color("#FFE27A"), Color("#FFE27A"), 1.0],
]
const PRO := [[0.05, 0.6], [0.19, 0.96], [0.37, 1.0], [0.55, 0.8], [0.71, 0.52], [0.85, 0.26]]
const BASE_Y := 138.0
const FLAME_CX := 60.0

var streak := 0
var best_streak := 0
var total_days := 0
var checked_today := false
var slots: Array = []
var checked_in_week := 0
var makeup_cards := 0
var reduced_motion := false

var flare := 0.0
var _time := 0.0
var _fl_scale := 0.85
var _glow_scale := 0.8
var _glow_alpha := 0.4
var _strip_y := 0.0       # 数字条纵向位移（#379 translateY(-streak * 44px)）
var _week_badge_t := 0.0  # 0..1 满周徽章入场进度

var _day_buttons: Array = []
var _num_clip: Control
var _go_button: Button
var _sparks: Array = []
var _flame_tween: Tween
var _strip_tween: Tween
var _week_tween: Tween

const STRIP_H := 44.0


class WeekDayButton extends Button:
	var slot: Dictionary = {}
	var weekday_text := ""
	var label_text := ""
	var pop := 1.0
	var font_bold: Font
	var font_reg: Font

	func _ready() -> void:
		text = ""
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var empty := StyleBoxEmpty.new()
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(st, empty)

	func _draw() -> void:
		if slot.is_empty() or font_bold == null:
			return
		var w := size.x
		var box_sz := 32.0
		var cx := w * 0.5
		# 星期标签 (.u379-dy: 11px/800 #C9A68A)
		var fs := 11
		var tw := font_bold.get_string_size(weekday_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(font_bold, Vector2(cx - tw * 0.5, 13), weekday_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#C9A68A"))

		var by := 21.0
		var r := Rect2(cx - box_sz * 0.5, by, box_sz, box_sz)
		var checked := bool(slot.get("checked", false))
		var is_today := bool(slot.get("is_today", false))
		var can_makeup := bool(slot.get("can_makeup", false))

		if is_today or has_focus():
			var ring_col := Color("#FFD8A8") if is_today else UiKit.C_ORANGE
			draw_rect(r.grow(4.0), ring_col, false, 2.0)

		if checked:
			# .u379-dt.is-on：渐变底 + 白色对勾 + pop 动画
			draw_set_transform(Vector2(cx, by + box_sz * 0.5), 0.0, Vector2(pop, pop))
			draw_polygon(
				PackedVector2Array([Vector2(-16, -16), Vector2(16, -16), Vector2(16, 16), Vector2(-16, 16)]),
				PackedColorArray([Color("#FF922B"), Color("#FF922B"), Color("#F03E3E"), Color("#F03E3E")])
			)
			draw_polyline(PackedVector2Array([Vector2(-5.5, 0.5), Vector2(-1.5, 4.5), Vector2(6.0, -4.5)]), Color.WHITE, 2.5, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			# 未签格：2px 虚线框；可补签时加亮并画 + 号
			var border_col := Color(1.0, 0.847, 0.659, 0.35)
			if can_makeup:
				border_col = Color("#FFB36B") if not is_hovered() else Color("#FFD8A8")
			_draw_dashed_rect(r, border_col, 2.0)
			if can_makeup:
				var plus_col := Color("#FFD8A8") if not is_hovered() else Color.WHITE
				draw_line(Vector2(cx - 5.0, by + 16.0), Vector2(cx + 5.0, by + 16.0), plus_col, 2.0, true)
				draw_line(Vector2(cx, by + 11.0), Vector2(cx, by + 21.0), plus_col, 2.0, true)
		# 底部小注（今天 / 可补签提示）
		var cap := label_text
		if cap != "":
			var c12 := font_reg.get_string_size(cap, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
			draw_string(font_reg, Vector2(cx - c12 * 0.5, by + 46.0), cap, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#E9B886") if (can_makeup or is_today) else Color("#9C7B62"))

	func _draw_dashed_rect(r: Rect2, col: Color, width: float) -> void:
		var dash := 5.0
		var gap := 3.5
		# 四条边逐段绘制，保持 #379 dashed 质感
		var pts := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
		for i in range(4):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[(i + 1) % 4]
			var len := a.distance_to(b)
			var dir := (b - a) / maxf(len, 0.001)
			var d := 0.0
			while d < len:
				var e := minf(d + dash, len)
				draw_line(a + dir * d, a + dir * e, col, width)
				d += dash + gap


class NumberStrip extends Control:
	var owner_ref = null

	func _draw() -> void:
		if owner_ref == null:
			return
		var font := UiKit.bold_font()
		var sh := size.y
		var strip_y: float = owner_ref._strip_y
		var streak_val: int = owner_ref.streak
		var base_idx := int(floor(-strip_y / STRIP_H))
		var sample_txt := str(max(10, streak_val))
		var sample_w := font.get_string_size(sample_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
		var num_cx := (size.x - 40.0) * 0.5 + 12.0
		for offset in range(-2, 5):
			var idx := base_idx + offset
			if idx < 0:
				continue
			var line_y := idx * STRIP_H + strip_y
			if line_y > sh or line_y + STRIP_H < 0.0:
				continue
			var txt := str(idx)
			var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
			draw_string(font, Vector2(num_cx - tw * 0.5, line_y + 33.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color("#FFA94D"))
		var unit := I18n.t("ci_day_streak")
		draw_string(font, Vector2(num_cx + sample_w * 0.5 + 8.0, 31.0), unit, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#FFD8A8"))


func _ready() -> void:
	custom_minimum_size = Vector2(404, 380)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_num_clip = NumberStrip.new()
	_num_clip.owner_ref = self
	_num_clip.clip_contents = true
	_num_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_num_clip)
	_num_clip.position = Vector2(0, 170.0)
	_num_clip.size = Vector2(custom_minimum_size.x, STRIP_H)
	for k in range(7):
		_sparks.append({"t0": -1.0, "life": 1.2, "x": 0.0, "dx": 0.0, "r": 1.5, "delay": 0.0})
	_day_buttons.clear()
	for i in range(7):
		var b := WeekDayButton.new()
		b.font_bold = UiKit.bold_font()
		b.font_reg = UiKit.regular_font()
		add_child(b)
		b.pressed.connect(_on_day_pressed.bind(i))
		_day_buttons.append(b)
		LucianMotion.attach_button_motion(b)

	_go_button = UiKit.make_button("", true, 212.0, 42.0, 17)
	add_child(_go_button)
	_go_button.pressed.connect(func() -> void: check_button_pressed.emit())
	_go_button.focus_mode = Control.FOCUS_ALL
	set_process(true)


func configure(p_streak: int, p_total: int, p_best: int, p_slots: Array, p_makeup_cards: int, animate: bool = true) -> void:
	streak = p_streak
	total_days = p_total
	best_streak = p_best
	slots = p_slots
	makeup_cards = p_makeup_cards
	checked_in_week = 0
	checked_today = false
	for s in slots:
		if bool(s.get("checked", false)):
			checked_in_week += 1
		if bool(s.get("is_today", false)) and bool(s.get("checked", false)):
			checked_today = true

	_layout_children()

	if _flame_tween != null and _flame_tween.is_valid():
		_flame_tween.kill()
	var target_scale: float = 0.8 + checked_in_week * 0.05
	var target_glow_s: float = 0.8 + checked_in_week * 0.06
	var target_glow_a: float = 0.4 + checked_in_week * 0.09
	var has_week := checked_in_week >= 7

	if not animate or reduced_motion:
		_fl_scale = target_scale
		_glow_scale = target_glow_s
		_glow_alpha = target_glow_a
		_strip_y = -streak * STRIP_H
		_week_badge_t = 1.0 if has_week else 0.0
		for b in _day_buttons:
			b.pop = 1.0
	else:
		_flame_tween = create_tween().set_parallel(true)
		_flame_tween.tween_property(self, "_fl_scale", target_scale, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_flame_tween.tween_property(self, "_glow_scale", target_glow_s, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_flame_tween.tween_property(self, "_glow_alpha", target_glow_a, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if _strip_tween != null and _strip_tween.is_valid():
			_strip_tween.kill()
		_strip_tween = create_tween()
		_strip_tween.tween_property(self, "_strip_y", -streak * STRIP_H, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if _week_tween != null and _week_tween.is_valid():
			_week_tween.kill()
		if has_week:
			_week_tween = create_tween()
			_week_tween.tween_property(self, "_week_badge_t", 1.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.12)
		else:
			_week_badge_t = 0.0

	for i in range(mini(7, slots.size())):
		var b: WeekDayButton = _day_buttons[i]
		b.slot = slots[i].duplicate(true)
		b.weekday_text = I18n.weekday_label(str(slots[i]["key"]))
		b.label_text = I18n.t("ci_today_tag") if bool(slots[i]["is_today"]) else (I18n.t("ci_makeup_day") % int(slots[i]["ago"])) if bool(slots[i]["can_makeup"]) else ""
		b.pop = 1.0
		b.disabled = not (bool(slots[i]["can_makeup"]))
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if b.disabled == false else Control.CURSOR_ARROW
		b.queue_redraw()

	_go_button.text = I18n.t("ci_checked_today") if checked_today else I18n.t("ci_do_today")
	_go_button.disabled = checked_today
	queue_redraw()


## 签到/补签成功瞬间触发：火苗 flare=1 并溅出火星、今日格 pop、数字滚动。
func celebrate_update(p_streak: int, p_total: int, p_best: int, p_slots: Array, p_makeup_cards: int, prev_streak: int, target_key: String) -> void:
	configure(p_streak, p_total, p_best, p_slots, p_makeup_cards, true)
	flare = 1.0
	# 今日格勾选对勾弹跳 (.u379-pop 0.45s cubic-bezier(.3,1.8,.5,1))
	for i in range(mini(7, slots.size())):
		var b: WeekDayButton = _day_buttons[i]
		if str(slots[i]["key"]) == target_key:
			b.pop = 0.3
			var tw := create_tween()
			tw.tween_property(b, "pop", 1.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			b.queue_redraw()
	_strip_y = -prev_streak * STRIP_H
	if _strip_tween != null and _strip_tween.is_valid():
		_strip_tween.kill()
	_strip_tween = create_tween()
	_strip_tween.tween_property(self, "_strip_y", -streak * STRIP_H, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _pop_curve(t: float) -> float:
	# 近似 cubic-bezier(.3,1.8,.5,1) 的强过冲
	return clampf(1.0 - pow(1.0 - t, 3.0) * cos(t * 4.2), 0.0, 1.15)


func _layout_children() -> void:
	var w := size.x
	if w < 100.0:
		w = custom_minimum_size.x
	var col_w := (w - 36.0) / 7.0
	for i in range(_day_buttons.size()):
		var b: Control = _day_buttons[i]
		b.position = Vector2(18.0 + i * col_w, 222.0)
		b.size = Vector2(col_w, 68.0)
	if _num_clip != null:
		_num_clip.position = Vector2(0, 170.0)
		_num_clip.size = Vector2(w, STRIP_H)
		_num_clip.queue_redraw()
	if _go_button != null:
		_go_button.position = Vector2((w - 212.0) * 0.5, 326.0)
		_go_button.size = Vector2(212.0, 42.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout_children()
		queue_redraw()


func _on_day_pressed(i: int) -> void:
	if i >= 0 and i < slots.size():
		day_slot_pressed.emit(str(slots[i]["key"]))


func _process(delta: float) -> void:
	_time += delta
	flare = maxf(0.0, flare - delta * 1.2)  # #379 每帧 -0.02（60fps ≈ -1.2/s）
	for i in range(_day_buttons.size()):
		var b: WeekDayButton = _day_buttons[i]
		if absf(b.pop - 1.0) > 0.005 or b.has_focus() or b.is_hovered():
			b.queue_redraw()
	if _num_clip != null:
		_num_clip.queue_redraw()
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	# 深色火焰卡片底（#3B1F0E → #170B05 纵向过渡）+ 项目矩形描边
	var bands := 36
	for i in range(bands):
		var y0 := h * i / float(bands)
		var y1 := h * (i + 1) / float(bands)
		var c := Color("#3B1F0E").lerp(Color("#170B05"), float(i) / float(bands - 1))
		draw_rect(Rect2(0, y0, w, y1 - y0 + 1.0), c)
	draw_rect(Rect2(0, 0, w, h), UiKit.C_ORANGE_DARK, false, 2.0)

	var cx := w * 0.5
	var base_screen := Vector2(cx, 158.0)

	# .u379-glow 暖光晕
	for gi in range(8, 0, -1):
		var r := (70.0 + gi * 10.0) * _glow_scale
		var a := _glow_alpha * 0.028 * (9 - gi)
		draw_circle(Vector2(cx, base_screen.y - 68.0 * _fl_scale), r, Color(1.0, 0.573, 0.169, a))

	# 三层火苗（含外发光）
	for li in range(3):
		var poly := _flame_polygon(li)
		if poly.size() < 3:
			continue
		if Geometry2D.triangulate_polygon(poly).is_empty():
			poly = Geometry2D.convex_hull(poly)
			if poly.size() < 3:
				continue
		if li == 0:
			var glow_poly := PackedVector2Array()
			for p in poly:
				glow_poly.append(base_screen + (p - base_screen) * 1.12)
			draw_colored_polygon(glow_poly, Color(1.0, 0.431, 0.157, 0.13))
		var colors := PackedColorArray()
		var g: Array = GRADS[li]
		for p in poly:
			var u: float = clampf((base_screen.y - p.y) / maxf(1.0, float(LAYERS[li]["h"]) * _fl_scale), 0.0, 1.0)
			var col: Color
			if li == 0 and u < float(g[3]):
				col = (g[0] as Color).lerp(g[1], u / maxf(0.01, float(g[3])))
			else:
				col = (g[1] as Color).lerp(g[2], clampf((u - float(g[3])) / maxf(0.001, 1.0 - float(g[3])), 0.0, 1.0)) if li == 0 else (g[0] as Color).lerp(g[1], u)
			colors.append(col)
		draw_polygon(poly, colors)

	# 火星粒子 (.u379-sp)
	if not reduced_motion:
		var now := _time
		for k in range(_sparks.size()):
			var p: Dictionary = _sparks[k]
			var on := k < mini(7, 2 + int(round(checked_in_week * 0.7 + flare * 3.0)))
			if float(p["t0"]) < 0.0 or now - float(p["t0"]) > float(p["life"]):
				if not on:
					p["t0"] = -1.0
					continue
				p["t0"] = now + randf() * 0.6
				p["life"] = 0.9 + randf() * 0.7
				p["x"] = (randf() - 0.5) * 30.0
				p["dx"] = (randf() - 0.5) * 30.0
				p["r"] = 1.0 + randf() * 1.6
				p["life_total"] = float(p["life"]) + 0.6
			var elapsed := now - float(p["t0"])
			if elapsed < 0.0:
				continue
			var q := elapsed / float(p["life"])
			if q > 1.0:
				continue
			var sx: float = cx + (float(p["x"]) + float(p["dx"]) * q + sin(q * 9.0 + k) * 3.0) * _fl_scale
			var sy: float = base_screen.y + (-70.0 - q * 80.0) * _fl_scale
			var sr: float = float(p["r"]) * (1.0 - q)
			if sr > 0.1:
				draw_circle(Vector2(sx, sy), sr, Color(1.0, 0.816, 0.541, 1.0 - q))

	var font := UiKit.bold_font()

	# 满周徽章 (.u379-bd)
	if _week_badge_t > 0.001:
		var bt := _week_badge_t
		var bw := 112.0
		var bh := 26.0
		var bpos := Vector2(w - bw - 16.0, 16.0)
		draw_set_transform(bpos + Vector2(bw * 0.5, bh * 0.5), deg_to_rad(-10.0 + 16.0 * bt), Vector2.ONE * (0.5 + 0.5 * bt))
		draw_rect(Rect2(-bw * 0.5, -bh * 0.5, bw, bh), Color(1.0, 0.831, 0.231, clampf(bt * 1.3, 0.0, 1.0)))
		var btxt := I18n.t("ci_full_week")
		var bfs := 11
		var btw := font.get_string_size(btxt, HORIZONTAL_ALIGNMENT_LEFT, -1, bfs).x
		draw_string(font, Vector2(-btw * 0.5, 4.0), btxt, HORIZONTAL_ALIGNMENT_LEFT, -1, bfs, Color("#3B1F0E"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _flame_polygon(li: int) -> PackedVector2Array:
	var L: Dictionary = LAYERS[li]
	var t: float = 0.0 if reduced_motion else _time
	var w: float = float(L["w"]) * (1.0 + flare * 0.08)
	var h: float = float(L["h"]) * (1.0 + flare * 0.2)
	var ph: float = float(L["ph"])
	var sw_fac: float = float(L["sw"])
	var cx := size.x * 0.5
	var base_y := 158.0

	var sw := func(f: float) -> float:
		return (sin(t * 1.7 + ph) * 0.6 + sin(t * 2.9 + ph * 2.0) * 0.4) * h * 0.13 * sw_fac * pow(f, 1.5)

	var r_pts: Array = []
	var l_pts: Array = []
	for q in PRO:
		var f: float = q[0]
		var y: float = BASE_Y - f * h
		var x: float = q[1] * w
		var s0: float = sw.call(f)
		r_pts.append(Vector2(FLAME_CX + x + s0 + sin(t * 6.1 + f * 7.0 + ph) * w * 0.07 * f, y))
		l_pts.push_front(Vector2(FLAME_CX - x + s0 - sin(t * 5.3 + f * 6.0 + ph + 2.0) * w * 0.07 * f, y))
	var tip_s: float = float(sw.call(1.0))
	var tip := Vector2(FLAME_CX + tip_s + sin(t * 4.3 + ph) * w * 0.12, BASE_Y - h * (1.0 + sin(t * 5.2 + ph) * 0.035))
	var P: Array = [Vector2(FLAME_CX, BASE_Y)]
	P.append_array(r_pts)
	P.append(tip)
	P.append_array(l_pts)

	var n := P.size()
	var out := PackedVector2Array()
	for i in range(n):
		var a: Vector2 = P[(i - 1 + n) % n]
		var b: Vector2 = P[i]
		var c: Vector2 = P[(i + 1) % n]
		var e: Vector2 = P[(i + 2) % n]
		var c1 := b + (c - a) / 6.0
		var c2 := c - (e - b) / 6.0
		var steps := 7
		for s in range(steps):
			var u := float(s) / float(steps)
			var mt := 1.0 - u
			var p := b * (mt * mt * mt) + c1 * (3.0 * mt * mt * u) + c2 * (3.0 * mt * u * u) + c * (u * u * u)
			# 相对 50% 96% 锚点缩放
			var local := Vector2(p.x - FLAME_CX, p.y - BASE_Y) * _fl_scale
			out.append(Vector2(cx + local.x, base_y + local.y))
	return out
