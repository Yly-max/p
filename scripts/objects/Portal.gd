extends Area2D
## 传送门：成对出现的矩形传送框，双向传送并保留部分动量，带冷却防止来回弹跳。
## 同一对的入口/出口使用同一配色（青 / 紫 / 金 / 绿 / 粉），由 pair_index 决定。

const PAIR_COLORS := [
	Color("#2EC4B6"),  # 青
	Color("#9B6CF6"),  # 紫
	Color("#FFB84D"),  # 金
	Color("#43C97A"),  # 绿
	Color("#F46FA8"),  # 粉
]

var pair_index := 0
var target_portal: Area2D = null
var _time := 0.0
var _color := Color("#2EC4B6")


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	monitorable = false
	monitoring = true
	_color = PAIR_COLORS[pair_index % PAIR_COLORS.size()]
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(32, 48)
	shape.shape = rect
	shape.position = Vector2(0, -24)
	add_child(shape)
	body_entered.connect(_on_body_entered)
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_time * 4.8)
	var dark := _color.darkened(0.45)
	var light := _color.lightened(0.35)
	# 门框
	draw_rect(Rect2(-20, -56, 40, 56), dark)
	draw_rect(Rect2(-17, -53, 34, 50), _color)
	draw_rect(Rect2(-13, -49, 26, 42), Color(0.12, 0.16, 0.24, 0.78))
	# 内部能量条纹
	for k in range(3):
		var y := -46.0 + fmod(_time * 28.0 + float(k) * 14.0, 36.0)
		draw_rect(Rect2(-9, y, 18, 3), Color(light.r, light.g, light.b, 0.35 + 0.45 * pulse))
	# 中央菱形能量核
	draw_rect(Rect2(-7, -32, 14, 14), light)
	draw_rect(Rect2(-3, -28, 6, 6), Color(1, 1, 1, 0.6 + 0.3 * pulse))
	# 底部踏板
	draw_rect(Rect2(-22, -4, 44, 4), dark)


func _on_body_entered(body) -> void:
	if target_portal == null or body == null:
		return
	if not body.has_method("die") or not body.has_method("teleport_to"):
		return
	if bool(body.get("dead")) or float(body.get("portal_cooldown")) > 0.0:
		return
	var dest: Vector2 = target_portal.global_position
	# 出口位于目标门正上方 16px（玩家中心），避免立刻再次触发同一扇门
	body.teleport_to(dest + Vector2(0.0, -16.0))
	_burst(global_position + Vector2(0, -26), _color, 10, 110.0, 0.40, 5.0)
	_burst(dest + Vector2(0, -26), _color, 12, 130.0, 0.45, 5.0)
	if AudioManager != null:
		AudioManager.play_sfx("checkpoint", -12.0, 1.35)


func _burst(pos: Vector2, color: Color, count: int, speed: float, lifetime: float, size_px: float) -> void:
	var fx := get_tree().get_first_node_in_group("effects")
	if fx != null:
		fx.call("burst", pos, color, count, speed, lifetime, size_px)
