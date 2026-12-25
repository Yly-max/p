extends Node2D
## 关卡背景：以当前角色主题色为基准色相生成天空与矩形剪影，随关卡主题做小幅色相/饱和度变化。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const ThemePalette = preload("res://scripts/data/ThemePalette.gd")

var theme_name := "cream"
var world_size := Vector2(1280, 720)
var level_seed := 1


func configure(p_theme: String, p_world_size: Vector2, p_seed: int) -> void:
	theme_name = p_theme
	world_size = p_world_size
	level_seed = p_seed
	queue_redraw()


func _draw() -> void:
	var palette: Dictionary = ThemePalette.level_background(theme_name, UiKit.C_ORANGE)
	var bg: Color = palette["bg"]
	var far: Color = palette["far"]
	var near: Color = palette["near"]
	var accent: Color = palette["accent"]
	var w := world_size.x
	var h := world_size.y

	# 覆盖超出关卡边界的可视区域（竖塔两侧留白也保持主题底色）
	draw_rect(Rect2(-2400, -1200, w + 4800, h + 2400), bg)

	var rng := RandomNumberGenerator.new()
	rng.seed = level_seed * 7919 + 17

	for i in range(24):
		var sz := float(rng.randi_range(22, 64))
		var x := rng.randf_range(-1200.0, w + 600.0)
		var y := rng.randf_range(40.0, h * 0.55)
		draw_rect(Rect2(x, y, sz, sz), accent)
		if i % 3 == 0:
			var inner := sz * 0.42
			draw_rect(Rect2(x + sz * 0.29, y + sz * 0.29, inner, inner), bg)

	var horizon_far := h * 0.88
	var x_far := -1800.0
	while x_far < w + 1800.0:
		var bw := float(rng.randi_range(70, 170))
		var bh := float(rng.randi_range(90, 250))
		draw_rect(Rect2(x_far, horizon_far - bh, bw, bh + h * 0.2), far)
		x_far += bw + float(rng.randi_range(8, 36))

	var x_near := -1820.0
	while x_near < w + 1820.0:
		var nw := float(rng.randi_range(110, 220))
		var nh := float(rng.randi_range(50, 140))
		draw_rect(Rect2(x_near, h - nh, nw, nh), near)
		draw_rect(Rect2(x_near, h - nh, nw, 5.0), accent)
		x_near += nw + float(rng.randi_range(16, 52))
