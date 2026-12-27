# <!-- Lucian UX/UI Prompt #216 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#216 -->
extends RefCounted
## 移植 Lucian #216 Staggered hero entrance 的入场编排（Godot Tween 驱动）：
## 顶栏从 translateY(-12px) 落下（.55s opacity / .7s transform，--ux-ease cubic-bezier(.2,.8,.2,1)）；
## 徽章/标题/副文案/按钮按 --d（0, 180, 300+70*i, 620, 760... ms）交错上浮（14px -> 0）；
## 舞台展示框按 .u216-sc 以 delay 900ms、1.1s cubic-bezier(.2,.8,.2,1) 从 translateY(46px) scale(.94) 归位。
## play() 可随时重播（对应 .u216-re Replay 按钮），并支持 reduced-motion 直接落位。

const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")

var _tweens: Array = []
var _entries: Array = []


func register(node: CanvasItem, delay_ms: float, from_dy: float = 14.0, is_stage: bool = false) -> void:
	_entries.append({
		"node": node, "delay": delay_ms / 1000.0, "from_dy": from_dy, "stage": is_stage,
		"base_pos": node.position,
	})


func play() -> void:
	for tw in _tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_tweens.clear()
	for e in _entries:
		var n = e["node"]
		if not is_instance_valid(n):
			continue
		var base_pos: Vector2 = e["base_pos"]
		if bool(e["stage"]):
			# .u216-sc 舞台框：1.1s cubic-bezier(.2,.8,.2,1)，位移 46px + 缩放 .94
			n.position = base_pos + Vector2(0, 46.0)
			n.scale = Vector2(0.94, 0.92)
			n.modulate.a = 0.0
		else:
			n.position = base_pos + Vector2(0, float(e["from_dy"]))
			n.modulate.a = 0.0

	for e in _entries:
		var n = e["node"]
		if not is_instance_valid(n):
			continue
		var base_pos: Vector2 = e["base_pos"]
		var delay: float = e["delay"]
		var tw: Tween = n.create_tween()
		tw.set_parallel(true)
		if bool(e["stage"]):
			# transform 1.1s cubic-bezier(.2,.8,.2,1)
			tw.tween_method(_apply_stage_pos.bind(n, base_pos), 0.0, 1.0, 1.1).set_delay(delay)
			tw.tween_method(_apply_stage_scale.bind(n), 0.0, 1.0, 1.1).set_delay(delay)
			tw.tween_property(n, "modulate:a", 1.0, 0.6).set_delay(delay)
		else:
			# opacity .55s / transform .7s，均为 --ux-ease
			tw.tween_method(_apply_pos.bind(n, base_pos, float(e["from_dy"])), 0.0, 1.0, 0.7).set_delay(delay)
			tw.tween_property(n, "modulate:a", 1.0, 0.55).set_delay(delay)
		_tweens.append(tw)


func snap_all() -> void:
	for e in _entries:
		var n = e["node"]
		if is_instance_valid(n):
			n.position = e["base_pos"]
			n.scale = Vector2.ONE
			n.modulate.a = 1.0


func _apply_pos(v: float, n: Control, base_pos: Vector2, from_dy: float) -> void:
	if is_instance_valid(n):
		var e := MenuAnim.ux_ease(v)
		n.position = base_pos + Vector2(0, from_dy * (1.0 - e))


func _apply_stage_pos(v: float, n: Control, base_pos: Vector2) -> void:
	if is_instance_valid(n):
		var e := MenuAnim.ux_ease(v)
		n.position = base_pos + Vector2(0, 46.0 * (1.0 - e))


func _apply_stage_scale(v: float, n: Control) -> void:
	if is_instance_valid(n):
		var e := MenuAnim.ux_ease(v)
		n.scale = Vector2(lerpf(0.94, 1.0, e), lerpf(0.92, 1.0, e))
