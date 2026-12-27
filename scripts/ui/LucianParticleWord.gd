# <!-- Lucian UX/UI Prompt #378 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#378 -->
extends Control
## 移植 Lucian #378 Particles that form words：
## 数百个方块微粒从四散状态以弹簧（k=38, c=7.5）聚成文字；鼠标靠近在 60px 半径内推开微粒，
## 离开后回弹；点击在词表间切换并施加 ±130 随机冲量（对应原 (rand-0.5)*260）。
## 字体像素靶点由离屏 SubViewport 采样生成；粒子绘制为几何小方块以贴合游戏矩形风格。

const UiKit = preload("res://scripts/ui/UiKit.gd")

signal word_switched(word: String)

@export var words: Array = ["ORANGE ROLL", "JUMP HIGH", "ROLL ON"]
var font_size := 92.0
var particle_count := 820
var reduced_motion := false
var ptr := Vector2.ZERO
var ptr_active := false
var has_override_ptr := false
var override_ptr := Vector2.ZERO
var wi := 0

var _pts: Array = []   # [{x,y,vx,vy,tx,ty,on,tint}]
var _targets_cache := {}
var _ready_done := false
var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_font = UiKit.bold_font()
	_init_particles()
	call_deferred("_assign_async", 0)
	GameManager.theme_changed.connect(queue_redraw)


func _init_particles() -> void:
	_pts.clear()
	for i in range(particle_count):
		_pts.append({
			"x": randf() * size.x, "y": randf() * size.y,
			"vx": 0.0, "vy": 0.0, "tx": size.x * 0.5, "ty": size.y * 0.5,
			"on": true, "tint": randf(),
		})


func _raster_targets(word: String) -> PackedVector2Array:
	var key := "%s_%d_%d_%d" % [word, int(size.x), int(size.y), int(font_size)]
	if _targets_cache.has(key):
		return _targets_cache[key]
	var out := PackedVector2Array()
	if size.x < 40.0 or size.y < 40.0:
		# 尺寸未就绪时给出默认散点中心，后续 resized 重排
		return out

	# 无头渲染器无像素回读，直接使用内置 5x7 像素字形生成靶点（零等待同步完成）
	if DisplayServer.get_name() != "headless":
		var vp := SubViewport.new()
		vp.size = Vector2i(int(size.x), int(size.y))
		vp.transparent_bg = true
		vp.disable_3d = true
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(vp)

		var lbl := Label.new()
		lbl.text = word
		lbl.add_theme_font_override("font", _font)
		var fsz := font_size
		var tw := _font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, int(fsz)).x
		if tw > size.x * 0.80:
			fsz = fsz * (size.x * 0.80) / maxf(1.0, tw)
		lbl.add_theme_font_size_override("font_size", int(fsz))
		lbl.add_theme_color_override("font_color", Color.WHITE)
		lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		vp.add_child(lbl)

		# 等 3 个 process_frame 让 UPDATE_ALWAYS 渲染到目标纹理（不依赖 frame_post_draw）
		for i in range(3):
			await get_tree().process_frame
		var img := vp.get_texture().get_image()
		vp.queue_free()
		if img != null and not img.is_empty() and img.get_width() > 0:
			var step := 4
			for y in range(0, img.get_height(), step):
				for x in range(0, img.get_width(), step):
					if img.get_pixel(x, y).a > 0.5:
						out.append(Vector2(x, y))

	if out.size() < 30:
		# 兜底或无头模式：5x7 像素字形表（按目标画布自适应缩放）
		out = _bitmap_word_points(word)

	# Fisher-Yates 打乱目标点顺序（与原版一致）
	for k in range(out.size() - 1, 0, -1):
		var j := randi_range(0, k)
		var tmp := out[k]
		out[k] = out[j]
		out[j] = tmp
	_targets_cache[key] = out
	return out


const GLYPH_5X7 := {
	"A": ["01110","10001","10001","11111","10001","10001","10001"],
	"B": ["11110","10001","10001","11110","10001","10001","11110"],
	"C": ["01111","10000","10000","10000","10000","10000","01111"],
	"D": ["11110","10001","10001","10001","10001","10001","11110"],
	"E": ["11111","10000","10000","11110","10000","10000","11111"],
	"F": ["11111","10000","10000","11110","10000","10000","10000"],
	"G": ["01111","10000","10000","10111","10001","10001","01111"],
	"H": ["10001","10001","10001","11111","10001","10001","10001"],
	"I": ["11111","00100","00100","00100","00100","00100","11111"],
	"J": ["00111","00010","00010","00010","10010","10010","01100"],
	"K": ["10001","10010","10100","11000","10100","10010","10001"],
	"L": ["10000","10000","10000","10000","10000","10000","11111"],
	"M": ["10001","11011","10101","10101","10001","10001","10001"],
	"N": ["10001","11001","10101","10011","10001","10001","10001"],
	"O": ["01110","10001","10001","10001","10001","10001","01110"],
	"P": ["11110","10001","10001","11110","10000","10000","10000"],
	"Q": ["01110","10001","10001","10001","10101","10010","01101"],
	"R": ["11110","10001","10001","11110","10100","10010","10001"],
	"S": ["01111","10000","10000","01110","00001","00001","11110"],
	"T": ["11111","00100","00100","00100","00100","00100","00100"],
	"U": ["10001","10001","10001","10001","10001","10001","01110"],
	"V": ["10001","10001","10001","10001","10001","01010","00100"],
	"W": ["10001","10001","10001","10101","10101","11011","10001"],
	"X": ["10001","10001","01010","00100","01010","10001","10001"],
	"Y": ["10001","10001","01010","00100","00100","00100","00100"],
	"Z": ["11111","00001","00010","00100","01000","10000","11111"],
	"!": ["00100","00100","00100","00100","00100","00000","00100"],
	" ": ["00000","00000","00000","00000","00000","00000","00000"],
}


