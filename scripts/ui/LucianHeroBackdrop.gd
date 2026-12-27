# <!-- Lucian UX/UI Prompt #226 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#226 -->
extends Control
## 移植 Lucian #226 Grid-beam hero background：
## 深色舞台 + 34px 细网格（中心径向渐隐）+ 沿网格线滑行的三色光束（拖尾渐隐、头部亮点）
## + 鼠标位置 90px 半径内的网格点亮效果。颜色映射到项目动态主题强调色与青/金辅助色。

const UiKit = preload("res://scripts/ui/UiKit.gd")

var reduced_motion := false
var grid_step := 34.0
var ptr := Vector2(-200, -200)
var has_override_ptr := false
var override_ptr := Vector2.ZERO
var _beams: Array = []
var _acc := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	for i in range(4):
		_spawn_beam()
		if i < _beams.size():
			var b: Dictionary = _beams[i]
			b["p"] = (size.y if bool(b["v"]) else size.x) * (0.2 + float(i) * 0.18)


func _spawn_beam() -> void:
	if _beams.size() >= 9 or size.x < 10.0:
		return
	var v := randf() < 0.5
	var span := size.x if v else size.y
	var lines := maxi(1, int(floor(span / grid_step)) - 1)
	var line := (1 + (randi() % lines)) * grid_step - 1.0
	var dir := 1.0 if randf() < 0.5 else -1.0
	var p := -60.0 if dir > 0.0 else span + 60.0
	_beams.append({
		"v": v, "l": line, "p": p, "d": dir,
		"sp": 110.0 + randf() * 90.0, "len": 50.0 + randf() * 40.0,
		"ci": randi() % 3,
	})


func _beam_color(ci: int) -> Color:
	if ci == 0:
		return UiKit.C_ORANGE
	if ci == 1:
		return UiKit.C_TEAL
	return Color("#FFD166")


func _process(delta: float) -> void:
	if reduced_motion:
		queue_redraw()
		return
	var dt := minf(0.05, delta)
	# 鼠标在舞台内时点亮周围网格
	if has_override_ptr:
		ptr = override_ptr
	elif get_global_rect().has_point(get_global_mouse_position()):
		ptr = get_local_mouse_position()
	else:
		ptr = Vector2(-200, -200)

	_acc += dt
	if _acc > 0.42:
		_acc = 0.0
		_spawn_beam()
	var alive: Array = []
	for b in _beams:
		b["p"] = float(b["p"]) + float(b["d"]) * float(b["sp"]) * dt
		var lim := (size.y if bool(b["v"]) else size.x) + 70.0
		var p := float(b["p"])
		if (float(b["d"]) > 0.0 and p < lim) or (float(b["d"]) < 0.0 and p > -70.0):
			alive.append(b)
	_beams = alive
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var bg := Color("#0D1420")
	draw_rect(Rect2(0, 0, w, h), bg)

	# 中央柔和环境光（多层半透明矩形近似径向光晕）
	var glow_c := Vector2(w * 0.5, h * 0.44)
	for gi in range(5, 0, -1):
		var f := float(gi) / 5.0
		var gw := w * 0.42 * f
		var gh := h * 0.55 * f
		draw_rect(Rect2(glow_c.x - gw * 0.5, glow_c.y - gh * 0.5, gw, gh), Color(UiKit.C_ORANGE.r, UiKit.C_ORANGE.g, UiKit.C_ORANGE.b, 0.028 * (1.1 - f)), false, 0)

	# 细网格线（34px，alpha .07）
	var base_col := Color(1, 1, 1, 0.055)
	var n_v := int(floor(w / grid_step))
	for i in range(1, n_v):
		var x := i * grid_step - 1.0
		draw_line(Vector2(x, 0), Vector2(x, h), base_col, 1.0)
	var n_h := int(floor(h / grid_step))
	for j in range(1, n_h):
		var y := j * grid_step - 1.0
		draw_line(Vector2(0, y), Vector2(w, y), base_col, 1.0)

	# 鼠标周围网格点亮（90px 半径径向衰减，近似 .u226-gl mask）
	if ptr.x > -100.0 and not reduced_motion:
		var accent := UiKit.C_ORANGE
		var rad := 90.0
		var k0 := maxi(1, int(floor((ptr.x - rad) / grid_step)))
		var k1 := mini(n_v - 1, int(ceil((ptr.x + rad) / grid_step)))
		for i in range(k0, k1 + 1):
			var x := i * grid_step - 1.0
			var seg_n := 18
			for s in range(seg_n):
				var y0 := maxf(0.0, ptr.y - rad + (2.0 * rad) * float(s) / seg_n)
				var y1 := maxf(0.0, ptr.y - rad + (2.0 * rad) * float(s + 1) / seg_n)
				var mid := Vector2(x, (y0 + y1) * 0.5)
				var d := mid.distance_to(ptr)
				if d < rad:
					var a := pow(1.0 - d / rad, 1.6) * 0.55
					draw_line(Vector2(x, y0), Vector2(x, y1), Color(accent.r, accent.g, accent.b, a), 1.2)
		var j0 := maxi(1, int(floor((ptr.y - rad) / grid_step)))
		var j1 := mini(n_h - 1, int(ceil((ptr.y + rad) / grid_step)))
		for j in range(j0, j1 + 1):
			var y := j * grid_step - 1.0
			var seg_n := 18
			for s in range(seg_n):
				var x0 := maxf(0.0, ptr.x - rad + (2.0 * rad) * float(s) / seg_n)
				var x1 := maxf(0.0, ptr.x - rad + (2.0 * rad) * float(s + 1) / seg_n)
				var mid := Vector2((x0 + x1) * 0.5, y)
				var d := mid.distance_to(ptr)
				if d < rad:
					var a := pow(1.0 - d / rad, 1.6) * 0.55
					draw_line(Vector2(x0, y), Vector2(x1, y), Color(accent.r, accent.g, accent.b, a), 1.2)

	# 滑行光束（10 段渐隐拖尾 + 端部亮块）
	if not reduced_motion:
		for b in _beams:
			var l := float(b["l"])
			var p := float(b["p"])
			var d := float(b["d"])
			var blen := float(b["len"])
			var col := _beam_color(int(b["ci"]))
			var p_tail := p - d * blen
			for seg in range(10):
				var t0 := float(seg) / 10.0
				var t1 := float(seg + 1) / 10.0
				var a0 := lerpf(p_tail, p, t0)
				var a1 := lerpf(p_tail, p, t1)
				var alpha := pow(t1, 1.8) * 0.95
				var c := Color(col.r, col.g, col.b, alpha)
				if bool(b["v"]):
					draw_line(Vector2(l, a0), Vector2(l, a1), c, 1.8)
				else:
					draw_line(Vector2(a0, l), Vector2(a1, l), c, 1.8)
			# 头部亮点（外圈柔光 + 亮核矩形）
			draw_rect(Rect2((Vector2(l - 5, p - 5) if bool(b["v"]) else Vector2(p - 5, l - 5)), Vector2(10, 10)), Color(col.r, col.g, col.b, 0.28))
			draw_rect(Rect2((Vector2(l - 2, p - 2) if bool(b["v"]) else Vector2(p - 2, l - 2)), Vector2(4, 4)), col.lightened(0.35))

	# 外边框
	draw_rect(Rect2(0, 0, w, h), Color("#26364C"), false, 1.5)
