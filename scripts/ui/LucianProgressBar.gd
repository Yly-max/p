extends Control
## Lucian #372 Fill-to-level-up XP bar 的 Godot 移植：矩形轨道 + 弹性填充 + 高光扫过。
## 颜色随项目动态主题色变化；填充 0.5s cubic-bezier(.3,1.2,.5,1)，高光 0.7s ease-out。
##
## Lucian UX/UI Prompt #372 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#372

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Motion = preload("res://scripts/ui/LucianMotion.gd")

var ratio := 0.0
var track_color := Color("#E5D8C5")
var fill_color: Color = UiKit.C_ORANGE
var shine_color := Color(1, 1, 1, 0.55)
var label_text := ""
var label_color := Color("#2D3A4B")
var bar_height := 10.0
var _shine := 0.0
var _tw: Tween


func _ready() -> void:
	custom_minimum_size.y = 18.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func configure(p_track: Color, p_fill: Color = UiKit.C_ORANGE, p_height: float = 10.0) -> void:
	track_color = p_track
	fill_color = p_fill
	bar_height = p_height
	queue_redraw()


func set_ratio(value: float, animate: bool = true, with_shine: bool = true) -> void:
	var target := clampf(value, 0.0, 1.0)
	if not animate:
		ratio = target
		queue_redraw()
		return
	if _tw != null and _tw.is_valid():
		_tw.kill()
	_tw = create_tween()
	var from := ratio
	_tw.tween_method(_set_ratio, from, target, Motion.DUR_SPRING).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if with_shine and target > from:
		_shine = 0.0
		_tw.tween_method(_set_shine, 0.0, 1.0, 0.70).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _set_ratio(v: float) -> void:
	ratio = v
	queue_redraw()


func _set_shine(v: float) -> void:
	_shine = v
	queue_redraw()


func _process(delta: float) -> void:
	if _shine > 0.0:
		_shine = minf(1.0, _shine + delta * 1.4)
		if _shine >= 1.0:
			_shine = 0.0
		queue_redraw()


func _draw() -> void:
	var w := size.x
	var y := (size.y - bar_height) * 0.5
	var track := Rect2(0, y, w, bar_height)
	draw_rect(track, track_color)
	var fw := w * ratio
	if fw > 0.5:
		draw_rect(Rect2(0, y, fw, bar_height), fill_color)
		draw_rect(Rect2(0, y, fw, 2.0), fill_color.lightened(0.25))
	if _shine > 0.0 and fw > 4.0:
		var sx := fw * _shine - 26.0
		var a := sin(_shine * PI) * 0.5
		draw_rect(Rect2(clampf(sx, 0.0, fw), y - 1.0, 26.0, bar_height + 2.0), Color(shine_color.r, shine_color.g, shine_color.b, a))
	if label_text != "":
		draw_string(UiKit.regular_font(), Vector2(0, size.y - 2.0), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 13, label_color)
