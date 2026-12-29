extends Control
## 主菜单背景 v2.4「方核 · Square Core」：奶油底 + 点阵网格 + 深色方核装置舱。
## 舱内是慢速反向转动的错位方框光圈、沿方形轨道绕行的小方块与悬浮主角，无任何说明文字。
## 保留原版的角色轻互动（点击主角跳一下、8 色机械键色票一键换主题）与 _hop_state 接口。

signal hero_poked
signal swatch_picked(char_id: String)

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Characters = preload("res://scripts/data/CharacterCatalog.gd")

var show_hero := true
var animate_hero := true
var interactive_showcase := false
var show_precision := false
var reduced_motion := false

var _time := 0.0
var _manual_jump_t := -1.0
var _land_squash := 0.0
var _pulse := 0.0
var _ring_nudge := 0.0
var _ring_nudge_target := 0.0
var _hover_swatch := -1
var _swatch_rects: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS if interactive_showcase else Control.MOUSE_FILTER_IGNORE
	set_process(true)
	resized.connect(queue_redraw)
	queue_redraw()


func _process(delta: float) -> void:
	if not reduced_motion and animate_hero:
		_time += delta
	if _manual_jump_t >= 0.0:
		_manual_jump_t += delta
		if _manual_jump_t >= 0.86:
			_manual_jump_t = -1.0
			_land_squash = 1.0
	if _land_squash > 0.0:
		_land_squash = maxf(0.0, _land_squash - delta * 5.5)
	_pulse = move_toward(_pulse, 0.0, delta * 2.4)
	_ring_nudge = lerpf(_ring_nudge, _ring_nudge_target, minf(1.0, delta * 12.0))
	queue_redraw()


func pulse_core(strength: float = 1.0, dir_x: float = 0.0) -> void:
	_pulse = maxf(_pulse, strength)
	_ring_nudge_target = dir_x * 0.16


func _core_center() -> Vector2:
	return Vector2(size.x * 0.745, size.y * 0.46)


