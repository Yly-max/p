extends Control
## 角色预览：与原主角完全相同的 5 矩形造型（描边 / 主体 / 高光 / 双眼），仅替换配色。

var body_color := Color("#FF8A1F")
var outline_color := Color("#8F4F04")
var highlight_color := Color("#FFC46B")
var hero_size := 96.0
var animate := false
var show_floor := false
var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(animate)


func set_colors(body: Color, outline: Color, highlight: Color) -> void:
	body_color = body
	outline_color = outline
	highlight_color = highlight
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var sz := hero_size
	var height := 0.0
	var rot := 0.0
	if animate:
		var period := 2.2
		var dur := 0.78
		var phase := fmod(_time, period)
		if phase < dur:
			var t := clampf(phase / dur, 0.0, 1.0)
			height = 4.0 * sz * 0.52 * t * (1.0 - t)
			rot = TAU * (1.0 - pow(1.0 - t, 3.0))
			if t >= 1.0:
				rot = 0.0
	if show_floor:
		draw_rect(Rect2(c.x - sz * 1.25, size.y - 14.0, sz * 2.5, 10.0), Color(outline_color.r, outline_color.g, outline_color.b, 0.22))
		draw_rect(Rect2(c.x - sz * 0.9, size.y - 22.0, sz * 1.8, 8.0), Color(0.1, 0.14, 0.2, 0.10))
	var cy := c.y - height - (8.0 if show_floor else 0.0)
	draw_set_transform(Vector2(c.x, cy), rot, Vector2.ONE)
	var k := sz / 96.0
	draw_rect(Rect2(-48.0 * k, -48.0 * k, 96.0 * k, 96.0 * k), outline_color)
	draw_rect(Rect2(-40.0 * k, -40.0 * k, 80.0 * k, 80.0 * k), body_color)
	draw_rect(Rect2(-30.0 * k, -30.0 * k, 14.0 * k, 14.0 * k), highlight_color)
	draw_rect(Rect2(-22.0 * k, -4.0 * k, 12.0 * k, 24.0 * k), Color("#2A1A12"))
	draw_rect(Rect2(10.0 * k, -4.0 * k, 12.0 * k, 24.0 * k), Color("#2A1A12"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
