extends Control
## 主菜单背景 v3.0「Snow Showcase」：冷瓷白底 + 右侧深墨圆角展示舱。
## 右侧回归原版母题：平台地面、原地轻跳翻滚的橙色主角、三枚悬浮收集品；用圆角、柔光、软阴影与玻璃色票坞做得更高级。
## 保留 _hop_state / _manual_jump_t / _swatch_rects / 信号接口；色票改为舱底胶囊坞里的 8 枚圆角色点。

signal hero_poked
signal swatch_picked(char_id: String)

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Characters = preload("res://scripts/data/CharacterCatalog.gd")

const CUBE_HALF := 50.0
const JUMP_H := 104.0
const HOP_PERIOD := 2.8
const HOP_DUR := 0.8

var show_hero := true
var animate_hero := true
var interactive_showcase := false
var show_precision := false
var reduced_motion := false

var _time := 0.0
var _manual_jump_t := -1.0
var _land_t := 0.0
var _nudge := 0.0
var _hover_swatch := -1
var _swatch_rects: Array = []
var _glow_tex: GradientTexture2D
var _glow_color := Color(0, 0, 0, 0)
var _was_air := false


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
			_land_t = 1.0
	if _land_t > 0.0:
		_land_t = maxf(0.0, _land_t - delta * 2.2)
	_nudge = move_toward(_nudge, 0.0, delta * 24.0)
	_ensure_glow()
	queue_redraw()


func _ensure_glow() -> bool:
	var accent: Color = UiKit.C_ORANGE
	if _glow_tex != null and accent.is_equal_approx(_glow_color):
		return true
	_glow_color = accent
	_glow_tex = GradientTexture2D.new()
	_glow_tex.width = 256
	_glow_tex.height = 256
	_glow_tex.fill = GradientTexture2D.FILL_RADIAL
	_glow_tex.fill_from = Vector2(0.5, 0.5)
	_glow_tex.fill_to = Vector2(1.0, 0.5)
	var g := Gradient.new()
	g.set_color(0, Color(accent.r, accent.g, accent.b, 0.46))
	g.set_color(1, Color(accent.r, accent.g, accent.b, 0.0))
	g.add_point(0.55, Color(accent.r, accent.g, accent.b, 0.16))
	_glow_tex.gradient = g
	return false


func pulse_core(strength: float = 1.0, dir_x: float = 0.0) -> void:
	_nudge = dir_x * 9.0 * strength


func _panel_rect() -> Rect2:
	var w := size.x
	var h := size.y
	return Rect2(w - 584.0, 64.0, 560.0, h - 92.0)


func _floor_rect() -> Rect2:
	var p := _panel_rect()
	return Rect2(p.position.x + 40.0, p.position.y + p.size.y - 112.0, p.size.x - 80.0, 24.0)


func _core_center() -> Vector2:
	var p := _panel_rect()
	var f := _floor_rect()
	return Vector2(p.position.x + p.size.x * 0.5, f.position.y - CUBE_HALF)


func _hop_state() -> Dictionary:
	var c := _core_center()
	if reduced_motion:
		return {"x": c.x, "y": c.y, "rot": 0.0, "air": false, "h": 0.0}
	if _manual_jump_t >= 0.0:
		var u := clampf(_manual_jump_t / 0.86, 0.0, 1.0)
		var mh := 4.0 * (JUMP_H + 6.0) * u * (1.0 - u)
		return {"x": c.x + _nudge, "y": c.y - mh, "rot": TAU * u, "air": u < 0.98, "h": mh}
	var phase := fmod(_time, HOP_PERIOD)
	var t := clampf(phase / HOP_DUR, 0.0, 1.0)
	if phase < HOP_DUR:
		var h := 4.0 * JUMP_H * t * (1.0 - t)
		return {"x": c.x + _nudge, "y": c.y - h, "rot": TAU * (1.0 - pow(1.0 - t, 2.2)), "air": true, "h": h}
	# 地面待机：极轻微的呼吸压扁，避免死板
	var breathe := 0.5 + 0.5 * sin(_time * 2.4)
	return {"x": c.x + _nudge, "y": c.y, "rot": 0.0, "air": false, "h": 0.0 + breathe * 0.001}


