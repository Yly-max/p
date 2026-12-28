extends Control
## 菜单背景：保留原版「主题奶油底 + 右侧浅暖色块 + 地面平台 + 原地轻跳翻滚方块」的安静气质。
## 新颖处来自静态精密仪器细节（同心方框校准环、四角括号、标尺刻度）与可选的小色票换装/点击方块互动，
## 不增加喧闹的大动画。遵循 impeccable：非必要的常驻运动保持克制。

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
var _swatch_rects: Array = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS if interactive_showcase else Control.MOUSE_FILTER_IGNORE
	set_process(show_hero and animate_hero)
	resized.connect(queue_redraw)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if _manual_jump_t >= 0.0:
		_manual_jump_t += delta
		if _manual_jump_t >= 0.86:
			_manual_jump_t = -1.0
			_land_squash = 1.0
	if _land_squash > 0.0:
		_land_squash = maxf(0.0, _land_squash - delta * 5.5)
	queue_redraw()


func _hop_state() -> Dictionary:
	var ground_y := size.y - 64.0
	var cx := size.x * 0.79
	if _manual_jump_t >= 0.0 and not reduced_motion:
		var u := clampf(_manual_jump_t / 0.86, 0.0, 1.0)
		return {"x": cx, "y": ground_y - 64.0 - 4.0 * 118.0 * u * (1.0 - u), "rot": TAU * u, "air": u < 0.96, "h": 4.0 * 118.0 * u * (1.0 - u)}
	var period := 3.2
	var jump_dur := 0.9
	var phase := fmod(_time, period)
	var jump_t := clampf(phase / jump_dur, 0.0, 1.0)
	var airborne := phase < jump_dur and not reduced_motion
	var height := 0.0
	var rot := 0.0
	if airborne:
		height = 4.0 * 78.0 * jump_t * (1.0 - jump_t)
		rot = TAU * (1.0 - pow(1.0 - jump_t, 3.0))
		if jump_t >= 1.0:
			rot = 0.0
	return {"x": cx, "y": ground_y - 64.0 - height, "rot": rot, "air": airborne, "h": height}


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(0, 0, w, h), UiKit.C_BG)

	# 右侧大色块（原版视觉锚点）
	draw_rect(Rect2(w * 0.56, 0, w * 0.44, h), UiKit.C_ACCENT_PALE)
	draw_rect(Rect2(w * 0.60, h * 0.14, 120, 120), UiKit.C_ACCENT_PALE_2)
	draw_rect(Rect2(w * 0.93, h * 0.22, 54, 54), UiKit.C_ACCENT_PALE_2)
	draw_rect(Rect2(w * 0.57, h * 0.62, 40, 40), UiKit.C_ACCENT_PALE_2)
	draw_rect(Rect2(w * 0.88, h * 0.70, 76, 76), UiKit.C_ACCENT_PALE)

	var ground_y := h - 64.0
	if show_hero:
		_draw_floating_collectibles(w, h)

	# 静态精密同心方框与标尺刻度（科幻仪器感，零闪烁）
	if show_precision and show_hero:
		var cx_p := w * 0.79
		var pc := Vector2(cx_p, ground_y - 90.0)
		for sz in [170.0, 250.0, 330.0]:
			draw_rect(Rect2(pc.x - sz * 0.5, pc.y - sz * 0.5, sz, sz), Color(UiKit.C_ORANGE_DARK.r, UiKit.C_ORANGE_DARK.g, UiKit.C_ORANGE_DARK.b, 0.11), false, 1.0)
		# 仪器舱四角 L 括号（完整包住色票与最高跳跃顶点，且不碰地面）
		var top_y := ground_y - 284.0
		var bot_y := ground_y - 14.0
		var lx := cx_p - 180.0
		var rxp := cx_p + 180.0
		var l := 20.0
		var bcol := Color(UiKit.C_SLATE.r, UiKit.C_SLATE.g, UiKit.C_SLATE.b, 0.28)
		for corner in [Vector2(lx, top_y), Vector2(rxp, top_y), Vector2(lx, bot_y), Vector2(rxp, bot_y)]:
			var sx_s := 1.0 if corner.x < cx_p else -1.0
			var sy_s := 1.0 if corner.y < (top_y + bot_y) * 0.5 else -1.0
			draw_rect(Rect2(minf(corner.x, corner.x + sx_s * l), corner.y - 1, l, 2), bcol)
			draw_rect(Rect2(corner.x - 1, minf(corner.y, corner.y + sy_s * l), 2, l), bcol)
		var rx := w * 0.56 + 14.0
		for ty in range(96, int(ground_y) - 40, 32):
			var len_t := 10.0 if (ty % 96 == 0) else 5.0
			draw_rect(Rect2(rx, float(ty), len_t, 1), Color(UiKit.C_SLATE.r, UiKit.C_SLATE.g, UiKit.C_SLATE.b, 0.2))

	# 地面平台
	draw_rect(Rect2(0, ground_y, w, 64), UiKit.C_SLATE)
	draw_rect(Rect2(0, ground_y, w, 8), UiKit.C_SLATE_LIGHT)
	draw_rect(Rect2(0, ground_y, w, 2), UiKit.C_ORANGE)
	var tick_x := 40.0
	while tick_x < w:
		draw_rect(Rect2(tick_x, ground_y + 26, 26, 4), Color("#3D4D62"))
		tick_x += 160.0

	if not show_hero:
		return

	if interactive_showcase:
		_draw_swatches(ground_y)

	# 主角：原版周期轻跳 + 用户点击触发的小跳
	var st := _hop_state()
	var cx: float = st["x"]
	var cy: float = st["y"]
	var height: float = st["h"]
	var shadow_alpha := 0.18 * (1.0 - clampf(height / 140.0, 0.0, 0.8))
	draw_rect(Rect2(cx - 52, ground_y - 6, 104, 8), Color(0.1, 0.14, 0.2, shadow_alpha))

	var sq_scale := Vector2(1.0, 1.0)
	if _land_squash > 0.0 and not reduced_motion:
		sq_scale = Vector2(1.0 + 0.12 * _land_squash, 1.0 - 0.1 * _land_squash)

	draw_set_transform(Vector2(cx, cy), float(st["rot"]), sq_scale)
	draw_rect(Rect2(-48, -48, 96, 96), UiKit.C_ORANGE_DARK)
	draw_rect(Rect2(-40, -40, 80, 80), UiKit.C_ORANGE)
	draw_rect(Rect2(-30, -30, 14, 14), UiKit.C_ORANGE_LIGHT)
	draw_rect(Rect2(-22, -4, 12, 24), Color("#2A1A12"))
	draw_rect(Rect2(10, -4, 12, 24), Color("#2A1A12"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if interactive_showcase:
		var font_r := UiKit.regular_font()
		var hint: String = I18n.t("mc_unit_caption")
		var hw := font_r.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		draw_string(font_r, Vector2(cx - hw * 0.5, ground_y + 46.0), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#D7E0EC"))


func _draw_swatches(ground_y: float) -> void:
	var chars := Characters.CHARACTERS
	var n := chars.size()
	var gap := 28.0
	var total_w := float(n - 1) * gap + 20.0
	var cx := size.x * 0.79
	var x0 := cx - total_w * 0.5
	var y := ground_y - 254.0

	_swatch_rects.clear()
	var font_r := UiKit.regular_font()
	var cap: String = I18n.t("mc_swatch_hint")
	var cw := font_r.get_string_size(cap, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string(font_r, Vector2(cx - cw * 0.5, y - 12.0), cap, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiKit.C_ORANGE_DARK)

	for i in range(n):
		var c: Dictionary = chars[i]
		var id := str(c["id"])
		var col: Color = c["color"]
		var r := Rect2(x0 + float(i) * gap, y, 20, 20)
		_swatch_rects.append({"rect": r.grow(5.0), "id": id})
		draw_rect(Rect2(r.position.x - 2, r.position.y - 2, r.size.x + 4, r.size.y + 4), UiKit.C_CREAM)
		draw_rect(r, col)
		draw_rect(r, UiKit.C_ORANGE_DARK if id == GameManager.character_id else UiKit.C_SLATE_LIGHT, false, 2.0 if id == GameManager.character_id else 1.0)


func _draw_floating_collectibles(w: float, h: float) -> void:
	var items := [
		[Vector2(w * 0.63, h * 0.28), 18.0, 0.0],
		[Vector2(w * 0.94, h * 0.40), 14.0, 1.4],
		[Vector2(w * 0.68, h * 0.42), 12.0, 2.6],
	]
	for item in items:
		var base: Vector2 = item[0]
		var sz: float = item[1]
		var ph: float = item[2]
		var bob := sin(_time * 2.2 + ph) * 6.0 if not reduced_motion else 0.0
		var p := base + Vector2(0, bob)
		draw_rect(Rect2(p.x - sz * 0.5 - 2, p.y - sz * 0.5 - 2, sz + 4, sz + 4), UiKit.C_YELLOW_DARK)
		draw_rect(Rect2(p.x - sz * 0.5, p.y - sz * 0.5, sz, sz), UiKit.C_YELLOW)
		draw_rect(Rect2(p.x - sz * 0.2, p.y - sz * 0.2, sz * 0.4, sz * 0.4), UiKit.C_YELLOW_LIGHT)


func _gui_input(event: InputEvent) -> void:
	if not interactive_showcase:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos := (event as InputEventMouseButton).position
		for sw in _swatch_rects:
			if (sw["rect"] as Rect2).has_point(pos):
				swatch_picked.emit(str(sw["id"]))
				accept_event()
				return
		var st := _hop_state()
		var hero_rect := Rect2(Vector2(st["x"], st["y"]) - Vector2(52, 52), Vector2(104, 104))
		if hero_rect.has_point(pos):
			_manual_jump_t = 0.0 if not reduced_motion else -1.0
			hero_poked.emit()
			queue_redraw()
			accept_event()
