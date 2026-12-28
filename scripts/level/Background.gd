extends Node2D
## 关卡背景：以当前角色主题色为基准色相生成天空与几何建筑剪影，并按 6 个章节主题绘制专属远景几何风貌。
## 纯静态 draw_rect 绘制（无逐帧重绘），不消耗物理/碰撞开销，视觉更丰满但完全不影响关卡手感与解法。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const ThemePalette = preload("res://scripts/data/ThemePalette.gd")

var theme_name := "cream"
var world_size := Vector2(1280, 720)
var level_seed := 1
var chapter_index := 0


func configure(p_theme: String, p_world_size: Vector2, p_seed: int, p_chapter: int = -1) -> void:
	theme_name = p_theme
	world_size = p_world_size
	level_seed = p_seed
	if p_chapter >= 0:
		chapter_index = clampi(p_chapter, 0, 5)
	else:
		chapter_index = clampi((p_seed - 1) / 10, 0, 5)
	queue_redraw()


func _draw() -> void:
	var palette: Dictionary = ThemePalette.level_background(theme_name, UiKit.C_ORANGE)
	var bg: Color = palette["bg"]
	var far: Color = palette["far"]
	var near: Color = palette["near"]
	var accent: Color = palette["accent"]
	var w := world_size.x
	var h := world_size.y

	# 覆盖超出关卡边界的可视区域
	draw_rect(Rect2(-2400, -1200, w + 4800, h + 2400), bg)

	# 高空斜向光束（极低透明度宽色带，静态，营造通透空气感）
	var rng := RandomNumberGenerator.new()
	rng.seed = level_seed * 7919 + 17
	for i in range(5):
		var sx := -600.0 + float(i) * (w + 900.0) / 4.5 + rng.randf_range(-60, 60)
		draw_rect(Rect2(sx, -600, 180.0 + float(i % 2) * 90.0, h + 600.0), Color(accent.r, accent.g, accent.b, 0.032))

	# 天际虚线基准尺（两条低对比度虚线，给远景层次刻度）
	for hy in [h * 0.33, h * 0.55]:
		var dx := -1800.0
		while dx < w + 1800.0:
			draw_rect(Rect2(dx, hy, 28, 2), Color(accent.r, accent.g, accent.b, 0.11))
			dx += 48.0

	# 章节专属几何风貌层（在远山之前、天空之中）
	_draw_chapter_motif(bg, accent, far, h)

	# 悬浮小方块（保留原版元素，略细化明暗）
	for i in range(26):
		var sz := float(rng.randi_range(22, 64))
		var x := rng.randf_range(-1200.0, w + 600.0)
		var y := rng.randf_range(40.0, h * 0.55)
		draw_rect(Rect2(x, y, sz, sz), accent)
		if i % 3 == 0:
			var inner := sz * 0.42
			draw_rect(Rect2(x + sz * 0.29, y + sz * 0.29, inner, inner), bg)

	# 远景建筑群（带几何窗格镂空，像真正的微缩城市而非纯色条）
	var horizon_far := h * 0.88
	var x_far := -1800.0
	while x_far < w + 1800.0:
		var bw := float(rng.randi_range(70, 170))
		var bh := float(rng.randi_range(90, 250))
		var top := horizon_far - bh
		draw_rect(Rect2(x_far, top, bw, bh + h * 0.2), far)
		# 屋顶装饰檐口
		draw_rect(Rect2(x_far - 4, top, bw + 8, 6), far.lightened(0.08))
		# 窗格点阵（镂空透出天空色）
		var wx := x_far + 14.0
		while wx < x_far + bw - 18.0:
			var wy := top + 18.0
			while wy < top + bh - 20.0:
				draw_rect(Rect2(wx, wy, 7, 10), bg)
				wy += 26.0
			wx += 22.0
		x_far += bw + float(rng.randi_range(8, 36))

	# 近景低矮建筑与主题色压顶线
	var x_near := -1820.0
	while x_near < w + 1800.0:
		var nw := float(rng.randi_range(110, 220))
		var nh := float(rng.randi_range(50, 140))
		draw_rect(Rect2(x_near, h - nh, nw, nh), near)
		draw_rect(Rect2(x_near, h - nh, nw, 5.0), accent)
		# 近景竖向分割细线
		var sx := x_near + 34.0
		while sx < x_near + nw - 20.0:
			draw_rect(Rect2(sx, h - nh + 14.0, 2.0, nh - 20.0), near.darkened(0.06))
			sx += 36.0
		x_near += nw + float(rng.randi_range(16, 52))


