extends StaticBody2D
## 单向平台：可以从下方跳穿，只能从上方落到平台顶部。
## 节点原点位于格子顶部中心，平台厚度 8px，碰撞宽度与格子一致以保证连续平台无缝。

const WIDTH := 40.0
const THICKNESS := 8.0
const BODY_COLOR := Color("#6FA3B8")
const TOP_COLOR := Color("#B4E0EE")
const UNDER_COLOR := Color("#3D5A6C")

var _shape: CollisionShape2D


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0

	_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(WIDTH, THICKNESS)
	_shape.shape = rect
	_shape.position = Vector2(0, THICKNESS * 0.5)
	_shape.one_way_collision = true
	_shape.one_way_collision_margin = 4.0
	add_child(_shape)
	queue_redraw()


func _draw() -> void:
	# 视觉宽度略窄于碰撞宽度，连续平台之间会形成整齐的小缺口，便于辨认这是可穿透平台
	draw_rect(Rect2(-18, 0, 36, THICKNESS), BODY_COLOR)
	draw_rect(Rect2(-18, 0, 36, 3), TOP_COLOR)
	draw_rect(Rect2(-18, THICKNESS - 2, 36, 2), UNDER_COLOR)
