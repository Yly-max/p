extends Control
## 主菜单背景 v2.5「纸与方 · 悬方」：一整张暖纸 + 右侧倾斜纸面上的悬吊橙方。
## 去掉所有仪表盘零件（光圈、刻度、LED、括号、点阵、厚投影），只留下比例、留白与一枚有分量的主角方。
## 保留 _hop_state / _manual_jump_t / _swatch_rects / 信号接口，色票缩为右下角极小的校准色点。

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
var _nudge := 0.0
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
		_land_squash = maxf(0.0, _land_squash - delta * 5.0)
	_nudge = move_toward(_nudge, 0.0, delta * 22.0)
	queue_redraw()


func pulse_core(strength: float = 1.0, dir_x: float = 0.0) -> void:
	_nudge = dir_x * 7.0 * strength


func _core_center() -> Vector2:
	return Vector2(size.x * 0.75, size.y * 0.46)


func _hop_state() -> Dictionary:
	var c := _core_center()
	if reduced_motion:
		return {"x": c.x, "y": c.y, "rot": 0.0, "air": false, "h": 0.0}
	var sway := sin(_time * 0.78) * 0.042
	var bob := sin(_time * 1.05) * 5.0
	if _manual_jump_t >= 0.0:
		var u := clampf(_manual_jump_t / 0.86, 0.0, 1.0)
		var mh := 4.0 * 96.0 * u * (1.0 - u)
		return {"x": c.x + _nudge, "y": c.y - bob - mh, "rot": TAU * u + sway, "air": u < 0.98, "h": mh}
	return {"x": c.x + _nudge, "y": c.y - bob, "rot": sway, "air": true, "h": bob + 5.0}


func _draw() -> void:
	var w := size.x
	var h := size.y
	var paper: Color = UiKit.C_BG.lightened(0.012)
	draw_rect(Rect2(0, 0, w, h), paper)

	if not show_hero:
		draw_rect(Rect2(w * 0.56, 0, w * 0.44, h), Color(UiKit.C_ACCENT_PALE.r, UiKit.C_ACCENT_PALE.g, UiKit.C_ACCENT_PALE.b, 0.38))
		return

	var c := _core_center()
	var ink := UiKit.C_SLATE_DARK

	# 倾斜纸面：一层柔和错位纸影 + 一张浅沙方纸，仅一道极细墨边
	var plane_rot := 0.075
	draw_set_transform(c + Vector2(16, 20), plane_rot, Vector2.ONE)
	draw_rect(Rect2(-194, -194, 388, 388), Color(UiKit.C_ACCENT_PALE_2.r, UiKit.C_ACCENT_PALE_2.g, UiKit.C_ACCENT_PALE_2.b, 0.72))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_set_transform(c, plane_rot, Vector2.ONE)
	draw_rect(Rect2(-194, -194, 388, 388), UiKit.C_ACCENT_PALE)
	draw_rect(Rect2(-194, -194, 388, 388), Color(ink.r, ink.g, ink.b, 0.12), false, 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var st := _hop_state()
	var sx: float = float(st["x"])
	var sy: float = float(st["y"])
	var rot: float = float(st["rot"])
	var height: float = float(st["h"])

	# 一根细吊线把主角方悬在画面里，顶部一颗极小橙方作为锚点
	var line_col := Color(ink.r, ink.g, ink.b, 0.26)
	draw_rect(Rect2(c.x - 0.5, 0.0, 1.0, maxf(0.0, sy - 78.0)), line_col)
	draw_rect(Rect2(c.x - 4.0, 0.0, 8.0, 8.0), UiKit.C_ORANGE)

	# 主角投在纸面上的柔和方影（离得越高越淡）
	var shadow_a := 0.11 * (1.0 - clampf(height / 150.0, 0.0, 0.72))
	draw_set_transform(Vector2(sx + 16.0, sy + 28.0), rot, Vector2.ONE)
	draw_rect(Rect2(-78, -78, 156, 156), Color(ink.r, ink.g, ink.b, shadow_a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 主角方：纯净色块 + 一道折纸内线 + 两道竖眼，没有任何装饰附件
	var sq_scale := Vector2.ONE
	if _land_squash > 0.0 and not reduced_motion:
		sq_scale = Vector2(1.0 + 0.07 * _land_squash, 1.0 - 0.06 * _land_squash)
	draw_set_transform(Vector2(sx, sy), rot, sq_scale)
	draw_rect(Rect2(-78, -78, 156, 156), UiKit.C_ORANGE)
	var fold := Color(UiKit.C_ORANGE_LIGHT.r, UiKit.C_ORANGE_LIGHT.g, UiKit.C_ORANGE_LIGHT.b, 0.58)
	draw_rect(Rect2(-78, -63, 156, 2), fold)
	draw_rect(Rect2(-63, -78, 2, 156), fold)
	draw_rect(Rect2(-28, -4, 14, 34), ink)
	draw_rect(Rect2(14, -4, 14, 34), ink)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if interactive_showcase:
		_draw_swatches()


func _draw_swatches() -> void:
	var chars := Characters.CHARACTERS
	var gap := 17.0
	var total := float(chars.size() - 1) * gap + 7.0
	var x0 := _core_center().x - total * 0.5
	var y := size.y - 52.0

	_swatch_rects.clear()
	for i in range(chars.size()):
		var ch: Dictionary = chars[i]
		var id := str(ch["id"])
		var r := Rect2(x0 + float(i) * gap, y, 7, 7)
		_swatch_rects.append({"rect": r.grow(5.0), "id": id})
		draw_rect(r, Color(ch["color"].r, ch["color"].g, ch["color"].b, 1.0 if (_hover_swatch == i or id == GameManager.character_id) else 0.7))
		if id == GameManager.character_id:
			draw_rect(Rect2(r.position.x - 3, r.position.y - 3, 13, 13), Color(UiKit.C_SLATE_DARK.r, UiKit.C_SLATE_DARK.g, UiKit.C_SLATE_DARK.b, 0.65), false, 1.0)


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
		var hero_rect := Rect2(Vector2(float(st["x"]), float(st["y"])) - Vector2(80, 80), Vector2(160, 160))
		if hero_rect.has_point(pos):
			_manual_jump_t = 0.0 if not reduced_motion else -1.0
			hero_poked.emit()
			queue_redraw()
			accept_event()
