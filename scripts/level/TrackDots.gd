extends Node2D
## 移动平台轨迹提示：用一串小矩形点出往返路径。

const DOT_COLOR := Color(0.18, 0.45, 0.5, 0.38)

var from_pos := Vector2.ZERO
var to_pos := Vector2.ZERO


func configure(p_from: Vector2, p_to: Vector2) -> void:
	from_pos = p_from
	to_pos = p_to
	queue_redraw()


func _draw() -> void:
	var delta := to_pos - from_pos
	var length := delta.length()
	if length < 1.0:
		return
	var dir := delta / length
	var t := 0.0
	while t <= length:
		var p := from_pos + dir * t
		draw_rect(Rect2(p.x - 2.0, p.y - 2.0, 4.0, 4.0), DOT_COLOR)
		t += 18.0