func _hop_state() -> Dictionary:
	var c := _core_center()
	var ground_ref := c.y + 34.0
	if reduced_motion:
		return {"x": c.x, "y": ground_ref, "rot": 0.0, "air": false, "h": 0.0}
	if _manual_jump_t >= 0.0:
		var u := clampf(_manual_jump_t / 0.86, 0.0, 1.0)
		var mh := 4.0 * 112.0 * u * (1.0 - u)
		return {"x": c.x, "y": ground_ref - 5.0 - mh, "rot": TAU * u, "air": u < 0.98, "h": mh}
	var lift := 5.0 + sin(_time * 2.1) * 4.5
	return {"x": c.x, "y": ground_ref - lift, "rot": sin(_time * 1.3) * 0.045, "air": true, "h": lift}


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(0, 0, w, h), UiKit.C_BG)

	if not show_hero:
		# 选关等子界面沿用干净的原版奶油底，不抢卡片可读性
		draw_rect(Rect2(w * 0.56, 0, w * 0.44, h), UiKit.C_ACCENT_PALE)
		var ground_y0 := h - 64.0
		draw_rect(Rect2(0, ground_y0, w, 64), UiKit.C_SLATE)
		draw_rect(Rect2(0, ground_y0, w, 8), UiKit.C_SLATE_LIGHT)
		draw_rect(Rect2(0, ground_y0, w, 2), UiKit.C_ORANGE)
		return

	# 右侧暖色场与低对比点阵（纯几何纹理，丰富但不喧闹）
	draw_rect(Rect2(w * 0.565, 0, w * 0.435, h), Color(UiKit.C_ACCENT_PALE.r, UiKit.C_ACCENT_PALE.g, UiKit.C_ACCENT_PALE.b, 0.42))
	var dot_col := Color(UiKit.C_SLATE.r, UiKit.C_SLATE.g, UiKit.C_SLATE.b, 0.055)
	var dx := w * 0.58
	while dx < w - 36.0:
		var dy := 36.0
		while dy < h - 110.0:
			draw_rect(Rect2(dx, dy, 2, 2), dot_col)
			dy += 28.0
		dx += 28.0

	var c := _core_center()
	# 舱体外后方的大色块错位层
	draw_rect(Rect2(c.x - 118.0, c.y - 238.0, 392.0, 392.0), UiKit.C_ACCENT_PALE)
	draw_rect(Rect2(c.x - 118.0, c.y - 238.0, 392.0, 392.0), UiKit.C_ACCENT_PALE_2, false, 2.0)
	draw_rect(Rect2(c.x - 250.0, c.y - 212.0, 34.0, 34.0), UiKit.C_ACCENT_PALE_2)
	draw_rect(Rect2(c.x + 204.0, c.y - 196.0, 14.0, 14.0), Color(UiKit.C_TEAL.r, UiKit.C_TEAL.g, UiKit.C_TEAL.b, 0.8))

	# 深色方核舱体 + 硬投影
	var hsz := 318.0
	var hp := Vector2(c.x - hsz * 0.5, c.y - hsz * 0.5)
	draw_rect(Rect2(hp.x + 12.0, hp.y + 12.0, hsz, hsz), UiKit.C_ACCENT_PALE_2)
	draw_rect(Rect2(hp.x, hp.y, hsz, hsz), UiKit.C_SLATE_DARK)
	draw_rect(Rect2(hp.x, hp.y, hsz, 3.0), UiKit.C_SLATE_LIGHT)
	draw_rect(Rect2(hp.x, hp.y + hsz - 4.0, hsz, 4.0), UiKit.C_ORANGE)

	# 外沿四角橙色刻度标
	var tick := 16.0
	for corner in [Vector2(hp.x + 9, hp.y + 9), Vector2(hp.x + hsz - 9, hp.y + 9), Vector2(hp.x + 9, hp.y + hsz - 9), Vector2(hp.x + hsz - 9, hp.y + hsz - 9)]:
		var sx := 1.0 if corner.x < c.x else -1.0
		var sy := 1.0 if corner.y < c.y else -1.0
		draw_rect(Rect2(minf(corner.x, corner.x + sx * tick), corner.y - 1, tick, 2), UiKit.C_ORANGE)
		draw_rect(Rect2(corner.x - 1, minf(corner.y, corner.y + sy * tick), 2, tick), UiKit.C_ORANGE)

	# 内腔（深墨蓝，衬托发光橙色主角）
	var m := 22.0
	var ins := hsz - m * 2.0
	draw_rect(Rect2(hp.x + m, hp.y + m, ins, ins), Color("#16202C"))

	# 内腔微弱方格网
	var gc := Color(1, 1, 1, 0.035)
	for r in [112.0, 74.0, 36.0]:
		draw_rect(Rect2(c.x - r, c.y - r, r * 2.0, r * 2.0), gc, false, 1.0)

	_draw_core_rings(c)
	_draw_orbit_squares(c)
	_draw_pedestal(c)

	# 主角（悬浮 + 点击翻转跳）
	var st := _hop_state()
	var height: float = float(st["h"])
	var sq_scale := Vector2.ONE
	if _land_squash > 0.0 and not reduced_motion:
		sq_scale = Vector2(1.0 + 0.13 * _land_squash, 1.0 - 0.11 * _land_squash)

	# 磁悬浮光晕
	var glow_a := clampf(0.26 - height * 0.0012, 0.06, 0.26)
	var glow_w := 76.0 - clampf(height, 0.0, 100.0) * 0.22
	draw_rect(Rect2(c.x - glow_w * 0.5, c.y + 78.0, glow_w, 5.0), Color(UiKit.C_TEAL.r, UiKit.C_TEAL.g, UiKit.C_TEAL.b, glow_a))

	draw_set_transform(Vector2(float(st["x"]), float(st["y"])), float(st["rot"]), sq_scale)
	draw_rect(Rect2(-46, -44, 92, 90), Color(0, 0, 0, 0.28))
	draw_rect(Rect2(-46, -46, 92, 92), UiKit.C_ORANGE_DARK)
	draw_rect(Rect2(-39, -39, 78, 78), UiKit.C_ORANGE)
	draw_rect(Rect2(-30, -30, 15, 15), UiKit.C_ORANGE_LIGHT)
	draw_rect(Rect2(-22, -3, 12, 25), Color("#2A1A12"))
	draw_rect(Rect2(10, -3, 12, 25), Color("#2A1A12"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 舱内无文字几何读数：左上三枚 LED，右下十字准星
	var led_x := hp.x + m + 12.0
	var led_y := hp.y + m + 12.0
	var leds := [UiKit.C_TEAL, UiKit.C_ORANGE, UiKit.C_YELLOW]
	for i in range(3):
		var on := (_pulse > 0.15 and i == int(_pulse * 9.0) % 3) or (i == 0 and _pulse <= 0.15)
		var lc: Color = leds[i]
		draw_rect(Rect2(led_x + float(i) * 14.0, led_y, 8, 8), lc if on else Color(lc.r, lc.g, lc.b, 0.25))

	var cr := Vector2(hp.x + hsz - m - 18.0, hp.y + hsz - m - 18.0)
	draw_rect(Rect2(cr.x - 7, cr.y - 1, 14, 2), Color(1, 1, 1, 0.28))
	draw_rect(Rect2(cr.x - 1, cr.y - 7, 2, 14), Color(1, 1, 1, 0.28))

	if interactive_showcase:
		_draw_swatches()


func _draw_core_rings(c: Vector2) -> void:
	# 主角背后斜 45° 的柔光方框（反向慢转，丰富舱内纵深）
	draw_set_transform(c, PI * 0.25 - _time * 0.04)
	draw_rect(Rect2(-54, -54, 108, 108), Color(UiKit.C_ORANGE.r, UiKit.C_ORANGE.g, UiKit.C_ORANGE.b, 0.10), false, 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 外环：四角 L 括号，慢速正转
	var a1 := _time * 0.09 + _ring_nudge + _pulse * 0.18
	draw_set_transform(c, a1)
	var col1 := Color(UiKit.C_ORANGE.r, UiKit.C_ORANGE.g, UiKit.C_ORANGE.b, 0.78 + 0.2 * _pulse)
	_draw_corner_frame(108.0, 32.0, 3.5, col1)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 中环：四边中点短线段，慢速反转
	var a2 := -_time * 0.12 + _ring_nudge * 0.6
	draw_set_transform(c, a2)
	var col2 := Color(UiKit.C_TEAL.r, UiKit.C_TEAL.g, UiKit.C_TEAL.b, 0.78 + 0.2 * _pulse)
	var hs := 84.0
	draw_rect(Rect2(-30, -hs - 1.5, 60, 3.0), col2)
	draw_rect(Rect2(-30, hs - 1.5, 60, 3.0), col2)
	draw_rect(Rect2(-hs - 1.5, -30, 3.0, 60), col2)
	draw_rect(Rect2(hs - 1.5, -30, 3.0, 60), col2)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 内环：16 枚微小方点刻度，极慢顺转
	var a3 := _time * 0.05
	draw_set_transform(c, a3)
	var col3 := Color(1, 0.96, 0.88, 0.20)
	var r3 := 62.0
	for i in range(4):
		for k in range(1, 4):
			var t := lerpf(-r3, r3, float(k) / 4.0)
			if i == 0:
				draw_rect(Rect2(t - 2, -r3 - 2, 4, 4), col3)
			elif i == 1:
				draw_rect(Rect2(r3 - 2, t - 2, 4, 4), col3)
			elif i == 2:
				draw_rect(Rect2(t - 2, r3 - 2, 4, 4), col3)
			else:
				draw_rect(Rect2(-r3 - 2, t - 2, 4, 4), col3)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_corner_frame(half: float, arm: float, thick: float, col: Color) -> void:
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var cx: float = float(sx) * half
			var cy: float = float(sy) * half
			var x0: float = cx - arm if float(sx) > 0.0 else cx
			var y0: float = cy - arm if float(sy) > 0.0 else cy
			draw_rect(Rect2(x0, cy - thick * 0.5, arm, thick), col)
			draw_rect(Rect2(cx - thick * 0.5, y0, thick, arm), col)


func _square_path_point(u: float, half: float) -> Vector2:
	var t := fmod(u, 1.0) * 4.0
	var seg := int(floor(t))
	var f := t - float(seg)
	match seg:
		0:
			return Vector2(lerpf(-half, half, f), -half)
		1:
			return Vector2(half, lerpf(-half, half, f))
		2:
			return Vector2(lerpf(half, -half, f), half)
		_:
			return Vector2(-half, lerpf(half, -half, f))


func _draw_orbit_squares(c: Vector2) -> void:
	for i in range(3):
		var u := _time * 0.055 + float(i) / 3.0
		var p := _square_path_point(u, 108.0)
		var rot: float = 0.0 if reduced_motion else (floor(fmod(u, 1.0) * 4.0) * 0.12)
		draw_set_transform(c + p, rot)
		draw_rect(Rect2(-6, -6, 12, 12), UiKit.C_YELLOW_DARK)
		draw_rect(Rect2(-4.5, -4.5, 9, 9), UiKit.C_YELLOW)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_pedestal(c: Vector2) -> void:
	var by := c.y + 82.0
	draw_rect(Rect2(c.x - 48.0, by + 3.0, 96.0, 16.0), Color("#0E151E"))
	draw_rect(Rect2(c.x - 45.0, by, 90.0, 15.0), UiKit.C_SLATE)
	draw_rect(Rect2(c.x - 45.0, by, 90.0, 3.0), UiKit.C_TEAL)
	for i in range(3):
		draw_rect(Rect2(c.x - 24.0 + float(i) * 18.0, by + 7.0, 8, 4), UiKit.C_ORANGE if i == 1 else UiKit.C_SLATE_LIGHT)


func _draw_swatches() -> void:
	var chars := Characters.CHARACTERS
	var n := chars.size()
	var gap := 44.0
	var total_w := float(n - 1) * gap + 22.0
	var cx := _core_center().x
	var x0 := cx - total_w * 0.5
	var y := _core_center().y + 258.0

	_swatch_rects.clear()
	for i in range(n):
		var ch: Dictionary = chars[i]
		var id := str(ch["id"])
		var col: Color = ch["color"]
		var selected := id == GameManager.character_id
		var lifted := 2.0 if (_hover_swatch == i or selected) else 0.0
		var r := Rect2(x0 + float(i) * gap, y - lifted, 22, 22)
		_swatch_rects.append({"rect": Rect2(x0 + float(i) * gap - 6, y - 8, 34, 38), "id": id})

		# 机械键帽底座（位置固定不动，仅键面下沉/抬起）
		draw_rect(Rect2(r.position.x - 3.0, y - 3.0, 28, 29), UiKit.C_CREAM)
		draw_rect(Rect2(r.position.x - 3.0, y - 3.0, 28, 29), Color(UiKit.C_SLATE.r, UiKit.C_SLATE.g, UiKit.C_SLATE.b, 0.2), false, 1.0)
		draw_rect(Rect2(r.position.x, y + 2.0, 22, 22), UiKit.C_SLATE_DARK)
		draw_rect(r, col)
		draw_rect(Rect2(r.position.x, r.position.y, 22, 3), Color(1, 1, 1, 0.28))

		if selected:
			_draw_swatch_brackets(Rect2(r.position.x - 7, y - 7, 36, 36), UiKit.C_ORANGE)

	# 色票行两侧的纯几何方括号，无提示文字
	var bc := Color(UiKit.C_SLATE.r, UiKit.C_SLATE.g, UiKit.C_SLATE.b, 0.32)
	var lx := x0 - 22.0
	var rx := x0 + total_w + 18.0
	draw_rect(Rect2(lx, y - 2, 2, 26), bc)
	draw_rect(Rect2(lx, y - 2, 8, 2), bc)
	draw_rect(Rect2(lx, y + 22, 8, 2), bc)
	draw_rect(Rect2(rx, y - 2, 2, 26), bc)
	draw_rect(Rect2(rx - 6, y - 2, 8, 2), bc)
	draw_rect(Rect2(rx - 6, y + 22, 8, 2), bc)


func _draw_swatch_brackets(rect: Rect2, col: Color) -> void:
	var l := 8.0
	for corner in [rect.position, Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y), rect.end]:
		var sx := 1.0 if corner.x < rect.get_center().x else -1.0
		var sy := 1.0 if corner.y < rect.get_center().y else -1.0
		draw_rect(Rect2(minf(corner.x, corner.x + sx * l), corner.y - 1, l, 2), col)
		draw_rect(Rect2(corner.x - 1, minf(corner.y, corner.y + sy * l), 2, l), col)


func _gui_input(event: InputEvent) -> void:
	if not interactive_showcase:
		return
	if event is InputEventMouseMotion:
		var mp := (event as InputEventMouseMotion).position
		var nh := -1
		for i in range(_swatch_rects.size()):
			if (_swatch_rects[i]["rect"] as Rect2).has_point(mp):
				nh = i
				break
		if nh != _hover_swatch:
			_hover_swatch = nh
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos := (event as InputEventMouseButton).position
		for sw in _swatch_rects:
			if (sw["rect"] as Rect2).has_point(pos):
				swatch_picked.emit(str(sw["id"]))
				pulse_core(1.0, 0.4)
				accept_event()
				return
		var st := _hop_state()
		var hero_rect := Rect2(Vector2(float(st["x"]), float(st["y"])) - Vector2(54, 54), Vector2(108, 108))
		if hero_rect.has_point(pos):
			_manual_jump_t = 0.0 if not reduced_motion else -1.0
			pulse_core(1.0, 0.0)
			hero_poked.emit()
			queue_redraw()
			accept_event()
