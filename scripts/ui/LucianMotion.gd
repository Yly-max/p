extends RefCounted
## Lucian UX/UI Prompt 动效令牌移植（Godot 4 版）。
## 沿用 --ux-ease: cubic-bezier(.2,.8,.2,1) 与 --ux-spring: cubic-bezier(.34,1.45,.64,1)
## 的时长与弹性曲线，颜色映射到项目随角色变化的 ThemePalette。
##
## Lucian UX/UI Prompt #002 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#002
## Lucian UX/UI Prompt #039 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#039

const EASE_TRANS := Tween.TRANS_CUBIC       # --ux-ease
const EASE_MODE := Tween.EASE_OUT
const SPRING_TRANS := Tween.TRANS_BACK      # --ux-spring（轻微过冲）
const SPRING_MODE := Tween.EASE_OUT

const DUR_EASE := 0.35
const DUR_SPRING := 0.50
const DUR_HOVER := 0.60
const DUR_PRESS := 0.10
const STAGGER := 0.045                     # #039 列表逐行 45ms 交错
const PRESS_SCALE := 0.96                  # #002 按下缩放原值


static func ease_to(tween: Tween, target: Object, property: NodePath, to: Variant, duration: float = DUR_EASE) -> PropertyTweener:
	return tween.tween_property(target, property, to, duration).set_trans(EASE_TRANS).set_ease(EASE_MODE)


static func spring_to(tween: Tween, target: Object, property: NodePath, to: Variant, duration: float = DUR_SPRING) -> PropertyTweener:
	return tween.tween_property(target, property, to, duration).set_trans(SPRING_TRANS).set_ease(SPRING_MODE)


## #002 Magnetic arrow button：悬停弹性抬起（1.03）、按下收缩（0.96，Lucian 原值），释放回弹。
## 所有按钮共用：pivot 始终锁在中心；组内按钮缩放不会改变布局位置。
static func attach_button_motion(b: BaseButton, primary: bool = false) -> void:
	if b.has_meta("lucian_motion"):
		return
	b.set_meta("lucian_motion", true)
	b.pivot_offset = b.size * 0.5
	var update_pivot := func() -> void:
		b.pivot_offset = b.size * 0.5
	b.resized.connect(update_pivot)
	var tw: Tween = null
	var hover_scale := Vector2(1.032, 1.032)
	b.mouse_entered.connect(func() -> void:
		if b.disabled:
			return
		if tw != null and tw.is_valid():
			tw.kill()
		tw = b.create_tween()
		spring_to(tw, b, "scale", hover_scale, DUR_HOVER)
	)
	b.mouse_exited.connect(func() -> void:
		if b.disabled:
			return
		if tw != null and tw.is_valid():
			tw.kill()
		tw = b.create_tween()
		spring_to(tw, b, "scale", Vector2.ONE, DUR_HOVER)
	)
	b.button_down.connect(func() -> void:
		if tw != null and tw.is_valid():
			tw.kill()
		tw = b.create_tween()
		ease_to(tw, b, "scale", Vector2(PRESS_SCALE, PRESS_SCALE), DUR_PRESS)
	)
	b.button_up.connect(func() -> void:
		if tw != null and tw.is_valid():
			tw.kill()
		tw = b.create_tween()
		spring_to(tw, b, "scale", hover_scale if b.get_rect().has_point(b.get_local_mouse_position()) else Vector2.ONE, DUR_SPRING)
	)
