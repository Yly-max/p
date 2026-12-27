# <!-- Lucian UX/UI Prompt #338 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#338 -->
extends Control
## 移植 Lucian #338 Rolling word cube（紧凑横向适配）：
## 3D 词块以 perspective:520 绕 X 轴滚动，单面旋转 -90deg 间隔、turns*90 推进，
## 曲线严格使用 .9s cubic-bezier(.5,-.25,.3,1.3)，非当前面亮度 .55；下方说明文字 .7s ux-spring 翻滚切换。
## 进度条 2600ms linear 自动前进，悬停暂停；支持点击箭头/圆点切换。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")

signal word_changed(idx: int)

var words: Array = ["翻滚", "弹跳", "折跃", "收集"]
var descs: Array = ["每一次起跳都有回音", "让弹力把你送到更高处", "穿过折跃门，折叠空间", "集齐三枚黄色方块"]
var cube_w := 136.0
var cube_h := 38.0
var period := 2.6
var reduced_motion := false
var bg_fill := Color("#0D1420")

var idx := 0
var turns := 0
var hold := false

var _turns_from := 0.0
var _turns_to := 0.0
var _turn_t := 1.0
var _desc_from := 0.0
var _desc_t := 1.0
var _desc_old := ""
var _desc_new := ""
var _timer := 0.0
var _progress := 0.0

var _desc_clip: Control
var _desc_old_lbl: Label
var _desc_new_lbl: Label
var _font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_font = UiKit.bold_font()

	_desc_clip = Control.new()
	_desc_clip.clip_contents = true
	_desc_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_desc_clip)

	_desc_old_lbl = _make_desc_label()
	_desc_new_lbl = _make_desc_label()
	_desc_clip.add_child(_desc_old_lbl)
	_desc_clip.add_child(_desc_new_lbl)
	_desc_new_lbl.text = str(descs[idx]) if idx < descs.size() else ""
	_desc_new_lbl.modulate.a = 1.0
	_desc_old_lbl.modulate.a = 0.0
	_layout_desc()

	mouse_entered.connect(func() -> void: hold = true)
	mouse_exited.connect(func() -> void: hold = false)
	set_process(true)


func _make_desc_label() -> Label:
	var l := Label.new()
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", UiKit.regular_font())
	l.add_theme_font_size_override("font_size", 15)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", Color("#C8D4E6"))
	return l


func configure(new_words: Array, new_descs: Array) -> void:
	words = new_words
	descs = new_descs
	idx = 0
	turns = 0
	_turns_from = 0.0
	_turns_to = 0.0
	_turn_t = 1.0
	_timer = 0.0
	_progress = 0.0
	if _desc_new_lbl != null:
		_desc_new_lbl.text = str(descs[0])
		_desc_new_lbl.position.y = 0.0
		_desc_new_lbl.modulate.a = 1.0
		_desc_old_lbl.modulate.a = 0.0
		_desc_t = 1.0
	queue_redraw()


func set_words_current(w_arr: Array, d_arr: Array) -> void:
	words = w_arr
	descs = d_arr
	_desc_new_lbl.text = str(descs[idx]) if idx < descs.size() else ""
	queue_redraw()


func go(step: int) -> void:
	if step == 0 or words.is_empty():
		return
	var count := words.size()
	idx = (idx + step + count * 100) % count
	turns += step
	_turns_from = _cur_turns_anim()
	_turns_to = float(turns)
	_turn_t = 0.0 if not reduced_motion else 1.0

	_desc_old = str(descs[idx]) if descs.is_empty() else str(descs[idx])
	# 原说明平滑滚出，新说明从下方滚入
	_desc_old = _desc_new_lbl.text
	_desc_new = str(descs[idx]) if idx < descs.size() else ""
	_desc_old_lbl.text = _desc_old
	_desc_new_lbl.text = _desc_new
	_desc_from = 0.0
	_desc_t = 0.0 if not reduced_motion else 1.0
	_timer = 0.0
	_progress = 0.0
	word_changed.emit(idx)


func _cur_turns_anim() -> float:
	if _turn_t >= 1.0:
		return float(turns)
	return lerpf(_turns_from, _turns_to, MenuAnim.cube_curve(_turn_t))


func _process(delta: float) -> void:
	if hold:
		return
	_timer += delta
	_progress = clampf(_timer / period, 0.0, 1.0)
	if _timer >= period:
		go(1)
	if _turn_t < 1.0:
		_turn_t = minf(1.0, _turn_t + delta / 0.9)
	if _desc_t < 1.0:
		_desc_t = minf(1.0, _desc_t + delta / 0.7)
	_layout_desc()
	queue_redraw()


