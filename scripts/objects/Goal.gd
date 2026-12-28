extends Area2D
## 终点：青色矩形门框，内部亮色矩形轻微呼吸闪烁；玩家触碰即过关。

signal reached

const TEAL := Color("#2EC4B6")
const TEAL_DARK := Color("#1B7F76")
const TEAL_LIGHT := Color("#8FE3DB")

var _reached := false
var _time := 0.0


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	monitorable = false
	monitoring = true

	var shape := CollisionShape2D.new()
	shape.position = Vector2(0, -28)
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36, 56)
	shape.shape = rect
	add_child(shape)
	body_entered.connect(_on_body_entered)
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	if _reached:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_time * 4.0)
	# 信标扩散方环：每 1.8s 一圈向外扩散的细方框，远距也能注意到终点
	var wave := fmod(_time, 1.8) / 1.8
	var grow := wave * 18.0
	var halo_col := Color(0.18, 0.77, 0.71, (1.0 - wave) * 0.52)
	draw_rect(Rect2(-22 - grow, -58 - grow * 0.6, 44 + grow * 2.0, 58 + grow * 1.2), halo_col, false, 2.0)
	# 门内上升的细小光点方块
	for i in range(3):
		var ry := -12.0 - fmod(_time * 24.0 + float(i) * 14.0, 32.0)
		draw_rect(Rect2(-8.0 + float(i) * 6.0, ry, 3, 3), Color(1, 1, 1, 0.65))
	# 地垫
	draw_rect(Rect2(-24, -4, 48, 4), TEAL_DARK)
	# 门框：两根竖矩形 + 一根横矩形
	draw_rect(Rect2(-22, -56, 6, 52), TEAL)
	draw_rect(Rect2(16, -56, 6, 52), TEAL)
	draw_rect(Rect2(-22, -58, 44, 6), TEAL)
	# 门内亮面
	draw_rect(Rect2(-16, -50, 32, 46), TEAL_LIGHT)
	draw_rect(Rect2(-10, -42, 20, 30), Color(0.91, 1.0, 0.99, 0.55 + 0.35 * pulse))
	draw_rect(Rect2(-4, -36, 8, 18), Color(1, 1, 1, 0.65 + 0.25 * pulse))


func _on_body_entered(body) -> void:
	if _reached or body == null or not body.has_method("die"):
		return
	if bool(body.get("dead")):
		return
	_reached = true
	_burst(global_position + Vector2(0, -28), Color("#8FE3DB"), 14, 140.0, 0.60, 6.0)
	if AudioManager != null:
		AudioManager.play_sfx("win")
	reached.emit()

func _burst(pos: Vector2, color: Color, count: int, speed: float, lifetime: float, size_px: float) -> void:
	var fx := get_tree().get_first_node_in_group("effects")
	if fx != null:
		fx.call("burst", pos, color, count, speed, lifetime, size_px)
