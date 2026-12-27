extends RefCounted
## 引擎内实机自动通关的规划器：以 Player.gd 物理常量驱动本地刚体副本 + 加权 A* 搜索宏观动作。
## 模型覆盖：合并实心块/冰面、单向平台、碎裂块、开关开闸、弹簧、传送门进出沿、静态与移动危险/齿轮、移动平台相位。

const DT := 1.0 / 60.0
const HALF := 16.0
const RUN := 300.0
const G_ACCEL := 2400.0
const G_DECEL := 2800.0
const A_ACCEL := 1800.0
const A_DECEL := 900.0
const ICE_ACCEL := 900.0
const ICE_DECEL := 260.0
const GRAV := 1900.0
const MAX_FALL := 1000.0
const JUMP_V := -680.0
const JUMP_CUT := -220.0
const COYOTE := 0.10
const SPRING_V := -1000.0

var w := 0
var h := 0
var world_h := 720.0
var solid_rects: Array = []      # 合并后的 # 实心矩形
var ice_rects: Array = []        # I 矩形（同时也在 solid_rects 中？冰面独立建碰撞，# 与 I 分开合并）
var oneway_rects: Array = []     # = 顶面矩形
var break_rects: Array = []      # B 矩形
var gate_rects: Array = []       # D 矩形
var switch_rects: Array = []     # E 触发盒
var spring_boxes: Array = []     # S 触发盒
var portal_boxes: Array = []     # 每个入口触发盒
var portal_dest: Array = []      # 每个入口对应的目标中心落点（玩家中心）
var goal_rect := Rect2()
var goal_pos := Vector2.ZERO
var hazards: Array = []          # 静态 ^ 矩形
var moving_hazards: Array = []   # {a: Vector2, b: Vector2, speed: float, p0: Vector2, to_b: bool}
var saws: Array = []             # {a: Vector2, b: Vector2, speed: float, p0: Vector2, to_b: bool, r: float}
var platforms: Array = []        # {a: Vector2, b: Vector2, speed: float, p0: Vector2, to_b: bool}

# 空间哈希（40px 桶）
var solid_grid := {}
var hazard_grid := {}
var _stamp: PackedInt32Array = []
var _qid := 0


class S:
	var x: float = 0.0
	var y: float = 0.0
	var vx: float = 0.0
	var vy: float = 0.0
	var on_floor: bool = false
	var coyote: float = 0.0
	var spring_launched: bool = false
	var on_ice: bool = false
	var pcd: float = 0.0            # 传送门冷却
	var lp: int = -1                # 上一帧重叠的传送门编号
	var ls: int = -1                # 上一帧重叠的弹簧编号
	var gates: int = 0              # 闸门是否已开
	var t: float = 0.0              # 模拟时间
	var plat: int = -1              # 脚下移动平台编号
	var jbuf: float = 0.0           # 跳跃缓冲计时
	var gem_mask: int = 0           # 已收集宝石掩码

	func dup_s() -> S:
		var c := S.new()
		c.x = x; c.y = y; c.vx = vx; c.vy = vy
		c.on_floor = on_floor; c.coyote = coyote
		c.spring_launched = spring_launched; c.on_ice = on_ice
		c.pcd = pcd; c.lp = lp; c.ls = ls; c.gates = gates; c.t = t
		c.plat = plat; c.jbuf = jbuf; c.gem_mask = gem_mask
		return c


