extends CharacterBody2D
## 橙色正方形主角：跑动、可变跳、土狼时间、跳跃缓冲、弹簧弹起与翻滚表现。

signal died
signal jumped
signal landed

@export_group("移动")
@export var max_run_speed := 300.0
@export var ground_accel := 2400.0
@export var ground_decel := 2800.0
@export var air_accel := 1800.0
@export var air_decel := 900.0

@export_group("重力")
@export var gravity := 1900.0
@export var max_fall_speed := 1000.0

@export_group("跳跃")
@export var jump_velocity := -680.0
@export var jump_cut_velocity := -220.0
@export var coyote_time := 0.10
@export var jump_buffer_time := 0.12
@export var spring_velocity := -1000.0

const UiKit = preload("res://scripts/ui/UiKit.gd")
const PlayerTrailScript = preload("res://scripts/player/PlayerTrail.gd")

@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var art: Node2D = $Visual/RollPivot/Art
@onready var roll_pivot: Node2D = $Visual/RollPivot
@onready var camera: Camera2D = $Camera2D

var facing := 1
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var spring_launched := false
var dead := false
var control_locked := false
var portal_cooldown := 0.0
var _on_ice := false


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	floor_snap_length = 6.0
	floor_max_angle = deg_to_rad(46.0)
	platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_ADD_VELOCITY
	art.reset_visual()
	art.set_facing(facing)
	var trail := PlayerTrailScript.new()
	trail.set("player_ref", self)
	add_child(trail)


func _physics_process(delta: float) -> void:
	if dead:
		return

	var on_floor_now := is_on_floor()
	portal_cooldown = maxf(0.0, portal_cooldown - delta)

	# 土狼计时：在地面时持续刷新，离地后倒计时。
	if on_floor_now:
		coyote_timer = coyote_time
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)

	# 到达终点后只保留重力与减速，不再接受输入。
	if control_locked:
		velocity.x = move_toward(velocity.x, 0.0, ground_decel * delta)
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
		move_and_slide()
		return

	var axis := Input.get_axis("move_left", "move_right")
	if absf(axis) > 0.01:
		var new_facing := 1 if axis > 0.0 else -1
		if new_facing != facing:
			facing = new_facing
			art.set_facing(facing)
		var accel := (900.0 if _on_ice else ground_accel) if on_floor_now else air_accel
		velocity.x = move_toward(velocity.x, axis * max_run_speed, accel * delta)
	else:
		var decel := (260.0 if _on_ice else ground_decel) if on_floor_now else air_decel
		velocity.x = move_toward(velocity.x, 0.0, decel * delta)

	# 跳跃缓冲：落地前提前按跳，落地后自动起跳。
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		_start_jump()

	# 可变跳：上升中松开跳跃键会截断上升速度；弹簧弹起不截断。
	if not spring_launched and not Input.is_action_pressed("jump") and velocity.y < jump_cut_velocity:
		velocity.y = jump_cut_velocity

	velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)

	var pre_move_on_floor := is_on_floor()
	move_and_slide()
	var post_on_floor := is_on_floor()

	# 检测脚下是否为冰面
	_on_ice = false
	if post_on_floor:
		for i in range(get_slide_collision_count()):
			var col := get_slide_collision(i)
			var collider := col.get_collider()
			if collider != null and collider is Node and collider.is_in_group("ice"):
				_on_ice = true
				break

	if post_on_floor and not pre_move_on_floor:
		spring_launched = false
		art.play_land()
		art.finish_roll_fast()
		_burst(global_position + Vector2(0, 16), Color("#8FA9C0"), 5, 70.0, 0.30, 4.0)
		_shake_camera(1.2, 0.10)
		landed.emit()


func _start_jump() -> void:
	velocity.y = jump_velocity
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	spring_launched = false
	art.play_jump()
	art.play_roll(facing)
	_burst(global_position + Vector2(0, 16), UiKit.C_ORANGE_LIGHT, 5, 90.0, 0.32, 4.0)
	jumped.emit()


## 弹簧调用：以固定初速度弹起，并触发一次完整翻滚。
func bounce(launch_velocity: float) -> void:
	if dead or control_locked:
		return
	velocity.y = launch_velocity
	spring_launched = true
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	art.play_jump()
	art.play_roll(facing)
	_burst(global_position + Vector2(0, 16), Color("#2EC4B6"), 8, 120.0, 0.42, 5.0)
	_shake_camera(2.5, 0.14)
	jumped.emit()


## 碰到危险块或掉出关卡时调用。
func die() -> void:
	if dead:
		return
	dead = true
	velocity = Vector2.ZERO
	collision.set_deferred("disabled", true)
	art.play_death()
	_burst(global_position, UiKit.C_ORANGE, 12, 150.0, 0.50, 6.0)
	_shake_camera(4.0, 0.20)
	died.emit()


## 传送门调用：瞬移到目标位置并给予短暂冷却，避免立即回传。
func teleport_to(pos: Vector2) -> void:
	if dead or control_locked:
		return
	global_position = pos
	portal_cooldown = 0.45
	velocity.x = clampf(velocity.x, -220.0, 220.0)
	velocity.y = minf(velocity.y, 120.0)
	coyote_timer = 0.0
	art.finish_roll_fast()
	_shake_camera(2.0, 0.12)


## 到达终点后锁定操作。
func lock_control() -> void:
	control_locked = true

func _burst(pos: Vector2, color: Color, count: int, speed: float, lifetime: float, size_px: float) -> void:
	var fx := get_tree().get_first_node_in_group("effects")
	if fx != null:
		fx.call("burst", pos, color, count, speed, lifetime, size_px)


func _shake_camera(strength: float, duration: float) -> void:
	if camera == null or strength <= 0.0:
		return
	var offset := Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
	var tween := create_tween()
	camera.offset = offset
	tween.tween_property(camera, "offset", Vector2.ZERO, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
