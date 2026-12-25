extends Node2D
## 翻滚残影：一个旋转的主题色方块轮廓，快速淡出。

const UiKit = preload("res://scripts/ui/UiKit.gd")

var angle := 0.0
var alpha := 0.22
var life := 0.26
var max_life := 0.26


func _process(delta: float) -> void:
	life -= delta
	queue_redraw()
	if life <= 0.0:
		queue_free()


func _draw() -> void:
	var a := alpha * clampf(life / max(max_life, 0.001), 0.0, 1.0)
	draw_set_transform(Vector2.ZERO, angle, Vector2.ONE)
	var dark := UiKit.C_ORANGE_DARK
	var body := UiKit.C_ORANGE
	draw_rect(Rect2(-16, -16, 32, 32), Color(dark.r, dark.g, dark.b, a))
	draw_rect(Rect2(-13, -13, 26, 26), Color(body.r, body.g, body.b, a * 0.85))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
