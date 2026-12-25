extends StaticBody2D
## 合并后的实心地形成员：一个矩形对应一个 StaticBody2D，避免逐格碰撞接缝。

const BASE_COLOR := Color("#2D3A4B")
const TOP_COLOR := Color("#4C6078")
const BOTTOM_COLOR := Color("#232E3B")

var block_size := Vector2(40, 40)
var show_top := true
var _shape: CollisionShape2D


func configure(size_px: Vector2, top_edge: bool = true) -> void:
	block_size = size_px
	show_top = top_edge
	_build()


func _ready() -> void:
	if _shape == null:
		_build()
	queue_redraw()


func _build() -> void:
	collision_layer = 1
	collision_mask = 0
	if _shape == null:
		_shape = CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = block_size
		_shape.shape = rect
		add_child(_shape)


func _draw() -> void:
	var half := block_size * 0.5
	draw_rect(Rect2(-half, block_size), BASE_COLOR)
	draw_rect(Rect2(-half.x, half.y - 4.0, block_size.x, 4.0), BOTTOM_COLOR)
	if show_top:
		draw_rect(Rect2(-half.x, -half.y, block_size.x, 4.0), TOP_COLOR)
