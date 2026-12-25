extends Node2D
## 主角视觉层：全部由矩形绘制，负责朝向、挤压拉伸、360° 翻滚与死亡表现。
## 挂载在 Player/Visual/RollPivot/Art 上；父节点 RollPivot 负责旋转，祖父节点 Visual 负责挤压拉伸。

const UiKit = preload("res://scripts/ui/UiKit.gd")

var OUTLINE := Color("#8F4F04")
var BODY := Color("#FF8A1F")
var HIGHLIGHT := Color("#FFC46B")
var EYE := Color("#2A1A12")

@export var roll_duration := 0.50
@export var roll_shrink := 0.86
@export var jump_stretch := Vector2(0.86, 1.16)
@export var land_squash := Vector2(1.18, 0.82)

var facing := 1

var _visual: Node2D
var _roll_pivot: Node2D
var _squash_tween: Tween
var _roll_tween: Tween
var _pulse_tween: Tween
var _roll_dir := 1


func _ready() -> void:
	_roll_pivot = get_parent()
	_visual = _roll_pivot.get_parent()
	refresh_palette()
	reset_visual()


func refresh_palette() -> void:
	BODY = UiKit.C_ORANGE
	OUTLINE = UiKit.C_ORANGE_DARK
	HIGHLIGHT = UiKit.C_ORANGE_LIGHT
	queue_redraw()


func _draw() -> void:
	var shift := float(facing)
	draw_rect(Rect2(-16, -16, 32, 32), OUTLINE)
	draw_rect(Rect2(-13, -13, 26, 26), BODY)
	draw_rect(Rect2(-10 + shift, -10, 5, 5), HIGHLIGHT)
	draw_rect(Rect2(-8 + shift, -2, 4, 8), EYE)
	draw_rect(Rect2(4 + shift, -2, 4, 8), EYE)


func set_facing(dir: int) -> void:
	if dir == 0:
		return
	var new_facing := 1 if dir > 0 else -1
	if new_facing != facing:
		facing = new_facing
		queue_redraw()


func reset_visual() -> void:
	_kill_all_tweens()
	if _visual != null:
		_visual.scale = Vector2.ONE
	if _roll_pivot != null:
		_roll_pivot.rotation = 0.0
	scale = Vector2.ONE
	modulate = Color(1, 1, 1, 1)
	facing = 1
	queue_redraw()


func play_jump() -> void:
	_stop_squash()
	if _visual == null:
		return
	_visual.scale = jump_stretch
	_squash_tween = create_tween()
	_squash_tween.tween_property(_visual, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func play_land() -> void:
	_stop_squash()
	if _visual == null:
		return
	_visual.scale = land_squash
	_squash_tween = create_tween()
	_squash_tween.tween_property(_visual, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func play_roll(dir: int) -> void:
	if _roll_pivot == null:
		return
	_stop_roll()
	_stop_pulse()
	_roll_dir = 1 if dir >= 0 else -1
	_roll_pivot.rotation = 0.0
	scale = Vector2.ONE

	var target := float(_roll_dir) * TAU
	_roll_tween = create_tween()
	_roll_tween.tween_property(_roll_pivot, "rotation", target, roll_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_roll_tween.tween_callback(_on_roll_finished)

	_pulse_tween = create_tween()
	_pulse_tween.tween_property(self, "scale", Vector2(roll_shrink, roll_shrink), 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_pulse_tween.tween_property(self, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 翻滚残影：两个半透明橙色方块，随翻滚方向留下短轨迹
	var fx := get_tree().get_first_node_in_group("effects")
	if fx != null:
		fx.call("spawn_afterimage", global_position, float(_roll_dir) * 1.1, 0.20)
		fx.call("spawn_afterimage", global_position, float(_roll_dir) * 2.2, 0.12)


## 落地时若翻滚还没转完，在极短时间内补完剩余角度并复位。
func finish_roll_fast() -> void:
	if _roll_pivot == null:
		return
	if _roll_tween != null and _roll_tween.is_valid() and _roll_tween.is_running():
		_roll_tween.kill()
		var current := _roll_pivot.rotation
		if absf(current) > 0.01:
			var target := float(_roll_dir) * TAU
			_roll_tween = create_tween()
			_roll_tween.tween_property(_roll_pivot, "rotation", target, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			_roll_tween.tween_callback(_on_roll_finished)
		else:
			_roll_pivot.rotation = 0.0
			_roll_tween = null
	else:
		_roll_pivot.rotation = 0.0
		_roll_tween = null

	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()
		_pulse_tween = null
	scale = Vector2.ONE


func play_death() -> void:
	_kill_all_tweens()
	if _visual != null:
		_visual.scale = Vector2.ONE
	if _roll_pivot != null:
		_roll_pivot.rotation = 0.0
	scale = Vector2.ONE
	modulate = Color(1, 1, 1, 1)
	var t := create_tween().set_parallel(true)
	t.tween_property(self, "scale", Vector2(0.2, 0.2), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(self, "modulate", Color(1, 1, 1, 0), 0.22)


func _on_roll_finished() -> void:
	if _roll_pivot != null:
		_roll_pivot.rotation = 0.0


func _stop_squash() -> void:
	if _squash_tween != null and _squash_tween.is_valid():
		_squash_tween.kill()
	_squash_tween = null


func _stop_roll() -> void:
	if _roll_tween != null and _roll_tween.is_valid():
		_roll_tween.kill()
	_roll_tween = null


func _stop_pulse() -> void:
	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()
	_pulse_tween = null


func _kill_all_tweens() -> void:
	_stop_squash()
	_stop_roll()
	_stop_pulse()
