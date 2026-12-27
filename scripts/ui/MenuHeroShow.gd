# <!-- 自绘开场舞台循环演出（非 Lucian 元素）：方块主角在舞台底部自动跑酷、翻滚、弹簧弹起、收金币 -->
extends Control
## 开场舞台循环演出：橙色方块主角沿平台奔跑、跳过尖刺、触发弹簧高抛翻滚、接住收集方块。
## 纯代码几何绘制，随角色主题色实时变化，点击舞台此区域可让主角立即起跳。

const UiKit = preload("res://scripts/ui/UiKit.gd")

var reduced_motion := false
var _time := 0.0
var _boost := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func trigger_jump() -> void:
	_boost = true
	_time = fmod(_time, 6.4) + 0.9


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 50.0 or h < 20.0:
		return

	# 6.4s 一个循环：跑 → 跳尖刺 → 跑 → 弹簧高抛 → 落地收宝石
	var period := 6.4
	var ph := fmod(_time, period)
	var track_x := 30.0
	var track_w := w - 60.0
	var ground_y := h - 8.0

	# 赛道分段（左平台 0~42%，中段缺口与尖刺，右平台 52%~100%）
	var gap_a := track_x + track_w * 0.36
	var gap_b := track_x + track_w * 0.48
	draw_rect(Rect2(track_x - 16, ground_y, gap_a - track_x + 16, 5), UiKit.C_SLATE_LIGHT)
	draw_rect(Rect2(gap_b, ground_y, track_x + track_w - gap_b + 16, 5), UiKit.C_SLATE_LIGHT)
	# 尖刺（矩形三角感由三根小方块组成）
	for sx in [gap_a - 52.0, gap_a - 38.0, gap_b + 30.0]:
		draw_rect(Rect2(sx - 6, ground_y - 6, 12, 6), Color("#E63946"))
		draw_rect(Rect2(sx - 3, ground_y - 10, 6, 4), Color("#FF7A84"))

	# 弹簧位置（右侧平台前）
	var spring_x := track_x + track_w * 0.68
	draw_rect(Rect2(spring_x - 12, ground_y - 4, 24, 4), UiKit.C_TEAL_DARK)
	draw_rect(Rect2(spring_x - 11, ground_y - 10, 22, 5), Color("#FFD23F"))

	# 计算主角位置（4.8s 内完成全轨道行进，剩余 1.6s 站在终点呼吸庆祝）
	var run_t := clampf(ph / 4.9, 0.0, 1.0)
	var hx := track_x + run_t * track_w
	var ground_off := -24.0
	var jump_h := 0.0
	var rot := 0.0

	# 第一段跳跃过尖刺与缺口（run_t 0.24..0.44）
	if run_t > 0.20 and run_t < 0.42:
		var u := (run_t - 0.20) / 0.22
		jump_h = sin(u * PI) * 44.0
		rot = TAU * u
	elif run_t >= 0.58 and run_t < 0.88:
		# 弹簧高抛（过弹簧点后高高弹起，弧线更饱满）
		var u := (run_t - 0.58) / 0.30
		jump_h = sin(u * PI) * (h * 0.66)
		rot = TAU * minf(1.0, u * 1.25)
		if u > 0.1 and u < 0.9:
			# 弹簧滞空顶部旋转减速
			rot = TAU * clampf(u * 1.1, 0.0, 1.0)

	# 庆祝段轻微小跳
	if ph >= 4.9 and ph < 5.7:
		var u := (ph - 4.9) / 0.8
		jump_h = absf(sin(u * PI * 2.0)) * 14.0
		rot = 0.0

	var body_col := UiKit.C_ORANGE
	var draw_y := ground_y + ground_off - jump_h
	# 方块尾迹残影（空中时 3 个渐淡方块）
	if jump_h > 8.0 and not reduced_motion:
		for g in range(1, 4):
			var gx := hx - float(g) * 14.0
			var gy := draw_y + float(g) * jump_h * 0.035
			draw_rect(Rect2(gx - 11, gy - 11, 22, 22), Color(body_col.r, body_col.g, body_col.b, 0.26 / float(g)))

	_draw_square_hero(Vector2(hx, draw_y), 24.0, rot, body_col)

	# 弹簧上方悬浮一枚收集方块（随主角高抛点亮）
	var gem_pos := Vector2(spring_x + 58.0, ground_y - h * 0.58)
	var gem_pulse := 1.0 + 0.12 * sin(_time * 5.0)
	var gs := 11.0 * gem_pulse
	draw_rect(Rect2(gem_pos.x - gs * 0.5, gem_pos.y - gs * 0.5, gs, gs), Color("#FFD23F"))
	draw_rect(Rect2(gem_pos.x - gs * 0.25, gem_pos.y - gs * 0.25, gs * 0.5, gs * 0.5), Color("#FFF1A8"))
	if run_t > 0.72 and run_t < 0.88:
		# 吃到收集方块：四散纸屑小方块
		var bt := (run_t - 0.72) / 0.16
		for k in range(8):
			var ang := TAU * float(k) / 8.0
			var dist := 8.0 + bt * 28.0
			var pp := gem_pos + Vector2(cos(ang), sin(ang)) * dist
			draw_rect(Rect2(pp.x - 2, pp.y - 2, 4, 4), Color(1, 0.82, 0.25, 1.0 - bt))


func _draw_square_hero(center: Vector2, sz: float, rot: float, col: Color) -> void:
	var half := sz * 0.5
	var pts := PackedVector2Array([
		center + Vector2(-half, -half).rotated(rot),
		center + Vector2(half, -half).rotated(rot),
		center + Vector2(half, half).rotated(rot),
		center + Vector2(-half, half).rotated(rot),
	])
	draw_colored_polygon(pts, col)
	# 顶高光边（沿旋转方向偏移）
	var top_c := center + Vector2(0, -half + 2.0).rotated(rot)
	draw_line(center + Vector2(-half + 3, -half + 2).rotated(rot), center + Vector2(half - 3, -half + 2).rotated(rot), col.lightened(0.28), 3.0)
	# 双眼（沿旋转角摆放）
	var e1 := center + Vector2(-4.5, -1.5).rotated(rot)
	var e2 := center + Vector2(4.5, -1.5).rotated(rot)
	draw_rect(Rect2(e1.x - 1.8, e1.y - 2.2, 3.6, 4.4), UiKit.C_SLATE_DARK)
	draw_rect(Rect2(e2.x - 1.8, e2.y - 2.2, 3.6, 4.4), UiKit.C_SLATE_DARK)
