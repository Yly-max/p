extends Node2D
## 矩形粒子效果：跳跃/落地/收集/碎裂时喷出的小矩形，全部由代码绘制。
## 作为 LevelRoot 的 Effects 节点使用，通过 "effects" 组供其它脚本调用。

class Particle extends Node2D:
	var velocity := Vector2.ZERO
	var life := 0.4
	var max_life := 0.4
	var pcolor := Color.WHITE
	var psize := 4.0

	func _process(delta: float) -> void:
		life -= delta
		position += velocity * delta
		velocity.y += 360.0 * delta
		queue_redraw()
		if life <= 0.0:
			queue_free()

	func _draw() -> void:
		var a := clampf(life / max(max_life, 0.001), 0.0, 1.0)
		draw_rect(Rect2(-psize * 0.5, -psize * 0.5, psize, psize), Color(pcolor.r, pcolor.g, pcolor.b, a))


func burst(pos: Vector2, color: Color, count: int = 6, speed: float = 100.0, lifetime: float = 0.4, size_px: float = 4.0) -> void:
	for i in range(count):
		var p := Particle.new()
		p.position = pos
		var ang := randf() * TAU
		p.velocity = Vector2.RIGHT.rotated(ang) * randf_range(speed * 0.4, speed)
		p.life = randf_range(lifetime * 0.6, lifetime)
		p.max_life = p.life
		p.pcolor = color
		p.psize = size_px
		add_child(p)


func spawn_afterimage(pos: Vector2, angle: float, alpha: float = 0.22) -> void:
	var a: Node2D = load("res://scripts/objects/RollAfterimage.gd").new()
	a.position = pos
	a.set("angle", angle)
	a.set("alpha", alpha)
	add_child(a)
