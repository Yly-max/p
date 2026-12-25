extends Area2D
## 齿轮锯齿：高速旋转的齿状圆盘，可静止嵌入地形或沿轨道巡逻，碰到玩家即致命。
## 外观延续矩形几何风格：8 枚矩形锯齿 + 深色盘体 + 高光内芯。

const STEEL := Color("#D94452")
const STEEL_LIGHT := Color("#FF8A94")
const STEEL_DARK := Color("#6E1B25")
const HUB := Color("#F7E9DA")
const RADIUS := 17.0

var from_pos := Vector2.ZERO
var to_pos := Vector2.ZERO
var speed := 0.0
var spin_speed := 5.2
var _going_to := true
var _time := 0.0


func _ready() -> void:
	collision_layer = 3
	collision_mask = 2
	monitorable = false
	monitoring = true
	position = from_pos
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = RADIUS
	shape.shape = circle
	add_child(shape)
	body_entered.connect(_on_body_entered)
	set_process(true)


func _physics_process(delta: float) -> void:
	_time += delta
	if speed > 0.0 and from_pos.distance_to(to_pos) >= 0.5:
		var target := to_pos if _going_to else from_pos
		position = position.move_toward(target, speed * delta)
		if position.distance_to(target) <= 0.01:
			position = target
			_going_to = not _going_to
	queue_redraw()


func _process(delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	# 外圈警示轮廓
	draw_rect(Rect2(-19, -19, 38, 38), Color(0.43, 0.11, 0.15, 0.25))
	draw_set_transform(Vector2.ZERO, _time * spin_speed, Vector2.ONE)
	# 8 枚矩形锯齿
	for i in range(8):
		var a := TAU * float(i) / 8.0
		draw_set_transform(Vector2.ZERO, _time * spin_speed + a, Vector2.ONE)
		draw_rect(Rect2(RADIUS - 6.0, -4.5, 9.0, 9.0), STEEL_DARK)
		draw_rect(Rect2(RADIUS - 4.5, -3.0, 6.5, 6.0), STEEL_LIGHT)
	draw_set_transform(Vector2.ZERO, _time * spin_speed, Vector2.ONE)
	# 盘体
	draw_rect(Rect2(-14, -14, 28, 28), STEEL_DARK)
	draw_rect(Rect2(-12, -12, 24, 24), STEEL)
	draw_rect(Rect2(-12, -12, 24, 3), STEEL_LIGHT)
	# 十字辐条
	draw_rect(Rect2(-11, -2, 22, 4), STEEL_DARK)
	draw_rect(Rect2(-2, -11, 4, 22), STEEL_DARK)
	# 中心轴
	draw_rect(Rect2(-5, -5, 10, 10), HUB)
	draw_rect(Rect2(-2, -2, 4, 4), STEEL_DARK)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _on_body_entered(body) -> void:
	if body != null and body.has_method("die"):
		body.die()