func setup_from_level(level_data: Dictionary, root: Node) -> void:
	var grid: Array = level_data["rows"]
	h = grid.size()
	w = grid[0].length()
	world_h = h * 40.0

	# # 合并矩形（与 LevelBuilder 完全一致的贪心合并）
	var rects: Array = _merge_chars(grid, w, h, "#")
	solid_rects.clear()
	for r in rects:
		solid_rects.append(Rect2(r.position.x * 40.0, r.position.y * 40.0, r.size.x * 40.0, r.size.y * 40.0))
	ice_rects.clear()
	for c in level_data["ice_cells"]:
		ice_rects.append(Rect2(c.x * 40.0, c.y * 40.0, 40.0, 40.0))
	for r in ice_rects:
		solid_rects.append(r)

	oneway_rects.clear()
	for c in level_data["oneway_cells"]:
		oneway_rects.append(Rect2(c.x * 40.0, c.y * 40.0, 40.0, 8.0))
	break_rects.clear()
	for c in level_data["breakable_cells"]:
		break_rects.append(Rect2(c.x * 40.0 + 4.0, c.y * 40.0 + 4.0, 36.0, 36.0))
	gate_rects.clear()
	for c in level_data["gate_cells"]:
		gate_rects.append(Rect2(c.x * 40.0 + 2.0, c.y * 40.0, 36.0, 40.0))
	switch_rects.clear()
	for c in level_data["switch_cells"]:
		switch_rects.append(Rect2(c.x * 40.0 + 2.0, (c.y + 1) * 40.0 - 26.0, 36.0, 26.0))

	spring_boxes.clear()
	for c in level_data["spring_cells"]:
		var bot_y: float = (c.y + 1) * 40.0
		spring_boxes.append(Rect2(c.x * 40.0, bot_y - 23.0, 40.0, 18.0))

	portal_boxes.clear()
	portal_dest.clear()
	for pd in level_data["portals"]:
		var a: Vector2i = pd["a"]
		var b: Vector2i = pd["b"]
		var ab := Vector2((a.x + 0.5) * 40.0, (a.y + 1) * 40.0)
		var bb := Vector2((b.x + 0.5) * 40.0, (b.y + 1) * 40.0)
		portal_boxes.append(Rect2(ab.x - 16.0, ab.y - 48.0, 32.0, 48.0))
		portal_dest.append(bb + Vector2(0.0, -16.0))
		portal_boxes.append(Rect2(bb.x - 16.0, bb.y - 48.0, 32.0, 48.0))
		portal_dest.append(ab + Vector2(0.0, -16.0))

	var gc: Vector2i = level_data["goal_cell"]
	goal_pos = Vector2((gc.x + 0.5) * 40.0, (gc.y + 1) * 40.0 - 28.0)
	goal_rect = Rect2(gc.x * 40.0 + 2.0, gc.y * 40.0 - 16.0, 36.0, 56.0)

	hazards.clear()
	for c in level_data["hazard_cells"]:
		hazards.append(Rect2(c.x * 40.0 + 1.0, c.y * 40.0 + 1.0, 38.0, 38.0))

	# 从真实场景读取动态物体的初始相位（与当前时刻 t=0 对齐）
	moving_hazards.clear()
	platforms.clear()
	saws.clear()
	# 收集所有实体子节点
	var entities = root.get_node("Entities")
	var solids_node = root.get_node("Solids")
	for n in entities.get_children():
		var scr = n.get_script()
		if scr == null:
			continue
		var rp: String = str(scr.resource_path)
		if rp.ends_with("MovingHazard.gd"):
			moving_hazards.append({"a": n.get("from_pos"), "b": n.get("to_pos"), "speed": float(n.get("speed")), "p0": n.position, "to_b": true})
		elif rp.ends_with("MovingPlatform.gd"):
			platforms.append({"a": n.get("from_pos"), "b": n.get("to_pos"), "speed": float(n.get("speed")), "p0": n.position, "to_b": true})
	for n in entities.get_children():
		var scr = n.get_script()
		if scr != null and str(scr.resource_path).ends_with("GearSaw.gd"):
			# 静态 X 的 from==to 且 speed==0；移动锯来自 saw 指令
			saws.append({"a": n.get("from_pos"), "b": n.get("to_pos"), "speed": float(n.get("speed")), "p0": n.position, "to_b": true, "static": float(n.get("speed")) <= 0.0})

	_build_grids()