func _draw_chapter_motif(bg: Color, accent: Color, far: Color, h: float) -> void:
	var ccol := Color(accent.r, accent.g, accent.b, 0.24)
	var lcol := Color(accent.r, accent.g, accent.b, 0.21)
	match chapter_index:
		0:
			# 第一章「起跳」：干净的阶梯轮廓与方框台阶
			for bx in range(-1200, 2600, 420):
				for st in range(4):
					var sx := float(bx + st * 56)
					var sy := h * 0.72 - float(st) * 34.0
					draw_rect(Rect2(sx, sy, 52, 52), lcol, false, 2.0)
		1:
			# 第二章「弹力」：向上递升的同心弹簧环（方环）
			for cx in range(-1000, 2600, 460):
				var c := Vector2(cx, h * 0.44)
				for k in range(3):
					var sz := 48.0 + float(k) * 38.0
					draw_rect(Rect2(c.x - sz * 0.5, c.y - sz * 0.5, sz, sz), Color(lcol.r, lcol.g, lcol.b, 0.16 - float(k) * 0.03), false, 3.0)
		2:
			# 第三章「锋芒」：整齐的锯齿折线与几何三角带（小方块阵列拼出斜线）
			for base_x in range(-1200, 2600, 380):
				for tooth in range(3):
					for step in range(6):
						draw_rect(Rect2(base_x + tooth * 72 + step * 6, h * 0.50 - step * 11, 6, 6), ccol)
						draw_rect(Rect2(base_x + tooth * 72 + 30 + step * 6, h * 0.50 - 55 + step * 11, 6, 6), ccol)
		3:
			# 第四章「流转」：冰晶菱形轮廓与流线（draw_rect + 旋转）
			for cx in range(-1000, 2600, 340):
				for row in range(2):
					var p := Vector2(cx + float(row) * 80, h * (0.30 + float(row) * 0.20))
					draw_set_transform(p, PI * 0.25, Vector2.ONE)
					draw_rect(Rect2(-28, -28, 56, 56), lcol, false, 2.0)
					draw_rect(Rect2(-16, -16, 32, 32), Color(lcol.r, lcol.g, lcol.b, 0.22), false, 2.0)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		4:
			# 第五章「折跃」：成对门框与空间折线虚线连接
			for bx in range(-1100, 2500, 480):
				var a := Vector2(bx, h * 0.36)
				var b := Vector2(bx + 220, h * 0.52)
				draw_rect(Rect2(a.x - 20, a.y - 30, 40, 60), lcol, false, 3.0)
				draw_rect(Rect2(b.x - 20, b.y - 30, 40, 60), lcol, false, 3.0)
				# 连接虚线（模拟空间折跃路径）
				for d in range(12):
					var t := float(d) / 12.0
					var p: Vector2 = a.lerp(b, t) + Vector2(0, -sin(t * PI) * 34.0)
					draw_rect(Rect2(p.x - 2, p.y - 2, 4, 4), ccol)
		_:
			# 第六章「归途」：十字星芒与坐标点阵
			for gx in range(-1100, 2600, 180):
				for gy in range(90, int(h * 0.62), 110):
					var c := Vector2(gx, gy)
					draw_rect(Rect2(c.x - 12, c.y - 2, 24, 4), ccol)
					draw_rect(Rect2(c.x - 2, c.y - 12, 4, 24), ccol)
					draw_rect(Rect2(c.x - 3, c.y - 3, 6, 6), Color(accent.r, accent.g, accent.b, 0.28))
