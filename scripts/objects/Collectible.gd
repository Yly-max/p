extends Area2D
## 收集品：黄色小方块，上下浮动并轻微旋转；碰撞判定比视觉略大，拾取更宽容。

signal collected(collectible)

const YELLOW := Color("#FFD23F")
const YELLOW_LIGHT := Color("#FFF1A8")
const YELLOW_DARK := Color("#B8860B")

var _time := 0.0
var _phase := 0.0
var _collected := false


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	monitorable = false
	monitoring = true
	_phase = position.x * 0.013 + position.y * 0.007

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(24, 24)
	shape.shape = rect
	add_child(shape)
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _process(delta: float) -> void:
	if _collected:
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	var bob := sin(_time * 3.0 + _phase) * 3.0
	var angle := sin(_time * 1.6 + _phase) * 0.28
	draw_set_transform(Vector2(0, bob), angle, Vector2.ONE)
	draw_rect(Rect2(-7, -7, 14, 14), YELLOW_DARK)
	draw_rect(Rect2(-5, -5, 10, 10), YELLOW)
	draw_rect(Rect2(-2, -2, 4, 4), YELLOW_LIGHT)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _on_body_entered(body) -> void:
	if _collected or body == null or not body.has_method("die"):
		return
	_collected = true
	set_deferred("monitoring", false)
	_burst(global_position, Color("#FFD23F"), 8, 100.0, 0.42, 5.0)
	if AudioManager != null:
		AudioManager.play_sfx("collect")
	collected.emit(self)
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(self, "scale", Vector2(1.5, 1.5), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "modulate", Color(1, 1, 1, 0), 0.14)
	t.chain().tween_callback(queue_free)

func _burst(pos: Vector2, color: Color, count: int, speed: float, lifetime: float, size_px: float) -> void:
	var fx := get_tree().get_first_node_in_group("effects")
	if fx != null:
		fx.call("burst", pos, color, count, speed, lifetime, size_px)
