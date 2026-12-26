# Lucian UX/UI Prompt #386 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#386
extends Button
## Lucian #386 Glowing unlockable badges 单张徽章卡片的 Godot 4 节点版移植：
## - 未解锁：灰化低饱和奖章 + 锁头 + 进度条与 n/max 文本。
## - 解锁瞬间：进度条填满（0.35s ease-out）→ 延迟 0.07s 后锁头弹离（0.45s 弹性上抛旋转缩小淡出）→
##   恢复彩色（0.5s）→ 奖章抖动弹出（0.75s u386-pop 关键帧）→ 扫光（延迟 0.35s、0.9s ease-out）→ 14 粒星尘飞散。
## - 已解锁点击翻面（0.6s 弹簧过冲模拟 rotateY 翻转），背面深色卡显示徽章名、赠言与达成日期。
## 使用标准 Godot 节点树渲染，保留项目的矩形几何造型并适配动态主题色。

const UiKit = preload("res://scripts/ui/UiKit.gd")

var badge_index := 0
var title_text := ""
var desc_text := ""
var gift_text := ""
var date_text := ""
var prog_text := ""
var light_color := Color("#74C0FC")
var dark_color := Color("#1C7ED6")
var locked := true
var flipped := false
var reduced_motion := false

var _front: PanelContainer
var _back: PanelContainer
var _medal_view: Control
var _lock_view: Control
var _name_label: Label
var _prog_row: Control
var _prog_fill: ColorRect
var _prog_label: Label
var _back_title: Label
var _back_desc: Label
var _back_gift: Label
var _back_date: Label
var _shine_strip: ColorRect

var _prog_ratio := 0.0
var _gray_t := 1.0
var _state_tween: Tween
var _flip_tween: Tween


const ICONS := [
	["##.....", "####...", "#####..", "####...", "##.....", "##.....", "##....."],
	[".#...#.", "#######", "#.....#", "#######", "#..#..#", "#.###.#", "#.....#"],
	[".#####.", "#.....#", "#.#.#.#", "#.....#", "#######", ".##...."],
	["...#...", ".#####.", "..###..", ".#####.", "...#..."],
	[".##.##.", "#######", "#######", ".#####.", "..###..", "...#..."],
	["#.....#", "##...##", "#.#.#.#", "#.###.#", "#######", ".#####."],
]


class MedalView extends Control:
	var owner_card = null

	func _draw() -> void:
		if owner_card == null:
			return
		var mc := Vector2(size.x * 0.5, size.y * 0.5)
		var sz := 46.0
		draw_rect(Rect2(mc.x - 23, mc.y - 23, sz, sz * 0.5), owner_card._medal_light())
		draw_rect(Rect2(mc.x - 23, mc.y, sz, sz * 0.5), owner_card._medal_dark())
		draw_rect(Rect2(mc.x - 18, mc.y - 18, 36, 2), Color(1, 1, 1, 0.42))
		draw_rect(Rect2(mc.x - 18, mc.y + 16, 36, 2), Color(1, 1, 1, 0.42))
		draw_rect(Rect2(mc.x - 18, mc.y - 18, 2, 36), Color(1, 1, 1, 0.42))
		draw_rect(Rect2(mc.x + 16, mc.y - 18, 2, 36), Color(1, 1, 1, 0.42))
		draw_rect(Rect2(mc.x - 14, mc.y - 14, 14, 4), Color(1, 1, 1, 0.20))

		# 像素方块图标（纯 draw_rect，横向连续格合并为一根矩形）
		var idx: int = clampi(owner_card.badge_index, 0, ICONS.size() - 1)
		var rows: Array = ICONS[idx]
		var cell := 4.6
		var grid_h := rows.size() * cell
		var grid_w := 7.0 * cell
		var ox := mc.x - grid_w * 0.5
		var oy := mc.y - grid_h * 0.5 + 1.0
		for r in range(rows.size()):
			var line: String = rows[r]
			var c := 0
			while c < line.length():
				if line[c] == "#":
					var start_c := c
					while c < line.length() and line[c] == "#":
						c += 1
					var w := (c - start_c) * cell
					draw_rect(Rect2(ox + start_c * cell, oy + r * cell, w, cell), Color.WHITE)
				else:
					c += 1


