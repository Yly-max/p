extends RefCounted
## 共享 CSS cubic-bezier 精确求值（牛顿迭代 + 二分回退），以及 60fps 归一化阻尼插值。
## 让 Lucian 移植组件严格复用原元素的时长、曲线与延迟。

static var _cache := {}


static func eval_curve(curve: Vector4, x: float) -> float:
	var key := "%.3f,%.3f,%.3f,%.3f" % [curve.x, curve.y, curve.z, curve.w]
	if not _cache.has(key):
		var arr := PackedFloat32Array()
		arr.resize(257)
		for i in range(257):
			arr[i] = _solve(curve, float(i) / 256.0)
		_cache[key] = arr
	var table: PackedFloat32Array = _cache[key]
	var fx := clampf(x, 0.0, 1.0) * 256.0
	var i0 := int(floor(fx))
	var i1 := mini(i0 + 1, 256)
	return lerpf(table[i0], table[i1], fx - float(i0))


static func _solve(c: Vector4, x: float) -> float:
	if x <= 0.0:
		return 0.0
	if x >= 1.0:
		return 1.0
	var t := x
	for i in range(8):
		var cx := _bx(c, t) - x
		if absf(cx) < 1e-6:
			return _by(c, t)
		var dx := _dbx(c, t)
		if absf(dx) < 1e-6:
			break
		t = clampf(t - cx / dx, 0.0, 1.0)
	var lo := 0.0
	var hi := 1.0
	for i in range(16):
		t = (lo + hi) * 0.5
		if _bx(c, t) < x:
			lo = t
		else:
			hi = t
	return _by(c, (lo + hi) * 0.5)


static func _bx(c: Vector4, t: float) -> float:
	var mt := 1.0 - t
	return 3.0 * mt * mt * t * c.x + 3.0 * mt * t * t * c.z + t * t * t


static func _by(c: Vector4, t: float) -> float:
	var mt := 1.0 - t
	return 3.0 * mt * mt * t * c.y + 3.0 * mt * t * t * c.w + t * t * t


static func _dbx(c: Vector4, t: float) -> float:
	var mt := 1.0 - t
	return 3.0 * mt * mt * c.x + 6.0 * mt * t * (c.z - c.x) + 3.0 * t * t * (1.0 - c.z)


# 预置曲线
static func ux_ease(t: float) -> float:
	return eval_curve(Vector4(0.2, 0.8, 0.2, 1.0), t)


static func ux_spring(t: float) -> float:
	return eval_curve(Vector4(0.34, 1.45, 0.64, 1.0), t)


static func ease_205_spring(_t: float) -> float:
	return 0.0


static func cube_curve(t: float) -> float:
	return eval_curve(Vector4(0.5, -0.25, 0.3, 1.3), t)


static func pill_roll_curve(t: float) -> float:
	return eval_curve(Vector4(0.3, 1.2, 0.5, 1.0), t)


static func drop_curve(t: float) -> float:
	return eval_curve(Vector4(0.3, 1.3, 0.5, 1.0), t)


static func unfold_curve(t: float) -> float:
	return eval_curve(Vector4(0.2, 0.9, 0.3, 1.0), t)


static func parallax_curve(t: float) -> float:
	return eval_curve(Vector4(0.2, 0.8, 0.3, 1.0), t)


# ---------------------------------------------------------------------------
# 动效令牌扩展（遵循 emilkowalski/skills · emil-design-eng 的曲线与时长规范）
# --ease-out: cubic-bezier(0.23, 1, 0.32, 1)；--ease-in-out: cubic-bezier(0.77, 0, 0.175, 1)
# 原则：UI 反馈 100-160ms、常规过渡 150-250ms、绝不用 ease-in 入场、绝不用 scale(0) 出场。
# ---------------------------------------------------------------------------
const EMIL_OUT := Vector4(0.23, 1.0, 0.32, 1.0)
const EMIL_INOUT := Vector4(0.77, 0.0, 0.175, 1.0)
const IMPECCABLE_ARRIVE := Vector4(0.16, 1.0, 0.3, 1.0)

const T_PRESS := 0.12
const T_HOVER := 0.16
const T_UI := 0.22
const T_FOCAL := 0.45


static func emil_out(t: float) -> float:
	return eval_curve(EMIL_OUT, t)


static func emil_inout(t: float) -> float:
	return eval_curve(EMIL_INOUT, t)


static func arrive_out(t: float) -> float:
	return eval_curve(IMPECCABLE_ARRIVE, t)