func _merge_chars(grid: Array, gw: int, gh: int, target: String) -> Array:
	var visited := []
	for y in range(gh):
		var row := []
		row.resize(gw)
		row.fill(false)
		visited.append(row)
	var out: Array = []
	for y in range(gh):
		for x in range(gw):
			if grid[y][x] != target or visited[y][x]:
				continue
			var rw := 0
			while x + rw < gw and grid[y][x + rw] == target and not visited[y][x + rw]:
				rw += 1
			var rh := 1
			while y + rh < gh:
				var full := true
				for i in range(rw):
					if grid[y + rh][x + i] != target or visited[y + rh][x + i]:
						full = false
						break
				if not full:
					break
				rh += 1
			for yy in range(y, y + rh):
				for xx in range(x, x + rw):
					visited[yy][xx] = true
			out.append(Rect2i(x, y, rw, rh))
	return out


func _build_grids() -> void:
	solid_grid.clear()
	for i in range(solid_rects.size()):
		var r: Rect2 = solid_rects[i]
		for cx in range(int(floor(r.position.x / 40.0)) - 1, int(floor(r.end.x / 40.0)) + 1):
			for cy in range(int(floor(r.position.y / 40.0)) - 1, int(floor(r.end.y / 40.0)) + 1):
				var k := Vector2i(cx, cy)
				if not solid_grid.has(k):
					solid_grid[k] = []
				solid_grid[k].append(i)
	hazard_grid.clear()
	for i in range(hazards.size()):
		var r: Rect2 = hazards[i]
		for cx in range(int(floor(r.position.x / 40.0)) - 1, int(floor(r.end.x / 40.0)) + 1):
			for cy in range(int(floor(r.position.y / 40.0)) - 1, int(floor(r.end.y / 40.0)) + 1):
				var k := Vector2i(cx, cy)
				if not hazard_grid.has(k):
					hazard_grid[k] = []
				hazard_grid[k].append(i)
	_stamp.resize(solid_rects.size())
	_stamp.fill(0)


func _pingpong_pos(p0: Vector2, a: Vector2, b: Vector2, speed: float, to_b0: bool, t: float) -> Vector2:
	if speed <= 0.0 or a.distance_to(b) < 0.5:
		return p0
	var dist := a.distance_to(b)
	var d_from_p0: float
	if to_b0:
		d_from_p0 = (b - a).normalized().dot(p0 - a) if dist > 0.01 else 0.0
		d_from_p0 = clampf(d_from_p0, 0.0, dist)
	else:
		d_from_p0 = dist - clampf((b - a).normalized().dot(p0 - a), 0.0, dist)
	var period_dist := dist * 2.0
	var travel := fposmod(d_from_p0 + speed * t, period_dist)
	if travel <= dist:
		return a + (b - a).normalized() * travel
	return b - (b - a).normalized() * (travel - dist)


static func _overlap_pos(cx: float, cy: float, r: Rect2) -> bool:
	return cx + HALF > r.position.x + 0.01 and cx - HALF < r.end.x - 0.01 and cy + HALF > r.position.y + 0.01 and cy - HALF < r.end.y - 0.01


func _query_solids(cx: float, cy: float, s: S, extra_gates: bool, plat_rects: Array) -> Array:
	_qid += 1
	var out: Array = []
	var bx0 := int(floor((cx - HALF - 4.0) / 40.0))
	var bx1 := int(floor((cx + HALF + 4.0) / 40.0))
	var by0 := int(floor((cy - HALF - 4.0) / 40.0))
	var by1 := int(floor((cy + HALF + 4.0) / 40.0))
	for bx in range(bx0, bx1 + 1):
		for by in range(by0, by1 + 1):
			var arr: Array = solid_grid.get(Vector2i(bx, by), [])
			for idx in arr:
				if _stamp[idx] != _qid:
					_stamp[idx] = _qid
					out.append(solid_rects[idx])
	for br in break_rects:
		out.append(br)
	if extra_gates and s.gates == 0:
		for gr in gate_rects:
			out.append(gr)
	for pr in plat_rects:
		out.append(pr)
	return out