class LockView extends Control:
	func _draw() -> void:
		var mc := size * 0.5
		var col := Color(0.48, 0.52, 0.56)
		# 纯矩形锁梁与锁体
		draw_rect(Rect2(mc.x - 6.0, mc.y - 10.0, 12.0, 3.0), col)
		draw_rect(Rect2(mc.x - 6.0, mc.y - 10.0, 3.0, 7.0), col)
		draw_rect(Rect2(mc.x + 3.0, mc.y - 10.0, 3.0, 7.0), col)
		draw_rect(Rect2(mc.x - 9.5, mc.y - 3.5, 19.0, 14.0), col)
		draw_rect(Rect2(mc.x - 1.8, mc.y + 1.0, 3.6, 5.5), Color.WHITE)


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	text = ""
	custom_minimum_size = Vector2(230, 130)
	var empty := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(st, empty)
	pressed.connect(_on_self_pressed)
	_build_nodes()
	_apply_visual_instant()


func _build_nodes() -> void:
	_front = PanelContainer.new()
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.clip_contents = true
	add_child(_front)
	_front.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 3)
	_front.add_child(vbox)

	var medal_holder := Control.new()
	medal_holder.custom_minimum_size = Vector2(48, 52)
	medal_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	medal_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(medal_holder)

	_medal_view = MedalView.new()
	_medal_view.owner_card = self
	_medal_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	medal_holder.add_child(_medal_view)
	_medal_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_lock_view = LockView.new()
	_lock_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	medal_holder.add_child(_lock_view)
	_lock_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_name_label = UiKit.make_label("", 13, UiKit.C_SLATE, true)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_name_label)

	_prog_row = Control.new()
	_prog_row.custom_minimum_size = Vector2(150, 14)
	_prog_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_prog_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_prog_row)

	var track := ColorRect.new()
	track.color = Color("#E9ECEF")
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prog_row.add_child(track)
	track.position = Vector2(10, 5)
	track.size = Vector2(78, 5)

	_prog_fill = ColorRect.new()
	_prog_fill.color = Color("#ADB5BD")
	_prog_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(_prog_fill)
	_prog_fill.position = Vector2.ZERO
	_prog_fill.size = Vector2(78, 5)

	_prog_label = UiKit.make_label("", 10, Color("#6C717E"), true)
	_prog_row.add_child(_prog_label)
	_prog_label.position = Vector2(94, 1)
	_prog_label.size = Vector2(48, 14)

	_shine_strip = ColorRect.new()
	_shine_strip.color = Color(1, 1, 1, 0.38)
	_shine_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shine_strip.visible = false
	_front.add_child(_shine_strip)
	_shine_strip.anchor_left = 0.0
	_shine_strip.anchor_right = 0.0
	_shine_strip.anchor_top = 0.0
	_shine_strip.anchor_bottom = 1.0
	_shine_strip.offset_left = -30.0
	_shine_strip.offset_right = -2.0

	_back = PanelContainer.new()
	_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back.visible = false
	add_child(_back)
	_back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bmargin := MarginContainer.new()
	bmargin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bmargin.add_theme_constant_override("margin_left", 12)
	bmargin.add_theme_constant_override("margin_right", 12)
	bmargin.add_theme_constant_override("margin_top", 8)
	bmargin.add_theme_constant_override("margin_bottom", 8)
	_back.add_child(bmargin)
	var bbox := VBoxContainer.new()
	bbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bbox.alignment = BoxContainer.ALIGNMENT_CENTER
	bbox.add_theme_constant_override("separation", 3)
	bmargin.add_child(bbox)

	_back_title = UiKit.make_label("", 14, light_color, true)
	_back_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bbox.add_child(_back_title)
	_back_desc = UiKit.make_label("", 11, Color("#F8F9FA"), false)
	_back_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_back_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bbox.add_child(_back_desc)
	_back_gift = UiKit.make_label("", 10, light_color, true)
	_back_gift.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_back_gift.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bbox.add_child(_back_gift)
	var bsp := UiKit.make_spacer(Vector2(0, 2))
	bbox.add_child(bsp)
	_back_date = UiKit.make_label("", 10, Color("#ADB5BD"), true)
	_back_date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bbox.add_child(_back_date)


