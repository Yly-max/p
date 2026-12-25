extends Area2D
## 弹簧：青色底座 + 黄色顶板，踩上去以固定初速度弹起并触发翻滚。

const SPRING_VELOCITY := -1000.0
const TEAL := Color("#2EC4B6")
const TEAL_DARK := Color("#1B7F76")
const YELLOW := Color("#FFD23F")
const YELLOW_LIGHT := Color("#FFF1A8")
const YELLOW_DARK := Color("#B8860B")

var press := 0.0:
	set(value):
		press = clampf(value, 0.0, 1.0)
		queue_redraw()

var _cooldown := 0.0
var _press_tween: Tween


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	monitorable = false
	monitoring = true

	var shape := CollisionShape2D.new()
	shape.position = Vector2(0, -14)
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 18)
	shape.shape = rect
	add_child(shape)
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown = maxf(0.0, _cooldown - delta)


func _draw() -> void:
	var plate_y := -18.0 + press * 6.0
	# 底座
	draw_rect(Rect2(-18, -8, 36, 8), TEAL_DARK)
	draw_rect(Rect2(-18, -8, 36, 2), TEAL)
	# 中间连接柱
	draw_rect(Rect2(-4, -12, 8, 5), TEAL_DARK)
	# 顶板
	draw_rect(Rect2(-20, plate_y, 40, 8), YELLOW)
	draw_rect(Rect2(-20, plate_y, 40, 2), YELLOW_LIGHT)
	draw_rect(Rect2(-20, plate_y + 6, 40, 2), YELLOW_DARK)


func _on_body_entered(body) -> void:
	if _cooldown > 0.0 or body == null or not body.has_method("bounce"):
		return
	if body.velocity.y < -1.0:
		return
	body.bounce(SPRING_VELOCITY)
	_cooldown = 0.15
	_burst(global_position + Vector2(0, -14), Color("#2EC4B6"), 8, 100.0, 0.40, 5.0)
	if AudioManager != null:
		AudioManager.play_sfx("spring")
	if _press_tween != null and _press_tween.is_valid():
		_press_tween.kill()
	press = 1.0
	_press_tween = create_tween()
	_press_tween.tween_property(self, "press", 0.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _burst(pos: Vector2, color: Color, count: int, speed: float, lifetime: float, size_px: float) -> void:
	var fx := get_tree().get_first_node_in_group("effects")
	if fx != null:
		fx.call("burst", pos, color, count, speed, lifetime, size_px)