## 推进单帧物理（与 Player.gd 顺序一致：先输入/跳跃缓冲与可变跳截断 -> 重力 -> 移动与碰撞 -> 交互 Area2D）。
## inp: 0=无 1=左 2=右；jump_held: 是否按住跳跃；jump_fresh: 本帧刚按下跳跃
func step_sim(s: S, dir_axis: int, jump_held: bool, jump_fresh: bool) -> bool:
	# 返回 false 表示死亡/坠落
	# 移动平台位移携带
	var plat_rects: Array = []
	if s.plat >= 0 and s.plat < platforms.size():
		var p: Dictionary = platforms[s.plat]
		var pa: Vector2 = _pingpong_pos(p["p0"], p["a"], p["b"], p["speed"], p["to_b"], s.t)
		var pb: Vector2 = _pingpong_pos(p["p0"], p["a"], p["b"], p["speed"], p["to_b"], s.t + DT)
		s.x += pb.x - pa.x
		s.y += pb.y - pa.y
	for p in platforms:
		var c: Vector2 = _pingpong_pos(p["p0"], p["a"], p["b"], p["speed"], p["to_b"], s.t + DT)
		plat_rects.append(Rect2(c.x - 60.0, c.y - 8.0, 120.0, 16.0))

	var pre_floor := s.on_floor
	if pre_floor:
		s.coyote = COYOTE
	else:
		s.coyote = maxf(0.0, s.coyote - DT)
	s.pcd = maxf(0.0, s.pcd - DT)

	# 水平
	if dir_axis != 0:
		var acc := (ICE_ACCEL if s.on_ice else G_ACCEL) if pre_floor else A_ACCEL
		s.vx = move_toward(s.vx, float(dir_axis) * RUN, acc * DT)
	else:
		var dec := (ICE_DECEL if s.on_ice else G_DECEL) if pre_floor else A_DECEL
		s.vx = move_toward(s.vx, 0.0, dec * DT)

	# 跳跃缓冲（与 Player.gd 一致）
	if jump_fresh:
		s.jbuf = 0.12
	else:
		s.jbuf = maxf(0.0, s.jbuf - DT)
	if s.jbuf > 0.0 and s.coyote > 0.0:
		s.vy = JUMP_V
		s.coyote = 0.0
		s.jbuf = 0.0
		s.spring_launched = false
		s.plat = -1

	if not s.spring_launched and not jump_held and s.vy < JUMP_CUT:
		s.vy = JUMP_CUT

	s.vy = minf(s.vy + GRAV * DT, MAX_FALL)

	var solids := _query_solids(s.x, s.y, s, true, plat_rects)

	# X 移动与推出
	s.x += s.vx * DT
	for r in solids:
		var rect: Rect2 = r
		if _overlap_pos(s.x, s.y, rect):
			# 若玩家垂直中心比矩形顶/底更接近中线以外则允许水平推出；简单按 vx 方向推
			if s.vx > 0.0:
				s.x = rect.position.x - HALF - 0.01
			elif s.vx < 0.0:
				s.x = rect.end.x + HALF + 0.01
			s.vx = 0.0

	# Y 移动与推出
	var pre_bottom := s.y + HALF
	s.y += s.vy * DT
	var on_floor := false
	var on_ice := false
	var new_plat := -1
	for r in solids:
		var rect: Rect2 = r
		if _overlap_pos(s.x, s.y, rect):
			if s.vy >= 0.0 and pre_bottom <= rect.position.y + 10.0:
				s.y = rect.position.y - HALF
				s.vy = 0.0
				on_floor = true
				for ir in ice_rects:
					if absf(ir.position.y - rect.position.y) < 1.0 and s.x + HALF > ir.position.x and s.x - HALF < ir.end.x:
						on_ice = true
						break
				for pi in range(plat_rects.size()):
					var pr: Rect2 = plat_rects[pi]
					if absf(pr.position.y - rect.position.y) < 1.0 and absf(pr.size.x - rect.size.x) < 1.0:
						new_plat = pi
						break
			elif s.vy < 0.0:
				s.y = rect.end.y + HALF + 0.01
				s.vy = 0.0

	# 单向平台
	if not on_floor and s.vy >= 0.0:
		for ow in oneway_rects:
			var r: Rect2 = ow
			if s.x + HALF > r.position.x + 1.0 and s.x - HALF < r.end.x - 1.0:
				if pre_bottom <= r.position.y + 4.5 and s.y + HALF >= r.position.y:
					s.y = r.position.y - HALF
					s.vy = 0.0
					on_floor = true
					break

	# 地面吸附（floor_snap_length = 6）
	if not on_floor and pre_floor and s.vy >= 0.0 and s.vy < 220.0:
		var snap_y := s.y + 6.0
		for r in solids:
			var rect: Rect2 = r
			if s.x + HALF - 2.0 > rect.position.x and s.x - HALF + 2.0 < rect.end.x:
				if s.y + HALF <= rect.position.y + 0.5 and snap_y + HALF >= rect.position.y:
					s.y = rect.position.y - HALF
					s.vy = 0.0
					on_floor = true
					break

	s.on_floor = on_floor
	s.on_ice = on_ice
	s.plat = new_plat
	if on_floor:
		s.spring_launched = false

	# 更新模拟时间
	s.t += DT

	# 弹簧（进出沿触发）
	var cur_s := -1
	for i in range(spring_boxes.size()):
		if _overlap_pos(s.x, s.y, spring_boxes[i]):
			cur_s = i
			if s.ls != i and s.vy >= -1.0:
				s.vy = SPRING_V
				s.spring_launched = true
				s.coyote = 0.0
				s.on_floor = false
			break
	s.ls = cur_s

	# 传送门（进出沿 + 冷却）
	var cur_p := -1
	for i in range(portal_boxes.size()):
		if _overlap_pos(s.x, s.y, portal_boxes[i]):
			cur_p = i
			if s.lp != i and s.pcd <= 0.0:
				s.x = portal_dest[i].x
				s.y = portal_dest[i].y
				s.vx = clampf(s.vx, -220.0, 220.0)
				s.vy = minf(s.vy, 120.0)
				s.pcd = 0.45
				s.coyote = 0.0
				# 传送后重新标记重叠门，防止下一帧立刻被出口送回
				cur_p = -1
				for j in range(portal_boxes.size()):
					if _overlap_pos(s.x, s.y, portal_boxes[j]):
						cur_p = j
						break
			break
	s.lp = cur_p

	# 开关
	for swr in switch_rects:
		if _overlap_pos(s.x, s.y, swr):
			s.gates = 1
			break

	# 危险判定（静态 ^）
	var bx0 := int(floor((s.x - HALF) / 40.0))
	var bx1 := int(floor((s.x + HALF) / 40.0))
	var by0 := int(floor((s.y - HALF) / 40.0))
	var by1 := int(floor((s.y + HALF) / 40.0))
	for bx in range(bx0, bx1 + 1):
		for by in range(by0, by1 + 1):
			var arr: Array = hazard_grid.get(Vector2i(bx, by), [])
			for hi in arr:
				if _overlap_pos(s.x, s.y, hazards[hi]):
					return false

	# 移动危险块与齿轮锯（含 2.5px 安全边距）
	for mh in moving_hazards:
		var c: Vector2 = _pingpong_pos(mh["p0"], mh["a"], mh["b"], mh["speed"], mh["to_b"], s.t)
		var r := Rect2(c.x - 18.5, c.y - 18.5, 37.0, 37.0)
		if _overlap_pos(s.x, s.y, r):
			return false
	for sw in saws:
		if bool(sw.get("static", false)):
			pass
		var c: Vector2 = _pingpong_pos(sw["p0"], sw["a"], sw["b"], sw["speed"], sw["to_b"], s.t)
		# 圆与 AABB 最近点距离
		var nx := clampf(c.x, s.x - HALF, s.x + HALF)
		var ny := clampf(c.y, s.y - HALF, s.y + HALF)
		var dx := c.x - nx
		var dy := c.y - ny
		if dx * dx + dy * dy < (17.0 + 2.0) * (17.0 + 2.0):
			return false

	if s.y > world_h + 70.0:
		return false
	return true
