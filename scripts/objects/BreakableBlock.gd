extends StaticBody2D
## 碎裂块：被踩后抖动 0.35s 消失，2.5s 后尝试恢复；若玩家仍在块内则等其离开再恢复。

enum State { IDLE, SHAKING, GONE }

const BLOCK_SIZE := 40.0
const SHAKE_TIME := 0.35
const RESPAWN_TIME := 2.5

const BASE := Color("#D9B38C")
const TOP := Color("#F0D2AE")
const DARK := Color("#8C5E3C")
const GHOST := Color(0.55, 0.37, 0.24, 0.38)

var _state: int = State.IDLE
var _timer := 0.0
var _shake := 0.0
var _shape: CollisionShape2D
var _top_sensor: Area2D
var _check_area: Area2D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0

	_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(BLOCK_SIZE, BLOCK_SIZE)
	_shape.shape = rect
	add_child(_shape)

	_top_sensor = Area2D.new()
	_top_sensor.collision_layer = 4
	_top_sensor.collision_mask = 2
	_top_sensor.monitorable = false
	_top_sensor.monitoring = true
	var top_shape := CollisionShape2D.new()
	top_shape.position = Vector2(0, -17)
	var top_rect := RectangleShape2D.new()
	top_rect.size = Vector2(36, 14)
	top_shape.shape = top_rect
	_top_sensor.add_child(top_shape)
	add_child(_top_sensor)
	_top_sensor.body_entered.connect(_on_top_body_entered)

	_check_area = Area2D.new()
	_check_area.collision_layer = 0
	_check_area.collision_mask = 2
	_check_area.monitorable = false
	_check_area.monitoring = true
	var check_shape := CollisionShape2D.new()
	var check_rect := RectangleShape2D.new()
	check_rect.size = Vector2(36, 36)
	check_shape.shape = check_rect
	_check_area.add_child(check_shape)
	add_child(_check_area)

	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	if _state == State.SHAKING:
		_timer -= delta
		_shake = sin(_timer * 75.0) * 2.0
		queue_redraw()
		if _timer <= 0.0:
			_break_apart()
	elif _state == State.GONE:
		_timer -= delta
		if _timer <= 0.0:
			if not _check_area.has_overlapping_bodies():
				_restore()
			else:
				_timer = 0.05


func _draw() -> void:
	if _state == State.GONE:
		_draw_ghost()
		return
	var offset := Vector2(_shake, 0.0) if _state == State.SHAKING else Vector2.ZERO
	draw_set_transform(offset, 0.0, Vector2.ONE)
	draw_rect(Rect2(-20, -20, 40, 40), BASE)
	draw_rect(Rect2(-20, -20, 40, 4), TOP)
	draw_rect(Rect2(-20, 16, 40, 4), DARK)
	# 两条矩形裂纹
	draw_rect(Rect2(-9, -13, 3, 13), DARK)
	draw_rect(Rect2(-6, -3, 12, 3), DARK)
	draw_rect(Rect2(8, -2, 3, 11), DARK)
	draw_rect(Rect2(4, 6, 7, 3), DARK)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_ghost() -> void:
	var s := 10.0
	var t := 3.0
	var h := 20.0
	# 四角括号，提示碎裂块即将恢复的位置
	draw_rect(Rect2(-h, -h, s, t), GHOST)
	draw_rect(Rect2(-h, -h, t, s), GHOST)
	draw_rect(Rect2(h - s, -h, s, t), GHOST)
	draw_rect(Rect2(h - t, -h, t, s), GHOST)
	draw_rect(Rect2(-h, h - t, s, t), GHOST)
	draw_rect(Rect2(-h, h - s, t, s), GHOST)
	draw_rect(Rect2(h - s, h - t, s, t), GHOST)
	draw_rect(Rect2(h - t, h - s, t, s), GHOST)


func _on_top_body_entered(body) -> void:
	if _state != State.IDLE or body == null or not body.has_method("die"):
		return
	_state = State.SHAKING
	_timer = SHAKE_TIME
	if AudioManager != null:
		AudioManager.play_sfx("crack")
	queue_redraw()


func _break_apart() -> void:
	_state = State.GONE
	_timer = RESPAWN_TIME
	_shake = 0.0
	_shape.set_deferred("disabled", true)
	_top_sensor.set_deferred("monitoring", false)
	_burst(global_position, Color("#D9B38C"), 12, 120.0, 0.55, 6.0)
	if AudioManager != null:
		AudioManager.play_sfx("break")
	queue_redraw()


func _restore() -> void:
	_state = State.IDLE
	_timer = 0.0
	_shape.set_deferred("disabled", false)
	_top_sensor.set_deferred("monitoring", true)
	queue_redraw()

func _burst(pos: Vector2, color: Color, count: int, speed: float, lifetime: float, size_px: float) -> void:
	var fx := get_tree().get_first_node_in_group("effects")
	if fx != null:
		fx.call("burst", pos, color, count, speed, lifetime, size_px)
