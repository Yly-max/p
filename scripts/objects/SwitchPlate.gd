extends Area2D
## 压力开关：踩上后永久打开本关所有闸门（D），并发出信号让关卡控制器联动。

signal switch_activated(switch_node)

const BASE := Color("#2D3A4B")
const BUTTON := Color("#FFC857")
const BUTTON_DARK := Color("#B57B10")
const ACTIVE := Color("#43C97A")

var is_active := false


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	monitorable = false
	monitoring = true
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36, 26)
	shape.position = Vector2(0, -13)
	shape.shape = rect
	add_child(shape)
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _draw() -> void:
	var c := ACTIVE if is_active else BUTTON
	var cd := Color("#1F7A4A") if is_active else BUTTON_DARK
	draw_rect(Rect2(-20, -4, 40, 4), BASE)
	draw_rect(Rect2(-16, -10 if is_active else -7, 32, 6), cd)
	draw_rect(Rect2(-14, -12 if is_active else -9, 28, 4), c)
	draw_rect(Rect2(-10, -12 if is_active else -9, 8, 4), c.lightened(0.3))


func _on_body_entered(body) -> void:
	if is_active or body == null or not body.has_method("die"):
		return
	if bool(body.get("dead")):
		return
	is_active = true
	queue_redraw()
	_burst(global_position + Vector2(0, -10), ACTIVE, 10, 100.0, 0.45, 5.0)
	if AudioManager != null:
		AudioManager.play_sfx("checkpoint", -8.0, 1.2)
	switch_activated.emit(self)


func _burst(pos: Vector2, color: Color, count: int, speed: float, lifetime: float, size_px: float) -> void:
	var fx := get_tree().get_first_node_in_group("effects")
	if fx != null:
		fx.call("burst", pos, color, count, speed, lifetime, size_px)
