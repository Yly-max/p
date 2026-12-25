extends PanelContainer
## Lucian #435 Toast notifications 的 Godot 移植：弹簧上浮 + 勾选弹出 + 细倒计时条。
##
## Lucian UX/UI Prompt #435 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#435

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Motion = preload("res://scripts/ui/LucianMotion.gd")

var message := ""
var duration := 2.2
var _bar: ColorRect
var _tw: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", UiKit.make_style_box(Color(0.176, 0.227, 0.294, 0.96), UiKit.C_TEAL, 2, 14.0, 10.0))
	var root_box := VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 6)
	root_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root_box)
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_box.add_child(box)
	var check := UiKit.make_rect(UiKit.C_TEAL_LIGHT, Vector2(8, 8))
	check.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(check)
	var lab := UiKit.make_label("", 16, UiKit.C_TEXT_LIGHT, true)
	lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(lab)
	_bar = UiKit.make_rect(UiKit.C_TEAL_LIGHT, Vector2(0, 2))
	root_box.add_child(_bar)
	lab.text = message
	var parent := get_parent()
	if parent is Control:
		# 贴底居中，弹簧上浮入场
		anchor_left = 0.5
		anchor_right = 0.5
		anchor_top = 1.0
		anchor_bottom = 1.0
		offset_left = -180.0
		offset_right = 180.0
		offset_top = -112.0
		offset_bottom = -72.0
	scale = Vector2(0.88, 0.88)
	modulate = Color(1, 1, 1, 0)
	_tw = create_tween()
	_tw.set_parallel(true)
	_tw.tween_property(self, "scale", Vector2.ONE, 0.50).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tw.tween_property(self, "modulate", Color(1, 1, 1, 1), 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tw.set_parallel(false)
	_tw.tween_interval(duration - 0.35)
	_tw.tween_property(self, "modulate", Color(1, 1, 1, 0), 0.30)
	_tw.tween_callback(queue_free)
