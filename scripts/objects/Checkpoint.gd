extends Area2D
## 检查点：灰色旗面在激活后变为青色，并记录复活位置。

signal activated(checkpoint)

const GREY := Color("#8B97A3")
const GREY_LIGHT := Color("#B4BDC6")
const TEAL := Color("#2EC4B6")
const TEAL_LIGHT := Color("#8FE3DB")
const SLATE := Color("#2D3A4B")

var respawn_position := Vector2.ZERO
var is_active := false:
	set(value):
		is_active = value
		queue_redraw()


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	monitorable = false
	monitoring = true

	var shape := CollisionShape2D.new()
	shape.position = Vector2(0, -24)
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36, 48)
	shape.shape = rect
	add_child(shape)
	body_entered.connect(_on_body_entered)

	respawn_position = global_position + Vector2(0, -16.0)
	if GameManager != null and GameManager.has_checkpoint and GameManager.run_checkpoint.is_equal_approx(respawn_position):
		is_active = true
	queue_redraw()


func _draw() -> void:
	var pole := TEAL if is_active else GREY
	var flag := TEAL if is_active else GREY
	var flag_top := TEAL_LIGHT if is_active else GREY_LIGHT
	# 底座
	draw_rect(Rect2(-12, -4, 24, 4), SLATE)
	# 旗杆
	draw_rect(Rect2(-2, -42, 4, 42), pole)
	# 旗面
	draw_rect(Rect2(2, -40, 20, 13), flag)
	draw_rect(Rect2(2, -40, 20, 3), flag_top)
	if is_active:
		draw_rect(Rect2(2, -27, 14, 3), flag_top)


func _on_body_entered(body) -> void:
	if is_active or body == null or not body.has_method("die"):
		return
	if bool(body.get("dead")):
		return
	is_active = true
	_burst(global_position + Vector2(0, -24), Color("#2EC4B6"), 8, 90.0, 0.45, 5.0)
	GameManager.set_checkpoint(respawn_position)
	if AudioManager != null:
		AudioManager.play_sfx("checkpoint")
	activated.emit(self)

func _burst(pos: Vector2, color: Color, count: int, speed: float, lifetime: float, size_px: float) -> void:
	var fx := get_tree().get_first_node_in_group("effects")
	if fx != null:
		fx.call("burst", pos, color, count, speed, lifetime, size_px)
