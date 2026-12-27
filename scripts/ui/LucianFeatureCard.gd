# <!-- Lucian UX/UI Prompt #228 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#228 -->
extends Button
## 移植 Lucian #228 Cursor-lit glowing card borders（作为功能入口卡片）：
## 外框 1.5px 与内面按鼠标位置半径约 160px/220px 的径向光晕点亮，且光源可在卡间跨越——
## 光标位于相邻卡片或缝隙时，其他卡片的边缘也按距离受到照亮；离开容器后 o 以 dt*2.5 缓慢淡出，
## 进入时以 dt*8 快速亮起（与原版 frame() 的速率一致）。

signal request_refresh

const UiKit = preload("res://scripts/ui/UiKit.gd")
const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")

var kind := 0
var title_text := ""
var value_text := ""
var sub_text := ""
var status_text := ""
var status_active := false
var progress_ratio := -1.0
var show_progress := false
var accent_override := Color("#FF8A1F")
var body_color := Color("#FF8A1F")
var hero_icon_mode := false
var card_font_color := Color("#F4F7FC")

# 由 MainMenu 统一设置共享光标位置（全局坐标）与 oT 目标（实现跨卡辉光）
var pointer_global := Vector2(-9999, -9999)
var glow_target := 0.0
var reduced_motion := false

var _glow_o := 0.0
var _time := 0.0
var _font_b: Font
var _font_r: Font
var _hover_t := 0.0