func _layout_desc() -> void:
	var left := cube_w + 44.0
	_desc_clip.position = Vector2(left, 0.0)
	_desc_clip.size = Vector2(maxf(60.0, size.x - left - 64.0), cube_h + 4.0)
	if _desc_old_lbl == null:
		return
	if _desc_t < 1.0:
		var e := MenuAnim.ux_spring(_desc_t)
		_desc_old_lbl.position = Vector2(0, -cube_h * e)
		_desc_old_lbl.modulate.a = 1.0 - clampf(_desc_t * 1.8, 0.0, 1.0)
		_desc_new_lbl.position = Vector2(0, cube_h * (1.0 - e))
		_desc_new_lbl.modulate.a = clampf((_desc_t - 0.2) * 1.6, 0.0, 1.0)
	else:
		_desc_old_lbl.modulate.a = 0.0
		_desc_old_lbl.position = Vector2(0, -cube_h)
		_desc_new_lbl.position = Vector2(0, 0)
		_desc_new_lbl.modulate.a = 1.0
	_desc_old_lbl.size = _desc_clip.size
	_desc_new_lbl.size = _desc_clip.size


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var lx := (event as InputEventMouseButton).position.x
		var ly := (event as InputEventMouseButton).position.y
		if lx >= cube_w + 6.0 and lx <= cube_w + 34.0:
			go(-1 if ly < 22.0 else 1)
		else:
			go(1)
		accept_event()


func _project_face_point(x: float, yl: float, r_half: float, a_rad: float, center: Vector2) -> Vector2:
	# CSS rotateX(a)（y 向下）: y' = y*cos - z*sin, z' = y*sin + z*cos，再 translateZ(-R) 与 perspective 520
	var y1 := yl * cos(a_rad) - r_half * sin(a_rad)
	var z1 := yl * sin(a_rad) + r_half * cos(a_rad) - r_half
	var p := 520.0 / (520.0 - z1)
	return Vector2(center.x + x * p, center.y + y1 * p)


func _draw() -> void:
	var r_half := cube_h * 0.5
	var center := Vector2(cube_w * 0.5, size.y * 0.5)
	var t_anim := _cur_turns_anim()

	# 外框（对应 .u338-f 深底与强调色面）
	var visible_faces: Array = []
	for k in range(words.size()):
		var a := deg_to_rad(t_anim * 90.0 - float(k) * 90.0)
		if cos(a) > 0.03:
			visible_faces.append([k, a])
	# 按前后排序（后画的在上层）
	visible_faces.sort_custom(func(a1, a2): return cos(a1[1]) < cos(a2[1]))

	for item in visible_faces:
		var k: int = item[0]
		var a: float = item[1]
		var p00 := _project_face_point(-cube_w * 0.5, -r_half, r_half, a, center)
		var p10 := _project_face_point(cube_w * 0.5, -r_half, r_half, a, center)
		var p11 := _project_face_point(cube_w * 0.5, r_half, r_half, a, center)
		var p01 := _project_face_point(-cube_w * 0.5, r_half, r_half, a, center)
		var base := Color("#2D3A4B") if k % 2 == 0 else UiKit.C_ORANGE
		var bright := lerpf(0.55, 1.0, clampf(1.0 - absf(sin(a)) * 2.0, 0.0, 1.0))
		var fcol := Color(base.r * bright, base.g * bright, base.b * bright)
		draw_colored_polygon(PackedVector2Array([p00, p10, p11, p01]), fcol)
		# 面内文字
		var txt := str(words[k]) if k < words.size() else ""
		var fsz := int(clampf(22.0 * (0.7 + 0.3 * cos(a)), 12.0, 26.0))
		var tw := _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
		var ta := clampf(cos(a) * 2.6, 0.0, 1.0)
		var fg := Color("#FFF5E8") if k % 2 == 0 else UiKit.C_ACCENT_FG
		fg.a = ta
		var mid_x := (p00.x + p10.x) * 0.5
		draw_string(_font, Vector2(mid_x - tw * 0.5, center.y + fsz * 0.36), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, fg)

	# 上/下小箭头（.u338-up / .u338-dn 22x18 方块按钮）
	var ar_x := cube_w + 8.0
	var up_r := Rect2(ar_x, 2.0, 24.0, 19.0)
	var dn_r := Rect2(ar_x, 24.0, 24.0, 19.0)
	draw_rect(up_r, Color(1, 1, 1, 0.08))
	draw_rect(dn_r, Color(1, 1, 1, 0.08))
	var arrow_col := Color("#DCE6F2")
	var up_c := up_r.get_center()
	var dn_c := dn_r.get_center()
	draw_polyline(PackedVector2Array([up_c + Vector2(-5, 3), up_c + Vector2(0, -3), up_c + Vector2(5, 3)]), arrow_col, 1.8, true)
	draw_polyline(PackedVector2Array([dn_c + Vector2(-5, -3), dn_c + Vector2(0, 3), dn_c + Vector2(5, -3)]), arrow_col, 1.8, true)

	# 进度条与 4 个小方块圆点横向整齐排列在底部一行
	var bar_x := cube_w + 44.0
	var dots_w := float(words.size()) * 14.0
	var bar_w := maxf(30.0, size.x - bar_x - dots_w - 8.0)
	draw_rect(Rect2(bar_x, size.y - 4.0, bar_w, 3.0), Color(1, 1, 1, 0.14))
	draw_rect(Rect2(bar_x, size.y - 4.0, bar_w * _progress, 3.0), UiKit.C_ORANGE)
	for d in range(words.size()):
		var active := d == idx
		var ds := 7.0 if active else 5.0
		var dc := UiKit.C_ORANGE if active else Color(1, 1, 1, 0.25)
		var dx := bar_x + bar_w + 8.0 + float(d) * 14.0
		draw_rect(Rect2(dx, size.y - 5.5 + (1.0 if not active else 0.0), ds, ds), dc)