func _rrect(rect: Rect2, radius: float, fill: Color, border: Color = Color(0, 0, 0, 0), bw: int = 0, shadow: int = 0, shadow_col: Color = Color(0, 0, 0, 0), shadow_off: Vector2 = Vector2.ZERO) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.border_width_left = bw
	sb.border_width_right = bw
	sb.border_width_top = bw
	sb.border_width_bottom = bw
	sb.corner_radius_top_left = int(radius)
	sb.corner_radius_top_right = int(radius)
	sb.corner_radius_bottom_left = int(radius)
	sb.corner_radius_bottom_right = int(radius)
	sb.shadow_size = shadow
	sb.shadow_color = shadow_col
	sb.shadow_offset = shadow_off
	draw_style_box(sb, rect)


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(0, 0, w, h), UiKit.C_BG)

	if not show_hero:
		# 选关等子界面：整张冷瓷白，仅右上角一抹极淡的主题色柔光，无硬边色块
		_ensure_glow()
		draw_texture_rect(_glow_tex, Rect2(w - 560, -260, 820, 820), false, Color(1, 1, 1, 0.30))
		draw_texture_rect(_glow_tex, Rect2(-340, h - 380, 720, 720), false, Color(1, 1, 1, 0.24))
		return

	var panel := _panel_rect()
	_ensure_glow()

	# 展示舱：深墨蓝圆角面板 + 柔软浮空阴影 + 顶部高光细边
	_rrect(panel, 32.0, Color("#0B1322"), Color(1, 1, 1, 0.07), 1, 30, Color(0.04, 0.07, 0.13, 0.22), Vector2(0, 14))
	draw_rect(Rect2(panel.position.x + 36, panel.position.y + 1, panel.size.x - 72, 1), Color(1, 1, 1, 0.10))

	# 主角背后的主题色柔光
	var cx := panel.position.x + panel.size.x * 0.5
	var glow_center := Vector2(cx, _floor_rect().position.y - 104.0)
	draw_texture_rect(_glow_tex, Rect2(glow_center.x - 290, glow_center.y - 290, 580, 580), false)

	# 三枚悬浮收集品（与原版一致，用圆角和柔光升级）
	_draw_gems(panel)

	var floor_r := _floor_rect()
	# 地面平台：深色圆角台 + 主题色发光上沿
	_rrect(floor_r, 14.0, Color("#040912"), Color(1, 1, 1, 0.06), 1, 14, Color(0, 0, 0, 0.38), Vector2(0, 8))
	_rrect(Rect2(floor_r.position.x + 26.0, floor_r.position.y - 1.0, floor_r.size.x - 52.0, 3.0), 2.0, Color(UiKit.C_ORANGE.r, UiKit.C_ORANGE.g, UiKit.C_ORANGE.b, 0.92))

	var st := _hop_state()
	var sx: float = float(st["x"])
	var sy: float = float(st["y"])
	var rot: float = float(st["rot"])
	var height: float = float(st["h"])
	var is_air: bool = bool(st["air"])

	# 落地时地面扩散一圈极淡的圆角方环
	if _land_t > 0.0:
		var grow := (1.0 - _land_t) * 52.0
		var rr := Rect2(sx - 58.0 - grow, floor_r.position.y - 14.0 - grow * 0.4, 116.0 + grow * 2.0, 20.0 + grow * 0.8)
		_rrect(rr, 14.0, Color(0, 0, 0, 0), Color(UiKit.C_ORANGE.r, UiKit.C_ORANGE.g, UiKit.C_ORANGE.b, _land_t * 0.45), 2)

	# 地面软阴影随高度收缩变淡
	var k := clampf(height / JUMP_H, 0.0, 1.0)
	var sh_w := lerpf(108.0, 64.0, k)
	_rrect(Rect2(sx - sh_w * 0.5, floor_r.position.y - 3.0, sh_w, 9.0), 4.5, Color(0.0, 0.0, 0.0, lerpf(0.48, 0.18, k)))

	# 主角方：圆角立体方块（底厚边 + 主体 + 顶部高光 + 两道圆角竖眼）
	var land_squash := 0.0
	if not is_air and _manual_jump_t < 0.0:
		var phase := fmod(_time, HOP_PERIOD)
		if phase > HOP_DUR and phase < HOP_DUR + 0.16:
			land_squash = 1.0 - (phase - HOP_DUR) / 0.16
	var sq_scale := Vector2(1.0 + 0.10 * land_squash, 1.0 - 0.10 * land_squash)
	draw_set_transform(Vector2(sx, sy + (4.0 if land_squash > 0.0 else 0.0)), rot, sq_scale)
	# 底部厚边（更深的主题色）
	var shade: Color = UiKit.C_ORANGE.darkened(0.26)
	_rrect(Rect2(-CUBE_HALF, -CUBE_HALF + 6.0, CUBE_HALF * 2.0, CUBE_HALF * 2.0), 24.0, shade)
	_rrect(Rect2(-CUBE_HALF, -CUBE_HALF, CUBE_HALF * 2.0, CUBE_HALF * 2.0), 24.0, UiKit.C_ORANGE)
	# 顶部柔光玻璃层
	_rrect(Rect2(-CUBE_HALF + 2.0, -CUBE_HALF + 2.0, CUBE_HALF * 2.0 - 4.0, 40.0), 22.0, Color(1, 1, 1, 0.14))
	_rrect(Rect2(-CUBE_HALF + 14.0, -CUBE_HALF + 11.0, 20.0, 10.0), 5.0, Color(1, 1, 1, 0.42))
	# 底部内阴影
	_rrect(Rect2(-CUBE_HALF + 12.0, CUBE_HALF - 16.0, CUBE_HALF * 2.0 - 24.0, 8.0), 4.0, Color(0, 0, 0, 0.12))
	# 两道圆角竖眼
	var eye_col := Color("#0A101C")
	_rrect(Rect2(-26.0, -10.0, 12.0, 30.0), 6.0, eye_col)
	_rrect(Rect2(14.0, -10.0, 12.0, 30.0), 6.0, eye_col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if interactive_showcase:
		_draw_swatches(panel, floor_r)


func _draw_gems(panel: Rect2) -> void:
	var items := [
		[Vector2(panel.position.x + 132.0, panel.position.y + 158.0), 24.0, 0.0],
		[Vector2(panel.position.x + 432.0, panel.position.y + 122.0), 18.0, 1.5],
		[Vector2(panel.position.x + 394.0, panel.position.y + 246.0), 20.0, 3.1],
	]
	for item in items:
		var base: Vector2 = item[0]
		var sz: float = item[1]
		var ph: float = item[2]
		var bob := sin(_time * 1.9 + ph) * 7.0 if not reduced_motion else 0.0
		var p := base + Vector2(0, bob)
		var a := 0.55 + 0.25 * sin(_time * 1.6 + ph) if not reduced_motion else 0.65
		_rrect(Rect2(p.x - sz * 0.5 - 9, p.y - sz * 0.5 - 9, sz + 18, sz + 18), 11.0, Color(UiKit.C_YELLOW.r, UiKit.C_YELLOW.g, UiKit.C_YELLOW.b, 0.10 * a))
		_rrect(Rect2(p.x - sz * 0.5, p.y - sz * 0.5, sz, sz), 7.0, UiKit.C_YELLOW_DARK)
		_rrect(Rect2(p.x - sz * 0.5 + 2, p.y - sz * 0.5 + 2, sz - 4, sz - 4), 5.0, UiKit.C_YELLOW)
		_rrect(Rect2(p.x - sz * 0.5 + 5, p.y - sz * 0.5 + 4, sz * 0.34, sz * 0.26), 3.0, Color(1, 1, 1, 0.55))


func _draw_swatches(panel: Rect2, floor_r: Rect2) -> void:
	var chars := Characters.CHARACTERS
	var n := chars.size()
	var pitch := 26.0
	var total := float(n - 1) * pitch + 18.0
	var dock_w := total + 36.0
	var dock := Rect2(panel.position.x + panel.size.x * 0.5 - dock_w * 0.5, floor_r.position.y + 62.0, dock_w, 40.0)
	_rrect(dock, 20.0, Color(1, 1, 1, 0.055), Color(1, 1, 1, 0.10), 1)
	var x0 := dock.position.x + 18.0
	var y0 := dock.position.y + 11.0
	_swatch_rects.clear()
	for i in range(n):
		var ch: Dictionary = chars[i]
		var id := str(ch["id"])
		var col: Color = ch["color"]
		var r := Rect2(x0 + float(i) * pitch, y0, 18, 18)
		_swatch_rects.append({"rect": r.grow(5.0), "id": id})
		if id == GameManager.character_id or _hover_swatch == i:
			_rrect(Rect2(r.position.x - 4, r.position.y - 4, 26, 26), 9.0, Color(1, 1, 1, 0.12 if _hover_swatch == i and id != GameManager.character_id else 0.24), Color(1, 1, 1, 0.92 if id == GameManager.character_id else 0.42), 2)
		_rrect(r, 6.0, col)
		_rrect(Rect2(r.position.x + 2, r.position.y + 2, 14, 5), 3.0, Color(1, 1, 1, 0.22))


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
				accept_event()
				return
		var st := _hop_state()
		var hero_rect := Rect2(Vector2(float(st["x"]), float(st["y"])) - Vector2(64, 64), Vector2(128, 128))
		if hero_rect.has_point(pos):
			_manual_jump_t = 0.0 if not reduced_motion else -1.0
			hero_poked.emit()
			queue_redraw()
			accept_event()
