extends Area2D
## 巡逻危险块：在起止格之间匀速往返，碰到玩家即致命；外观为旋转的红色矩形尖刺块。

const SIZE := 36.0
const RED := Color("#E63946")
const RED_LIGHT := Color("#FF7A84")
const RED_DARK := Color("#8D1B26")

var from_pos := Vector2.ZERO
var to_pos := Vector2.ZERO
var speed := 60.0
var _going_to := true
var _time := 0.0


func _ready() -> void:
	collision_layer = 3
	collision_mask = 2
	monitorable = false
	monitoring = true
	position = from_pos
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(SIZE, SIZE)
	shape.shape = rect
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_time += delta
	if from_pos.distance_to(to_pos) >= 0.5:
		var target := to_pos if _going_to else from_pos
		position = position.move_toward(target, speed * delta)
		if position.distance_to(target) <= 0.01:
			position = target
			_going_to = not _going_to
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, _time * 2.4, Vector2.ONE)
	draw_rect(Rect2(-18, -18, 36, 36), RED)
	draw_rect(Rect2(-18, -18, 36, 4), RED_LIGHT)
	draw_rect(Rect2(-18, 14, 36, 4), RED_DARK)
	for x in [-12.0, -2.0, 8.0]:
		draw_rect(Rect2(x, -14, 4, 28), RED_DARK)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(Rect2(-5, -5, 10, 10), RED_LIGHT)


func _on_body_entered(body) -> void:
	if body != null and body.has_method("die"):
		body.die()
