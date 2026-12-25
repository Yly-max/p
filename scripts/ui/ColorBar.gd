extends Control
## 颜色渐变条：作为滑杆背景（色相 / 饱和度 / 明度）。

var mode := "hue"
var base_color := Color("#FF8A1F")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func configure(p_mode: String, p_base: Color) -> void:
	mode = p_mode
	base_color = p_base
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	var n := 48
	for i in range(n):
		var t := float(i) / float(n - 1)
		var c: Color
		if mode == "hue":
			c = Color.from_hsv(t, clampf(base_color.s, 0.55, 0.95), clampf(maxf(base_color.v, 0.8), 0.0, 1.0))
		elif mode == "sat":
			c = Color.from_hsv(base_color.h, t, base_color.v)
		else:
			c = Color.from_hsv(base_color.h, base_color.s, t)
		draw_rect(Rect2(t * w - w / float(n), 0.0, w / float(n) + 1.0, h), c)
	draw_rect(Rect2(-2, -2, w + 4, h + 4), Color(0.176, 0.227, 0.294), false, 2.0)