func configure(idx: int, p_light: Color, p_dark: Color, p_title: String, p_desc: String, p_date: String) -> void:
	badge_index = idx
	light_color = p_light
	dark_color = p_dark
	title_text = p_title
	var parts := p_desc.split("\n")
	desc_text = parts[0] if parts.size() > 0 else ""
	gift_text = parts[1] if parts.size() > 1 else ""
	date_text = p_date
	if _back_title != null:
		_back_title.text = title_text
		_back_desc.text = desc_text
		_back_gift.text = gift_text
		_back_title.add_theme_color_override("font_color", light_color)
		_back_gift.add_theme_color_override("font_color", light_color.lightened(0.15))
		_refresh_static_texts()


func _refresh_static_texts() -> void:
	if _name_label == null:
		return
	_name_label.text = title_text
	_prog_label.text = prog_text
	_back_date.text = date_text


func _medal_light() -> Color:
	return light_color.lerp(Color(0.66, 0.67, 0.69), _gray_t)


func _medal_dark() -> Color:
	return dark_color.lerp(Color(0.48, 0.49, 0.51), _gray_t)


func _apply_visual_instant() -> void:
	if _front == null:
		return
	_front.visible = not flipped
	_back.visible = flipped
	_front.scale = Vector2.ONE
	_front.modulate = Color(1, 1, 1, 1)
	_back.scale = Vector2.ONE
	_back.modulate = Color(1, 1, 1, 1)
	_sync_front_styles()
	_refresh_static_texts()
	_refresh_progress_bar()
	_sync_lock_view_instant()
	_medal_view.queue_redraw()


func _sync_front_styles() -> void:
	var border := Color("#E3D7C6") if locked else light_color.lerp(Color("#D8CBB8"), 0.35)
	var bw := 2 if is_hovered() and not locked else 1
	_front.add_theme_stylebox_override("panel", UiKit.make_style_box(UiKit.C_CREAM, border if bw == 2 else UiKit.C_ACCENT_PALE_2, bw, 4.0, 4.0))
	_name_label.add_theme_color_override("font_color", Color("#6C717E") if locked else UiKit.C_SLATE)
	_prog_row.visible = locked
	if _back != null:
		_back.add_theme_stylebox_override("panel", UiKit.make_style_box(Color("#272B31"), light_color.darkened(0.15), 2, 4.0, 4.0))


func _refresh_progress_bar() -> void:
	if _prog_fill != null:
		_prog_fill.size = Vector2(78.0 * clampf(_prog_ratio, 0.0, 1.0), 5.0)


func _sync_lock_view_instant() -> void:
	if _lock_view == null:
		return
	_lock_view.visible = locked
	_lock_view.modulate = Color(1, 1, 1, 1)
	_lock_view.scale = Vector2.ONE
	_lock_view.rotation = 0.0
	_lock_view.position = Vector2.ZERO
	_lock_view.queue_redraw()


func sync_state(is_locked: bool, ratio: float, p_prog_text: String, p_date: String, _instant: bool = true) -> void:
	locked = is_locked
	prog_text = p_prog_text
	date_text = p_date
	_prog_ratio = clampf(ratio, 0.0, 1.0)
	_gray_t = 1.0 if is_locked else 0.0
	if is_locked and flipped:
		flipped = false
	mouse_default_cursor_shape = Control.CURSOR_ARROW if is_locked else Control.CURSOR_POINTING_HAND
	if _front != null:
		_apply_visual_instant()