func _bitmap_word_points(word: String) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var chars := word.to_upper()
	var n := maxi(1, chars.length())
	# 每个字符 5 列 + 1 列间隔，总格宽 6n-1
	var grid_w := float(n * 6 - 1)
	var scale := minf((size.x * 0.80) / grid_w, (size.y * 0.72) / 7.0)
	scale = maxf(2.0, floor(scale))
	var block_w := grid_w * scale
	var block_h := 7.0 * scale
	var ox := (size.x - block_w) * 0.5
	var oy := (size.y - block_h) * 0.5
	# 以每个小格的中心像素作为粒子靶点
	for ci in range(n):
		var ch := chars[ci]
		var rows: Array = GLYPH_5X7.get(ch, GLYPH_5X7[" "])
		for r in range(7):
			var line: String = rows[r]
			for c in range(5):
				if line[c] == "1":
					var px := ox + (float(ci * 6 + c) + 0.5) * scale
					var py := oy + (float(r) + 0.5) * scale
					pts.append(Vector2(px, py))
	# 为达到接近 particle_count 的粒子密度，对每个亮格细分为 2x2 子点
	if scale >= 8.0 and pts.size() < 600:
		var dense := PackedVector2Array()
		for p in pts:
			var hs := scale * 0.24
			dense.append(p + Vector2(-hs, -hs))
			dense.append(p + Vector2(hs, -hs))
			dense.append(p + Vector2(-hs, hs))
			dense.append(p + Vector2(hs, hs))
		return dense
	return pts


func _assign_async(idx: int) -> void:
	if idx < 0 or idx >= words.size():
		return
	var targets: PackedVector2Array = await _raster_targets(str(words[idx]))
	if idx == wi:
		_apply_targets(targets)
	_ready_done = true


func _apply_targets(targets: PackedVector2Array) -> void:
	for i in range(_pts.size()):
		var p: Dictionary = _pts[i]
		if i < targets.size():
			p["tx"] = targets[i].x + randf_range(-0.75, 0.75)
			p["ty"] = targets[i].y + randf_range(-0.75, 0.75)
			p["on"] = true
		else:
			var a := randf() * TAU
			var r := minf(size.x, size.y) * (0.44 + randf() * 0.18)
			p["tx"] = size.x * 0.5 + cos(a) * r
			p["ty"] = size.y * 0.5 + sin(a) * r
			p["on"] = false
	queue_redraw()


func scatter_and_switch() -> void:
	wi = (wi + 1) % maxi(1, words.size())
	_burst_impulse()
	_assign_async(wi)
	word_switched.emit(str(words[wi]))


func replay_assemble() -> void:
	for p in _pts:
		p["x"] = randf() * size.x
		p["y"] = randf() * size.y
		p["vx"] = 0.0
		p["vy"] = 0.0
	_assign_async(wi)


func _burst_impulse() -> void:
	for p in _pts:
		p["vx"] = float(p["vx"]) + randf_range(-130.0, 130.0)
		p["vy"] = float(p["vy"]) + randf_range(-130.0, 130.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		scatter_and_switch()
		accept_event()


func _process(delta: float) -> void:
	if _pts.is_empty():
		return
	var dt := minf(0.033, delta)
	if has_override_ptr:
		ptr_active = override_ptr.x > -500.0
		ptr = override_ptr
	else:
		ptr_active = get_global_rect().has_point(get_global_mouse_position())
		if ptr_active:
			ptr = get_local_mouse_position()
		else:
			ptr = Vector2(-999, -999)
	if reduced_motion:
		for p in _pts:
			p["x"] = p["tx"]
			p["y"] = p["ty"]
	else:
		for p in _pts:
			var x := float(p["x"])
			var y := float(p["y"])
			var vx := float(p["vx"])
			var vy := float(p["vy"])
			var ax := (float(p["tx"]) - x) * 38.0 - vx * 7.5
			var ay := (float(p["ty"]) - y) * 38.0 - vy * 7.5
			if ptr_active and ptr.x > -500.0:
				var dx := x - ptr.x
				var dy := y - ptr.y
				var d2 := dx * dx + dy * dy
				if d2 < 5184.0 and d2 > 0.01:
					var f := (1.0 - d2 / 5184.0) * 9000.0 / (sqrt(d2) + 6.0)
					ax += dx * f * 0.14
					ay += dy * f * 0.14
			vx += ax * dt
			vy += ay * dt
			p["vx"] = vx
			p["vy"] = vy
			p["x"] = x + vx * dt
			p["y"] = y + vy * dt
	queue_redraw()


func _draw() -> void:
	var c_main := UiKit.C_ORANGE
	var c_warm := Color("#FFD166")
	for p in _pts:
		var x := float(p["x"])
		var y := float(p["y"])
		if x < -10 or y < -10 or x > size.x + 10 or y > size.y + 10:
			continue
		var sp := minf(1.0, Vector2(float(p["vx"]), float(p["vy"])).length() / 300.0)
		var base := c_warm.lerp(c_main, clampf(float(p["tint"]) * 1.4 - 0.2, 0.0, 1.0))
		var col := base.lerp(Color.WHITE, sp * 0.45)
		col.a = 0.92 if bool(p["on"]) else 0.16
		draw_rect(Rect2(x - 1.5, y - 1.5, 3.0, 3.0), col)
