extends Area2D
## 危险块：红色矩形与深红竖条，只做伤害检测，不阻挡玩家移动。

const RED := Color("#E63946")
const RED_LIGHT := Color("#FF7A84")
const RED_DARK := Color("#8D1B26")


func _ready() -> void:
	collision_layer = 3
	collision_mask = 2
	monitorable = false
	monitoring = true

	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(38, 38)
	shape.shape = rect
	add_child(shape)
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-20, -20, 40, 40), RED)
	draw_rect(Rect2(-20, -20, 40, 4), RED_LIGHT)
	for x in [-18.0, -8.0, 2.0, 12.0]:
		draw_rect(Rect2(x, -16, 5, 32), RED_DARK)
	draw_rect(Rect2(-20, 16, 40, 4), RED_DARK)


func _on_body_entered(body) -> void:
	if body != null and body.has_method("die"):
		body.die()
