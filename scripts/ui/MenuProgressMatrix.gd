extends Control
## 60 格章节方阵（6 行 × 10 列）：一格对应一关，用橙色深浅编码星级，深框呼吸标记下一关。
## 零文字可视化全部进度；悬停显示关卡号 tooltip，点击已解锁格可直接进入该关。

signal level_picked(index: int)

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Catalog = preload("res://scripts/level/LevelCatalog.gd")

const COLS := 10
const ROWS := 6
const CELL := 10.0
const PITCH := 15.0

var _hover_idx := -1
var _time := 0.0
var next_index := 0


func _ready() -> void:
	custom_minimum_size = Vector2(COLS * PITCH - (PITCH - CELL), ROWS * PITCH - (PITCH - CELL))
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_exited.connect(func() -> void:
		_hover_idx = -1
		tooltip_text = ""
		queue_redraw()
	)
	next_index = GameManager.next_unplayed_index()


func refresh_matrix() -> void:
	next_index = GameManager.next_unplayed_index()
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _rect_for(idx: int) -> Rect2:
	var col := idx % COLS
	var row := idx / COLS
	return Rect2(float(col) * PITCH, float(row) * PITCH, CELL, CELL)


func level_index_at(pos: Vector2) -> int:
	for idx in range(COLS * ROWS):
		if _rect_for(idx).grow(3.0).has_point(pos):
			return idx
	return -1


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var idx := level_index_at((event as InputEventMouseMotion).position)
		if idx != _hover_idx:
			_hover_idx = idx
			tooltip_text = str(Catalog.LEVELS[idx]["id"]) if idx >= 0 and idx < Catalog.LEVELS.size() else ""
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var idx := level_index_at((event as InputEventMouseButton).position)
		if idx >= 0 and idx < GameManager.unlocked:
			level_picked.emit(idx)
			accept_event()


func _draw() -> void:
	var o := Vector2.ZERO
	# 外框四角细括号
	var w := COLS * PITCH - (PITCH - CELL)
	var h := ROWS * PITCH - (PITCH - CELL)
	var bc := Color(UiKit.C_SLATE.r, UiKit.C_SLATE.g, UiKit.C_SLATE.b, 0.24)
	for corner in [Vector2(-6, -6), Vector2(w + 6, -6), Vector2(-6, h + 6), Vector2(w + 6, h + 6)]:
		var sx := 1.0 if corner.x < w * 0.5 else -1.0
		var sy := 1.0 if corner.y < h * 0.5 else -1.0
		draw_rect(Rect2(minf(corner.x, corner.x + sx * 8.0), corner.y - 1, 8, 2), bc)
		draw_rect(Rect2(corner.x - 1, minf(corner.y, corner.y + sy * 8.0), 2, 8), bc)

	for idx in range(COLS * ROWS):
		var r := _rect_for(idx).position + o
		var cleared := GameManager.get_best_time(idx) >= 0.0
		var stars := GameManager.get_stars(idx)
		var unlocked := idx < GameManager.unlocked
		if cleared:
			var col: Color
			if stars >= 3:
				col = UiKit.C_ORANGE
			elif stars == 2:
				col = UiKit.C_ORANGE.lightened(0.24)
			else:
				col = UiKit.C_ACCENT_PALE_2
			draw_rect(Rect2(r.x, r.y, CELL, CELL), col)
			if stars == 1:
				draw_rect(Rect2(r.x, r.y, CELL, CELL), Color(UiKit.C_ORANGE.r, UiKit.C_ORANGE.g, UiKit.C_ORANGE.b, 0.65), false, 1.0)
		elif unlocked:
			draw_rect(Rect2(r.x, r.y, CELL, CELL), UiKit.C_CREAM)
			draw_rect(Rect2(r.x, r.y, CELL, CELL), Color(UiKit.C_ORANGE.r, UiKit.C_ORANGE.g, UiKit.C_ORANGE.b, 0.5), false, 1.2)
		else:
			draw_rect(Rect2(r.x, r.y, CELL, CELL), UiKit.C_ACCENT_PALE_2)

		if idx == next_index:
			var a := 0.55 + 0.35 * sin(_time * 3.2)
			draw_rect(Rect2(r.x - 3.0, r.y - 3.0, CELL + 6.0, CELL + 6.0), Color(UiKit.C_SLATE.r, UiKit.C_SLATE.g, UiKit.C_SLATE.b, a), false, 2.0)
		if idx == _hover_idx:
			draw_rect(Rect2(r.x - 3.0, r.y - 3.0, CELL + 6.0, CELL + 6.0), UiKit.C_SLATE, false, 2.0)
