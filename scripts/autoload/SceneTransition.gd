extends CanvasLayer
## 场景切换淡入淡出：覆盖全屏的矩形色块，切换场景时先淡出再淡入。
## 自动检查中可把 transition_enabled 设为 false 以跳过等待。

var transition_enabled := true
var fade_duration := 0.14
var _rect: ColorRect


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.color = Color("#2D3A4B")
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.modulate = Color(1, 1, 1, 0)
	add_child(_rect)
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func play_switch(path: String) -> void:
	if not transition_enabled:
		get_tree().change_scene_to_file(path)
		return
	await _fade(0.0, 1.0, fade_duration)
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade(1.0, 0.0, fade_duration)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _fade(from_alpha: float, to_alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(_rect, "modulate:a", to_alpha, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
