extends Node2D
## 主角运动拖影：仅在高速奔跑或腾空时留下极淡的方块残影，落定即快速消散（0.24s）。
## 纯视觉增强手感，不改变任何物理参数；玩家死亡时自动清空。

const UiKit = preload("res://scripts/ui/UiKit.gd")

var player_ref: Node2D = null
var _pts: Array = []


func _ready() -> void:
	z_index = -1


func _physics_process(delta: float) -> void:
	for i in range(_pts.size() - 1, -1, -1):
		_pts[i]["t"] = float(_pts[i]["t"]) + delta
		if float(_pts[i]["t"]) > 0.24:
			_pts.remove_at(i)

	if player_ref == null or not is_instance_valid(player_ref):
		return
	if bool(player_ref.get("dead")):
		_pts.clear()
		queue_redraw()
		return

	var vel: Vector2 = player_ref.velocity
	var gp: Vector2 = player_ref.global_position
	var moving_fast: bool = vel.length() > 130.0 or not player_ref.is_on_floor()
	if moving_fast:
		if _pts.is_empty() or Vector2(_pts.back()["p"]).distance_to(gp) >= 16.0:
			_pts.append({"p": gp, "t": 0.0})
			if _pts.size() > 7:
				_pts.remove_at(0)
	if not _pts.is_empty() or moving_fast:
		queue_redraw()


func _draw() -> void:
	if player_ref == null or not is_instance_valid(player_ref):
		return
	var base_col: Color = UiKit.C_ORANGE
	for item in _pts:
		var t: float = float(item["t"])
		var u := clampf(t / 0.24, 0.0, 1.0)
		var sz := lerpf(22.0, 10.0, u)
		var p: Vector2 = Vector2(item["p"])
		var col := Color(base_col.r, base_col.g, base_col.b, (1.0 - u) * 0.20)
		draw_rect(Rect2(p.x - sz * 0.5, p.y - sz * 0.5, sz, sz), col)
