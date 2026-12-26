# Lucian UX/UI Prompt #093 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#093
extends Control
## Lucian #093 Celebration confetti 的 Godot 4 移植：
## 90 片彩色纸屑自顶部/指定点向上扇形喷射（-PI/2 ± 0.95 rad，初速 380~800），
## 重力 900、阻尼 0.985、旋转与翻面缩放、1.6~2.5s 生命周期内淡出，全部落地后自动清理。

var reduced_motion := false
var _pieces: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(false)


func burst(origin: Vector2 = Vector2(-1, -1)) -> void:
	if reduced_motion:
		return
	var w := size.x if size.x > 10.0 else 1280.0
	var h := size.y if size.y > 10.0 else 720.0
	var ox := w * 0.5 if origin.x < 0.0 else origin.x
	var oy := 190.0 if origin.y < 0.0 else origin.y
	var cols := ["#22C3A6", "#10B981", "#FFB547", "#FF6B8B", "#7B61FF", "#3D8BFF"]
	for i in range(90):
		var a := -PI * 0.5 + (randf() - 0.5) * 1.9
		var v := 380.0 + randf() * 420.0
		_pieces.append({
			"x": ox + (randf() - 0.5) * 40.0,
			"y": oy,
			"vx": cos(a) * v,
			"vy": sin(a) * v,
			"r": randf() * 6.0,
			"vr": (randf() - 0.5) * 14.0,
			"w": 5.0 + randf() * 5.0,
			"h": 8.0 + randf() * 6.0,
			"col": Color(cols[i % cols.size()]),
			"t": 0.0,
			"life": 1.6 + randf() * 0.9,
		})
	visible = true
	set_process(true)


func clear() -> void:
	_pieces.clear()
	queue_redraw()
	set_process(false)


func _process(delta: float) -> void:
	var dt := minf(0.033, delta)
	var drag := pow(0.985, dt * 60.0)
	var alive := 0
	for p in _pieces:
		p["t"] = float(p["t"]) + dt
		if float(p["t"]) > float(p["life"]) or float(p["y"]) > size.y + 20.0:
			continue
		alive += 1
		p["vy"] = float(p["vy"]) + 900.0 * dt
		p["vx"] = float(p["vx"]) * drag
		p["vy"] = float(p["vy"]) * drag
		p["x"] = float(p["x"]) + float(p["vx"]) * dt
		p["y"] = float(p["y"]) + float(p["vy"]) * dt
		p["r"] = float(p["r"]) + float(p["vr"]) * dt
	if alive == 0:
		_pieces.clear()
		set_process(false)
	queue_redraw()


func _draw() -> void:
	for p in _pieces:
		var t: float = float(p["t"])
		var life: float = float(p["life"])
		if t > life:
			continue
		var col: Color = p["col"]
		col.a = minf(1.0, (life - t) / 0.4)
		var flip := cos(t * 9.0 + float(p["w"]))
		draw_set_transform(Vector2(float(p["x"]), float(p["y"])), float(p["r"]), Vector2(1.0, flip))
		var w: float = float(p["w"])
		var h: float = float(p["h"])
		draw_rect(Rect2(-w * 0.5, -h * 0.5, w, h), col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
