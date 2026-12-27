extends RefCounted
## 基于 BotPlanner 副本模拟的加权 A* 宏观动作搜索，输出逐帧按键编码序列。
## 编码：1=左, 2=右（0=松开左右）, 4=按住跳跃, 8=本帧刚按下跳跃。

const PlannerScript = preload("res://tests/BotPlanner.gd")
const DT := 1.0 / 60.0

# [dir, jump_hold_frames, total_frames]
const MACROS := [
	[-1, 0, 14], [1, 0, 14],
	[-1, 0, 28], [1, 0, 28],
	[0, 0, 10], [0, 0, 26],
	[-1, 24, 36], [1, 24, 36], [0, 24, 34],
	[-1, 8, 24], [1, 8, 24],
	[-1, 24, 52], [1, 24, 52],
	[-1, 14, 28], [1, 14, 28],
	[0, 0, 90], [0, 0, 170],
]


## mode: "goal" / "switch" / "gem"
## gem_rect: mode=="gem" 时的目标拾取盒
func find_path(planner, start_s, mode: String, gem_rect: Rect2 = Rect2(), max_expand: int = 550, weight: float = 3.0) -> Array:
	# 预生成宝石拾取盒列表（仅 gem 模式用）
	var t_nodes: Array = []     # S
	var t_parent: Array = []    # int
	var t_input_start: Array = []
	var t_input_count: Array = []
	# 为省内存，节点只记录产生它的宏参数，回溯时按宏重新生成输入序列
	t_parent.append(-1)
	t_input_start.append(-1)
	t_input_count.append(0)
	t_nodes.append(start_s.dup_s())

	var g_score := PackedFloat64Array()
	g_score.append(0.0)
	var best_key := {}
	best_key[_key_of(start_s)] = 0.0

	# 简易二叉最小堆：存 [f, index]
	var heap: Array = []
	_heap_push(heap, [0.0, 0])

	var expansions := 0
	var found_idx := -1
	var target_cache := Vector2()

	while not heap.is_empty() and expansions < max_expand:
		var top: Array = _heap_pop(heap)
		var idx: int = top[1]
		var s = t_nodes[idx]
		var g: float = g_score[idx]
		expansions += 1

		if _is_goal(planner, s, mode, gem_rect):
			found_idx = idx
			break

		for mi in range(MACROS.size()):
			var m: Array = MACROS[mi]
			var ns = s.dup_s()
			var dir: int = m[0]
			var jf: int = m[1]
			var tot: int = m[2]
			var alive := true
			var seg: Array = []
			# 在开关阶段若已开闸可提前终止本段，节省帧数
			for f in range(tot):
				var jh := (jf > 0 and f < jf)
				var jfresh := (jf > 0 and f == 0)
				if not planner.step_sim(ns, dir, jh, jfresh):
					alive = false
					break
				var code: int = (1 if dir < 0 else (2 if dir > 0 else 0)) | (4 if jh else 0) | (8 if jfresh else 0)
				seg.append(code)
				if mode == "switch" and ns.gates == 1 and f >= 4:
					break
			if not alive:
				continue
			var ng: float = g + float(seg.size()) * DT + _macro_penalty(planner, s, ns, m)
			var k := _key_of(ns)
			if best_key.has(k) and float(best_key[k]) <= ng + 0.05:
				continue
			best_key[k] = ng
			var ni := t_nodes.size()
			t_nodes.append(ns)
			t_parent.append(idx)
			t_input_start.append(mi)
			t_input_count.append(seg.size())
			g_score.append(ng)
			var hval: float = _heuristic(planner, ns, mode, gem_rect)
			_heap_push(heap, [ng + weight * hval, ni])

	if found_idx < 0:
		return []

	# 回溯节点链
	var chain: Array = []
	var cur := found_idx
	while cur > 0:
		chain.push_front(cur)
		cur = t_parent[cur]
	var out: Array = []
	for ni in chain:
		var mi: int = t_input_start[ni]
		var m: Array = MACROS[mi]
		var dir: int = m[0]
		var jf: int = m[1]
		var count: int = t_input_count[ni]
		for f in range(count):
			var jh := (jf > 0 and f < jf)
			var jfresh := (jf > 0 and f == 0)
			out.append((1 if dir < 0 else (2 if dir > 0 else 0)) | (4 if jh else 0) | (8 if jfresh else 0))
	return out


func _macro_penalty(planner, s0, ns, m: Array) -> float:
	# 轻微惩罚长时间原地不动与跳跃急停，鼓励顺畅前进
	if int(m[0]) == 0 and int(m[1]) == 0:
		if int(s0.plat) >= 0:
			return 0.0
		if int(m[2]) >= 80:
			return 1.2
		return 0.18
	if int(m[1]) > 0:
		# 跳跃宏附加成本，避免平地无意义起跳撞锯齿
		return 0.34
	return 0.0


func _is_goal(planner, s, mode: String, gem_rect: Rect2) -> bool:
	if mode == "goal":
		return _overlap(s.x, s.y, planner.goal_rect)
	elif mode == "switch":
		return s.gates == 1
	elif mode == "gem":
		return _overlap(s.x, s.y, gem_rect)
	return false


func _overlap(cx: float, cy: float, r: Rect2) -> bool:
	return cx + 16.0 > r.position.x and cx - 16.0 < r.end.x and cy + 16.0 > r.position.y and cy - 16.0 < r.end.y


func _heuristic(planner, s, mode: String, gem_rect: Rect2) -> float:
	if mode == "goal":
		return Vector2(s.x, s.y).distance_to(planner.goal_pos) / 300.0
	elif mode == "switch":
		# 取最近未触发开关的距离
		var best := 99999.0
		for r in planner.switch_rects:
			var d: float = Vector2(s.x, s.y).distance_to(r.get_center())
			best = minf(best, d)
		return best / 300.0
	elif mode == "gem":
		return Vector2(s.x, s.y).distance_to(gem_rect.get_center()) / 300.0
	return 0.0


func _key_of(s) -> String:
	return "%d,%d,%d,%d,%d,%d" % [
		int(round(s.x / 16.0)),
		int(round(s.y / 16.0)),
		int(round(s.vx / 110.0)),
		int(round(s.vy / 130.0)),
		s.gates,
		int(s.t * 12.0) % 5,
	]


func _heap_push(heap: Array, item: Array) -> void:
	heap.append(item)
	var i := heap.size() - 1
	while i > 0:
		var p := (i - 1) / 2
		if float(heap[p][0]) <= float(heap[i][0]):
			break
		var tmp = heap[p]
		heap[p] = heap[i]
		heap[i] = tmp
		i = p


func _heap_pop(heap: Array) -> Array:
	var top: Array = heap[0]
	var last = heap.pop_back()
	if not heap.is_empty():
		heap[0] = last
		var i := 0
		var n := heap.size()
		while true:
			var l := i * 2 + 1
			var r := l + 1
			var smallest := i
			if l < n and float(heap[l][0]) < float(heap[smallest][0]):
				smallest = l
			if r < n and float(heap[r][0]) < float(heap[smallest][0]):
				smallest = r
			if smallest == i:
				break
			var tmp = heap[smallest]
			heap[smallest] = heap[i]
			heap[i] = tmp
			i = smallest
	return top
