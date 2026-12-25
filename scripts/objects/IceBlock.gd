extends StaticBody2D
## 冰面：低摩擦实心地块，玩家踏上后滑行更远、减速更慢，用于惯性谜题。

const BASE := Color("#A8DCEF")
const TOP := Color("#E4F8FF")
const BOTTOM := Color("#68B5D4")
const LINE := Color("#C8EEFA")

var block_size := Vector2(40, 40)
var _shape: CollisionShape2D


func configure(size_px: Vector2) -> void:
	block_size = size_px
	_build()


func _ready() -> void:
	add_to_group("ice")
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
	draw_rect(Rect2(-half, block_size), BASE)
	draw_rect(Rect2(-half.x, half.y - 4.0, block_size.x, 4.0), BOTTOM)
	draw_rect(Rect2(-half.x, -half.y, block_size.x, 6.0), TOP)
	var x := -half.x + 12.0
	while x < half.x - 8.0:
		draw_rect(Rect2(x, -half.y + 9.0, 10.0, 2.0), LINE)
		x += 28.0
