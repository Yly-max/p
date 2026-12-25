extends AnimatableBody2D
## 移动平台：在起止点之间匀速往返，玩家站在上面时由 move_and_slide 自动继承平台速度。

@export var from_pos := Vector2.ZERO
@export var to_pos := Vector2.ZERO
@export var speed := 100.0
@export var start_delay := 0.0
@export var platform_size := Vector2(120, 16)

var _going_to := true
var _wait := 0.0
var _shape: CollisionShape2D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	sync_to_physics = true
	position = from_pos
	_wait = start_delay

	_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = platform_size
	_shape.shape = rect
	add_child(_shape)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if _wait > 0.0:
		_wait -= delta
		return
	if from_pos.distance_to(to_pos) < 0.5:
		return
	var target := to_pos if _going_to else from_pos
	position = position.move_toward(target, speed * delta)
	if position.distance_to(target) <= 0.01:
		position = target
		_going_to = not _going_to


func _draw() -> void:
	var half := platform_size * 0.5
	var base := Color("#3D5A6C")
	var top := Color("#6FA3B8")
	var cap := Color("#2EC4B6")
	draw_rect(Rect2(-half, platform_size), base)
	draw_rect(Rect2(-half.x + 8.0, -half.y, platform_size.x - 16.0, 4.0), top)
	draw_rect(Rect2(-half.x, -half.y, 8.0, platform_size.y), cap)
	draw_rect(Rect2(half.x - 8.0, -half.y, 8.0, platform_size.y), cap)
	draw_rect(Rect2(-half.x + 8.0, half.y - 3.0, platform_size.x - 16.0, 3.0), Color("#2C4454"))