func play_unlock(p_prog_text: String, p_date: String) -> void:
	prog_text = p_prog_text
	date_text = p_date
	if _front == null:
		return
	if reduced_motion:
		locked = false
		_gray_t = 0.0
		_prog_ratio = 1.0
		_refresh_static_texts()
		_sync_front_styles()
		_sync_lock_view_instant()
		_medal_view.queue_redraw()
		return
	if _state_tween != null and _state_tween.is_valid():
		_state_tween.kill()
	# 1) 进度条先填满到末尾（0.35s ease-out）
	_state_tween = create_tween()
	_state_tween.tween_method(func(v: float) -> void:
		_prog_ratio = v
		_refresh_progress_bar(), clampf(_prog_ratio, 0.0, 1.0), 1.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# 2) 420ms 后执行解锁视觉序列
	_state_tween.tween_interval(0.07)
	_state_tween.tween_callback(_start_unlock_effects)


func _start_unlock_effects() -> void:
	locked = false
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_sync_front_styles()
	_prog_row.visible = false

	# 锁头弹离：0.45s 弹性上抛 + 旋转放大 + 0.3s 淡出
	_lock_view.pivot_offset = _lock_view.size * 0.5
	_lock_view.visible = true
	var ltw := create_tween().set_parallel(true)
	ltw.tween_property(_lock_view, "position:y", -14.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ltw.tween_property(_lock_view, "rotation", deg_to_rad(-20.0), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ltw.tween_property(_lock_view, "scale", Vector2(1.4, 1.4), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ltw.tween_property(_lock_view, "modulate:a", 0.0, 0.30)
	ltw.tween_interval(0.15)
	ltw.tween_callback(func() -> void: _lock_view.visible = false)

	# 奖章灰化恢复彩色：0.5s
	var gtw := create_tween()
	gtw.tween_method(func(v: float) -> void:
		_gray_t = 1.0 - v
		_medal_view.queue_redraw(), 0.0, 1.0, 0.50)

	# 奖章 u386-pop 抖动关键帧（0.75s）
	_medal_view.pivot_offset = _medal_view.size * 0.5
	var m := _medal_view
	var ptw := create_tween()
	ptw.tween_property(m, "rotation", deg_to_rad(-10.0), 0.09)
	ptw.tween_property(m, "rotation", deg_to_rad(10.0), 0.09)
	ptw.parallel().tween_property(m, "scale", Vector2(0.92, 0.92), 0.09)
	ptw.tween_property(m, "rotation", deg_to_rad(-6.0), 0.09)
	ptw.parallel().tween_property(m, "scale", Vector2(0.9, 0.9), 0.09)
	ptw.tween_property(m, "rotation", 0.0, 0.25)
	ptw.parallel().tween_property(m, "scale", Vector2(1.16, 1.16), 0.25)
	ptw.tween_property(m, "scale", Vector2.ONE, 0.18)
	ptw.tween_callback(func() -> void:
		m.rotation = 0.0
		m.scale = Vector2.ONE
	)

	# 扫光：延迟 0.35s，0.9s ease-out
	_shine_strip.visible = true
	_shine_strip.modulate = Color(1, 1, 1, 1)
	_shine_strip.offset_left = -30.0
	_shine_strip.offset_right = -2.0
	var w := size.x
	var stw := create_tween()
	stw.tween_interval(0.35)
	stw.tween_property(_shine_strip, "offset_left", w + 20.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	stw.parallel().tween_property(_shine_strip, "offset_right", w + 48.0, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	stw.tween_callback(func() -> void: _shine_strip.visible = false)

	_spawn_spark_nodes(0.30)


func _spawn_spark_nodes(delay: float) -> void:
	var center := Vector2(size.x * 0.5, 38.0)
	var cols := [light_color, dark_color]
	for s in range(14):
		var dot := ColorRect.new()
		dot.color = cols[s % 2]
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.size = Vector2(6, 6)
		dot.position = center - Vector2(3, 3)
		dot.modulate = Color(1, 1, 1, 0.0)
		add_child(dot)
		var a := s / 14.0 * TAU
		var dist := 34.0 + randf() * 26.0
		var target := dot.position + Vector2(cos(a), sin(a)) * dist
		var st := create_tween()
		st.tween_interval(delay)
		st.tween_property(dot, "modulate", Color(1, 1, 1, 1), 0.08)
		st.parallel().tween_property(dot, "position", target, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		st.parallel().tween_property(dot, "scale", Vector2(0.4, 0.4), 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		st.parallel().tween_property(dot, "modulate", Color(1, 1, 1, 0), 0.5).set_delay(0.3)
		st.tween_callback(dot.queue_free)


func _on_self_pressed() -> void:
	if locked or _front == null:
		return
	flipped = not flipped
	if _flip_tween != null and _flip_tween.is_valid():
		_flip_tween.kill()
	if reduced_motion:
		_front.visible = not flipped
		_back.visible = flipped
		return
	_front.pivot_offset = Vector2(size.x * 0.5, size.y * 0.5)
	_back.pivot_offset = Vector2(size.x * 0.5, size.y * 0.5)
	var cur := _front if not flipped else _back
	var nxt := _back if flipped else _front
	_flip_tween = create_tween()
	_flip_tween.tween_property(cur, "scale", Vector2(0.02, 1.0), 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_flip_tween.tween_callback(func() -> void:
		cur.visible = false
		nxt.visible = true
		nxt.scale = Vector2(0.02, 1.0)
	)
	_flip_tween.tween_property(nxt, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
