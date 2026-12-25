extends Control
## 菜单背景：主题色奶油底、矩形剪影、地面平台，以及一只会原地跳跃翻滚的主题色方块主角。

const UiKit = preload("res://scripts/ui/UiKit.gd")

var show_hero := true
var animate_hero := true
var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(show_hero and animate_hero)
	resized.connect(queue_redraw)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(0, 0, w, h), UiKit.C_BG)

	# 右侧大色块，给主角一个视觉落脚点
	draw_rect(Rect2(w * 0.56, 0, w * 0.44, h), UiKit.C_ACCENT_PALE)
	draw_rect(Rect2(w * 0.60, h * 0.14, 120, 120), UiKit.C_ACCENT_PALE_2)
	draw_rect(Rect2(w * 0.93, h * 0.22, 54, 54), UiKit.C_ACCENT_PALE_2)
	draw_rect(Rect2(w * 0.57, h * 0.62, 40, 40), UiKit.C_ACCENT_PALE_2)
	draw_rect(Rect2(w * 0.88, h * 0.70, 76, 76), UiKit.C_ACCENT_PALE)

	var ground_y := h - 64.0
	if show_hero:
		_draw_floating_collectibles(w, h)

	# 地面平台
	draw_rect(Rect2(0, ground_y, w, 64), UiKit.C_SLATE)
	draw_rect(Rect2(0, ground_y, w, 8), UiKit.C_SLATE_LIGHT)
	var tick_x := 40.0
	while tick_x < w:
		draw_rect(Rect2(tick_x, ground_y + 22, 26, 4), Color("#3D4D62"))
		tick_x += 160.0

	if not show_hero:
		return

	# 主角跳跃循环：每 3.2 秒跳一次，空中完成 360° 翻滚
	var period := 3.2
	var jump_dur := 0.9
	var phase := fmod(_time, period)
	var jump_t := clampf(phase / jump_dur, 0.0, 1.0)
	var airborne := phase < jump_dur
	var height := 0.0
	var rot := 0.0
	if airborne:
		height = 4.0 * 78.0 * jump_t * (1.0 - jump_t)
		rot = TAU * (1.0 - pow(1.0 - jump_t, 3.0))
		if jump_t >= 1.0:
			rot = 0.0

	var cx := w * 0.79
	var cy := ground_y - 48.0 - height

	var shadow_alpha := 0.18 * (1.0 - clampf(height / 140.0, 0.0, 0.8))
	draw_rect(Rect2(cx - 52, ground_y - 6, 104, 8), Color(0.1, 0.14, 0.2, shadow_alpha))

	# 主角：5 个矩形（描边 / 主体 / 高光 / 双眼），只换颜色不改造型
	draw_set_transform(Vector2(cx, cy), rot, Vector2.ONE)
	draw_rect(Rect2(-48, -48, 96, 96), UiKit.C_ORANGE_DARK)
	draw_rect(Rect2(-40, -40, 80, 80), UiKit.C_ORANGE)
	draw_rect(Rect2(-30, -30, 14, 14), UiKit.C_ORANGE_LIGHT)
	draw_rect(Rect2(-22, -4, 12, 24), Color("#2A1A12"))
	draw_rect(Rect2(10, -4, 12, 24), Color("#2A1A12"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_floating_collectibles(w: float, h: float) -> void:
	var items := [
		[Vector2(w * 0.63, h * 0.24), 18.0, 0.0],
		[Vector2(w * 0.94, h * 0.40), 14.0, 1.4],
		[Vector2(w * 0.68, h * 0.42), 12.0, 2.6],
	]
	for item in items:
		var base: Vector2 = item[0]
		var sz: float = item[1]
		var ph: float = item[2]
		var bob := sin(_time * 2.2 + ph) * 6.0
		var p := base + Vector2(0, bob)
		draw_rect(Rect2(p.x - sz * 0.5 - 2, p.y - sz * 0.5 - 2, sz + 4, sz + 4), UiKit.C_YELLOW_DARK)
		draw_rect(Rect2(p.x - sz * 0.5, p.y - sz * 0.5, sz, sz), UiKit.C_YELLOW)
		draw_rect(Rect2(p.x - sz * 0.2, p.y - sz * 0.2, sz * 0.4, sz * 0.4), UiKit.C_YELLOW_LIGHT)