func _ready() -> void:
	_font_b = UiKit.bold_font()
	_font_r = UiKit.regular_font()
	text = ""
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st in ["normal", "hover", "pressed", "focus"]:
		add_theme_stylebox_override(st, UiKit.make_style_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 14.0, 0.0))
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if reduced_motion:
		_glow_o = glow_target
	else:
		_glow_o += (glow_target - _glow_o) * minf(1.0, delta * (8.0 if glow_target > _glow_o else 2.5))
		_glow_o = clampf(_glow_o, 0.0, 1.0)
	_hover_t = move_toward(_hover_t, 1.0 if is_hovered() else 0.0, delta * 6.0)
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var accent := accent_override
	if kind == 0 and status_active:
		accent = UiKit.C_ORANGE
	elif kind == 1:
		accent = UiKit.C_TEAL
	elif kind == 2:
		accent = UiKit.C_ORANGE
	elif kind == 3:
		accent = Color("#B197FC")

	# 鼠标相对本卡局部坐标
	var lp := pointer_global - global_position
	# 光强按指针到卡片最近点的距离衰减，光标在缝隙或邻卡上也能染色到本卡边缘
	var near := Vector2(clampf(pointer_global.x, global_position.x, global_position.x + w), clampf(pointer_global.y, global_position.y, global_position.y + h))
	var edge_dist := near.distance_to(pointer_global)
	var local_o := _glow_o * exp(-pow(edge_dist / 170.0, 2.0))

	# 卡面底色 + 悬停上浮感（顶部高光条）
	draw_style_box(UiKit.make_style_box(Color("#172232"), Color(0, 0, 0, 0), 0, 14.0, 8.0), Rect2(0, 0, w, h))
	if local_o > 0.01:
		# 内部径向光池（圆盘扫描带精确裁剪在卡片内区，光标移入邻卡或缝隙也共享柔光）
		var iclp := Rect2(2, 2, w - 4, h - 4)
		var pool_c := Vector2(clampf(lp.x, 0.0, w), clampf(lp.y, 0.0, h))
		for layer in [[150.0, 0.055], [100.0, 0.065], [58.0, 0.075]]:
			var rad := float(layer[0])
			var yy := maxf(iclp.position.y, pool_c.y - rad)
			var yend := minf(iclp.end.y, pool_c.y + rad)
			while yy < yend:
				var dy := yy - pool_c.y
				var hw := sqrt(maxf(0.0, rad * rad - dy * dy))
				var x1 := maxf(iclp.position.x, pool_c.x - hw)
				var x2 := minf(iclp.end.x, pool_c.x + hw)
				if x2 > x1:
					draw_rect(Rect2(x1, yy, x2 - x1, minf(8.0, yend - yy) + 0.5), Color(accent.r, accent.g, accent.b, float(layer[1]) * local_o))
				yy += 8.0
	draw_rect(Rect2(10, 0, w - 20, 2), Color(1, 1, 1, 0.06 + 0.06 * _hover_t))

	# #228 逐段绘制发光边框：每段按到光标的距离获得径向光晕强度
	var base_border := Color(1, 1, 1, 0.10 + 0.10 * _hover_t)
	_draw_glow_edge(Rect2(Vector2(0, 0), Vector2(w, 10)), Vector2(1, 0), lp, accent, local_o, base_border, true)
	_draw_glow_edge(Rect2(Vector2(0, h - 10), Vector2(w, 10)), Vector2(1, 0), lp, accent, local_o, base_border, false)
	_draw_glow_edge(Rect2(Vector2(0, 0), Vector2(10, h)), Vector2(0, 1), lp, accent, local_o, base_border, true)
	_draw_glow_edge(Rect2(Vector2(w - 10, 0), Vector2(10, h)), Vector2(0, 1), lp, accent, local_o, base_border, false)

	# 图标瓷贴 .u228-ic（38x38 方形圆角）
	var tile_rect := Rect2(16, 14, 38, 38)
	draw_style_box(UiKit.make_style_box(Color(accent.r, accent.g, accent.b, 0.16), Color(1, 1, 1, 0.08), 1, 10.0, 4.0), tile_rect)
	_draw_icon(tile_rect.get_center(), accent)

	# 标题、状态行
	draw_string(_font_b, Vector2(64, 31), title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#DCE6F2"))
	if status_text != "":
		if status_active:
			var pulse := 0.65 + 0.35 * sin(_time * 5.0)
			draw_rect(Rect2(64, 40, 8, 8), Color(1.0, 0.83, 0.23, pulse))
			draw_string(_font_b, Vector2(77, 49), status_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#FFD166"))
		else:
			draw_string(_font_r, Vector2(64, 49), status_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, accent.lightened(0.15))

	# 主数值与副说明（角色卡让位给 HeroPreview 图标区？统一绘制简洁一致）
	draw_string(_font_b, Vector2(16, 82), value_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, card_font_color)
	if show_progress:
		draw_rect(Rect2(w - 96, 73, 80, 6), Color(1, 1, 1, 0.12))
		draw_rect(Rect2(w - 96, 73, 80 * clampf(progress_ratio, 0.0, 1.0), 6), accent)
	draw_string(_font_r, Vector2(16, 100), sub_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#94A5BD"))

	# 右下方向箭头
	var ar_x := w - 22.0 + _hover_t * 3.0
	var ar_col := accent.lightened(0.2)
	draw_polyline(PackedVector2Array([Vector2(ar_x - 4, h - 16), Vector2(ar_x + 1, h - 11), Vector2(ar_x - 4, h - 6)]), ar_col, 1.6, true)

	if has_focus():
		draw_style_box(UiKit.make_style_box(Color(0, 0, 0, 0), accent, 2, 14.0, 2.0), Rect2(1, 1, w - 2, h - 2))


func _draw_glow_edge(box: Rect2, dir: Vector2, lp: Vector2, accent: Color, local_o: float, base_col: Color, from_start: bool) -> void:
	var steps := maxi(4, int(box.size.x / 10.0)) if dir.x > 0.5 else maxi(4, int(box.size.y / 10.0))
	var step_len := (box.size.x if dir.x > 0.5 else box.size.y) / float(steps)
	for i in range(steps):
		var t := (float(i) + 0.5) / float(steps)
		var seg_center := Vector2(box.position.x + box.size.x * t if dir.x > 0.5 else box.get_center().x,
			box.position.y + box.size.y * t if dir.y > 0.5 else box.get_center().y)
		var d := seg_center.distance_to(Vector2(lp.x, clampf(lp.y, 0.0, size.y)) if dir.x > 0.5 else Vector2(clampf(lp.x, 0.0, size.x), lp.y))
		var g := exp(-pow(d / 85.0, 2.0)) * local_o
		var r: Rect2
		if dir.x > 0.5:
			var y := box.position.y + 0.75 if box.position.y < 5.0 else box.position.y + box.size.y - 0.75
			r = Rect2(box.position.x + i * step_len, y, step_len + 0.5, 1.5)
		else:
			var x := box.position.x + 0.75 if box.position.x < 5.0 else box.position.x + box.size.x - 0.75
			r = Rect2(x, box.position.y + i * step_len, 1.5, step_len + 0.5)
		if g > 0.02:
			# 外发光晕带（7px 柔和光晕，限制在卡片内）
			var halo_r := Rect2(r.position.x - (3.5 if dir.y > 0.5 else 0.0), r.position.y - (3.5 if dir.x > 0.5 else 0.0), r.size.x + (7.0 if dir.y > 0.5 else 0.0), r.size.y + (7.0 if dir.x > 0.5 else 0.0))
			halo_r = halo_r.intersection(Rect2(0, 0, size.x, size.y))
			if halo_r.size.x > 0 and halo_r.size.y > 0:
				draw_rect(halo_r, Color(accent.r, accent.g, accent.b, 0.34 * g))
		var col := base_col.lerp(Color(accent.lightened(0.12).r, accent.lightened(0.12).g, accent.lightened(0.12).b, 1.0), clampf(g * 1.6, 0.0, 1.0))
		draw_rect(r, col)


func _draw_icon(c: Vector2, accent: Color) -> void:
	match kind:
		0:
			# 小火苗：三层橙黄矩形几何火苗
			draw_rect(Rect2(c.x - 8, c.y - 4, 16, 13), accent)
			draw_rect(Rect2(c.x - 5, c.y - 10, 10, 8), accent)
			draw_rect(Rect2(c.x - 3, c.y - 2, 6, 11), Color("#FFE08A"))
			draw_rect(Rect2(c.x - 2, c.y - 6, 4, 5), accent)
		1:
			# 日历
			draw_rect(Rect2(c.x - 10, c.y - 9, 20, 20), accent)
			draw_rect(Rect2(c.x - 10, c.y - 9, 20, 5), accent.darkened(0.25))
			draw_rect(Rect2(c.x - 5, c.y - 1, 4, 4), Color("#172232"))
			draw_rect(Rect2(c.x + 1, c.y - 1, 4, 4), Color("#172232"))
			draw_rect(Rect2(c.x - 5, c.y + 5, 4, 4), Color("#172232"))
		2:
			# 角色方块（带眼睛）
			draw_rect(Rect2(c.x - 10, c.y - 10, 20, 20), body_color)
			draw_rect(Rect2(c.x - 10, c.y - 10, 20, 4), body_color.lightened(0.25))
			draw_rect(Rect2(c.x - 5, c.y - 2, 3, 4), UiKit.C_SLATE_DARK)
			draw_rect(Rect2(c.x + 2, c.y - 2, 3, 4), UiKit.C_SLATE_DARK)
		_:
			# 书册
			draw_rect(Rect2(c.x - 10, c.y - 10, 20, 21), accent)
			draw_rect(Rect2(c.x - 7, c.y - 8, 2, 17), accent.darkened(0.3))
			draw_rect(Rect2(c.x - 3, c.y - 3, 9, 2), Color("#172232"))
			draw_rect(Rect2(c.x - 3, c.y + 1, 7, 2), Color("#172232"))
