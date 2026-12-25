extends StaticBody2D
## 闸门：默认阻挡通行的竖直栅栏，开关触发后向上收起并关闭碰撞。

const BODY := Color("#8B97A3")
const BODY_DARK := Color("#3D4B5C")
const BODY_LIGHT := Color("#C4D0DC")
const ACCENT := Color("#FFC857")

var is_open := false
var _open_anim := 0.0
var _shape: CollisionShape2D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36, 40)
	_shape.shape = rect
	add_child(_shape)
	set_process(true)
	queue_redraw()


func open_gate() -> void:
	if is_open:
		return
	is_open = true
	_shape.set_deferred("disabled", true)
	if AudioManager != null:
		AudioManager.play_sfx("click", -10.0, 0.8)


func _process(delta: float) -> void:
	if is_open and _open_anim < 1.0:
		_open_anim = minf(1.0, _open_anim + delta * 4.0)
		queue_redraw()


func _draw() -> void:
	var lift := 34.0 * _open_anim
	var alpha := 1.0 - 0.72 * _open_anim
	draw_set_transform(Vector2(0, -lift), 0.0, Vector2.ONE)
	draw_rect(Rect2(-18, -20, 36, 40), Color(BODY_DARK.r, BODY_DARK.g, BODY_DARK.b, alpha))
	for x in [-13.0, -4.0, 5.0]:
		draw_rect(Rect2(x, -18, 5, 36), Color(BODY.r, BODY.g, BODY.b, alpha))
		draw_rect(Rect2(x, -18, 5, 3), Color(BODY_LIGHT.r, BODY_LIGHT.g, BODY_LIGHT.b, alpha))
	draw_rect(Rect2(-18, -3, 36, 5), Color(ACCENT.r, ACCENT.g, ACCENT.b, alpha))
	draw_rect(Rect2(-18, 15, 36, 5), Color(ACCENT.r, ACCENT.g, ACCENT.b, alpha))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
