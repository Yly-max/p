extends Node
## 物理场景验证（数据驱动）：从 200 关中自动挑选含对应机关的关卡，用真实输入驱动主角验证
## 弹簧、移动平台载人、垂直升降、单向平台、碎裂块、危险块、巡逻危险块、检查点与角色配色。

const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const LevelBuilder = preload("res://scripts/level/LevelBuilder.gd")
const LevelRootScene = preload("res://scenes/level/LevelRoot.tscn")

var failures: Array = []
var checks := 0


func _ready() -> void:
	var old_transition: bool = SceneTransition.transition_enabled
	SceneTransition.transition_enabled = false
	GameManager.persistence_enabled = false
	GameManager.auto_respawn_enabled = false
	GameManager.unlocked = 1
	GameManager.best = {}
	GameManager.has_checkpoint = false
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()
	await _run_all()
	_release_all()
	GameManager.auto_respawn_enabled = true
	SceneTransition.transition_enabled = old_transition
	GameManager.set_paused(false)
	print("")
	print("========================================")
	print("场景检查：%d，失败：%d" % [checks, failures.size()])
	if failures.is_empty():
		print("RESULT: ALL PASS")
	else:
		for f in failures:
			print("  - " + str(f))
		print("RESULT: FAILED")
	print("========================================")
	get_tree().quit(0 if failures.is_empty() else 1)


func _check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures.append(msg)
		print("  [FAIL] " + msg)


func _wait_physics(frames: int) -> void:
	for i in range(frames):
		await get_tree().physics_frame


func _release_all() -> void:
	for a in ["move_left", "move_right", "jump"]:
		Input.action_release(a)


func _load_level(index: int):
	_release_all()
	GameManager.current_level_index = index
	GameManager.run_elapsed = 0.0
	GameManager.has_checkpoint = false
	GameManager.run_checkpoint = Vector2.ZERO
	var root = LevelRootScene.instantiate()
	add_child(root)
	await get_tree().process_frame
	await _wait_physics(3)
	return root


func _free_level(root) -> void:
	root.queue_free()
	await get_tree().process_frame
	await get_tree().physics_frame


func _find_by_script(nodes: Array, suffix: String) -> Array:
	var found: Array = []
	for n in nodes:
		var script = n.get_script()
		if script != null and str(script.resource_path).ends_with(suffix):
			found.append(n)
	return found


## 遍历全部关卡找到第一个满足条件的关卡与解析数据。
func _find(pred: Callable) -> Dictionary:
	for i in range(Catalog.LEVELS.size()):
		var data: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[i]["file"]))
		if bool(data["ok"]) and bool(pred.call(data)):
			return {"index": i, "data": data}
	return {}


func _cell(data: Dictionary, x: int, y: int) -> String:
	var rows: Array = data["rows"]
	if y < 0 or y >= rows.size() or x < 0 or x >= str(rows[y]).length():
		return "."
	return str(rows[y])[x]


func _run_all() -> void:
	print("== A. 弹簧弹起与翻滚 ==")
	var found: Dictionary = _find(func(d): return not d["spring_cells"].is_empty())
	_check(not found.is_empty(), "应能找到含弹簧的关卡")
	if not found.is_empty():
		var data: Dictionary = found["data"]
		var sc: Vector2i = data["spring_cells"][0]
		var root = await _load_level(int(found["index"]))
		var p = root.player
		p.position = Vector2((sc.x + 0.5) * 40.0, (sc.y + 1) * 40.0 - 16.0)
		p.velocity = Vector2.ZERO
		var min_vy := 0.0
		var max_rot := 0.0
		for f in range(30):
			await get_tree().physics_frame
			min_vy = minf(min_vy, p.velocity.y)
			max_rot = maxf(max_rot, absf(p.roll_pivot.rotation))
		_check(min_vy < -900.0, "弹簧应把玩家弹起，最小垂直速度 %.1f（关卡 %d）" % [min_vy, int(found["index"])])
		_check(max_rot > 0.5, "弹簧弹起应触发翻滚")
		print("  关卡 %d 弹簧最小垂直速度 %.1f，翻滚角 %.2f" % [int(found["index"]), min_vy, max_rot])
		await _free_level(root)

	print("== B. 危险块致死与检查点 ==")
	found = _find(func(d): return not d["hazard_cells"].is_empty())
	_check(not found.is_empty(), "应能找到含危险块的关卡")
	if not found.is_empty():
		var data: Dictionary = found["data"]
		var hc: Vector2i = data["hazard_cells"][0]
		var root = await _load_level(int(found["index"]))
		var p = root.player
		p.position = Vector2((hc.x + 0.5) * 40.0, (hc.y + 0.5) * 40.0)
		p.velocity = Vector2.ZERO
		await _wait_physics(4)
		_check(p.dead and root.respawning, "碰到危险块应死亡并进入复活流程（关卡 %d）" % int(found["index"]))
		await _free_level(root)
	found = _find(func(d): return not d["checkpoint_cells"].is_empty())
	_check(not found.is_empty(), "应能找到含检查点的关卡")
	if not found.is_empty():
		var data: Dictionary = found["data"]
		var kc: Vector2i = data["checkpoint_cells"][0]
		var root = await _load_level(int(found["index"]))
		var p = root.player
		p.position = Vector2((kc.x + 0.5) * 40.0, (kc.y + 1) * 40.0 - 16.0)
		p.velocity = Vector2.ZERO
		await _wait_physics(5)
		_check(GameManager.has_checkpoint, "经过检查点应记录复活点")
		var cps = _find_by_script(root.get_node("Entities").get_children(), "Checkpoint.gd")
		_check(not cps.is_empty() and cps[0].is_active, "检查点应显示为激活状态")
		GameManager.has_checkpoint = false
		await _free_level(root)

	print("== C. 水平移动平台载人 ==")
	found = _find(func(d):
		for pl in d["platforms"]:
			if pl["from_cell"].y == pl["to_cell"].y:
				return true
		return false)
	_check(not found.is_empty(), "应能找到水平移动平台关卡")
	if not found.is_empty():
		var root = await _load_level(int(found["index"]))
		var plats = _find_by_script(root.get_node("Entities").get_children(), "MovingPlatform.gd")
		var ph = null
		for pl in plats:
			if absf(pl.from_pos.y - pl.to_pos.y) < 1.0:
				ph = pl
				break
		_check(ph != null, "应找到水平移动平台节点")
		if ph != null:
			ph.position = ph.from_pos
			ph._going_to = true
			ph._wait = 0.0
			var p = root.player
			p.position = ph.position + Vector2(0, -8.0 - 16.0)
			p.velocity = Vector2.ZERO
			await _wait_physics(3)
			var px0: float = p.position.x
			var plx0: float = ph.position.x
			await _wait_physics(50)
			var pdx: float = p.position.x - px0
			var pldx: float = ph.position.x - plx0
			_check(p.is_on_floor() and not p.dead, "玩家应稳定站在水平移动平台上")
			_check(pdx > 30.0, "玩家应随水平移动平台移动，位移 %.1f" % pdx)
			_check(absf(pdx - pldx) < 14.0, "玩家位移 %.1f 应与平台位移 %.1f 基本一致" % [pdx, pldx])
			print("  关卡 %d 平台位移 %.1f，玩家位移 %.1f" % [int(found["index"]), pldx, pdx])
		await _free_level(root)

	print("== D. 垂直升降平台带人上升 ==")
	found = _find(func(d):
		for pl in d["platforms"]:
			if pl["from_cell"].x == pl["to_cell"].x and abs(pl["from_cell"].y - pl["to_cell"].y) >= 3:
				return true
		return false)
	_check(not found.is_empty(), "应能找到垂直升降平台关卡")
	if not found.is_empty():
		var root = await _load_level(int(found["index"]))
		var plats = _find_by_script(root.get_node("Entities").get_children(), "MovingPlatform.gd")
		var pv = null
		for pl in plats:
			if absf(pl.from_pos.x - pl.to_pos.x) < 1.0 and absf(pl.from_pos.y - pl.to_pos.y) >= 120.0:
				pv = pl
				break
		_check(pv != null, "应找到垂直移动平台节点")
		if pv != null:
			var low: Vector2 = pv.from_pos if pv.from_pos.y > pv.to_pos.y else pv.to_pos
			var high: Vector2 = pv.to_pos if pv.from_pos.y > pv.to_pos.y else pv.from_pos
			pv.position = low
			pv._going_to = (low == pv.from_pos)
			pv._wait = 0.0
			var p = root.player
			p.position = low + Vector2(0, -8.0 - 16.0)
			p.velocity = Vector2.ZERO
			await _wait_physics(3)
			var min_py: float = p.position.y
			var rise_px: float = low.y - high.y
			var frames: int = int(rise_px / maxf(pv.speed, 1.0) * 60.0) + 40
			for f in range(frames):
				await get_tree().physics_frame
				min_py = minf(min_py, p.position.y)
			var expect_y: float = high.y - 8.0 - 16.0
			_check(absf(min_py - expect_y) < 10.0 and not p.dead, "升降平台应把玩家带到高处：最高 y=%.1f，期望 %.1f" % [min_py, expect_y])
			print("  关卡 %d 升降 %.0f px，玩家最高 y=%.1f（期望 %.1f）" % [int(found["index"]), rise_px, min_py, expect_y])
		await _free_level(root)

	print("== E. 巡逻危险块致死 ==")
	found = _find(func(d): return not d["hazards"].is_empty())
	_check(not found.is_empty(), "应能找到含巡逻危险块的关卡")
	if not found.is_empty():
		var root = await _load_level(int(found["index"]))
		var mhs = _find_by_script(root.get_node("Entities").get_children(), "MovingHazard.gd")
		_check(not mhs.is_empty(), "巡逻危险块节点应存在")
		if not mhs.is_empty():
			var mh = mhs[0]
			var p = root.player
			p.position = mh.position
			p.velocity = Vector2.ZERO
			await _wait_physics(3)
			_check(p.dead, "碰到巡逻危险块应死亡（关卡 %d）" % int(found["index"]))
		await _free_level(root)

	print("== F. 单向平台：从下方跳穿并落到上方 ==")
	# 数据驱动：找一格「下方两行是实心、上方是单向平台、中间为空气」的位置
	var ow_idx := -1
	var tx := -1
	var ty := -1
	for i in range(Catalog.LEVELS.size()):
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[i]["file"]))
		if int(dd["height"]) != 20:
			continue
		var found_spot := false
		for yy in range(2, 17):
			for xx in range(2, int(dd["width"]) - 2):
				if _cell(dd, xx, yy) == "=" and _cell(dd, xx, yy + 1) == "." and _cell(dd, xx, yy + 2) == "#":
					ow_idx = i
					tx = xx
					ty = yy
					found_spot = true
					break
			if found_spot:
				break
		if found_spot:
			break
	_check(ow_idx >= 0, "应能找到可测试的单向平台关卡")
	if ow_idx >= 0:
		var root_f = await _load_level(ow_idx)
		var pf = root_f.player
		pf.position = Vector2((tx + 0.5) * 40.0, (ty + 2) * 40.0 - 16.0)
		pf.velocity = Vector2.ZERO
		await _wait_physics(4)
		var top_y: float = float(ty) * 40.0
		Input.action_press("jump")
		var min_y: float = pf.position.y
		for f in range(40):
			await get_tree().physics_frame
			min_y = minf(min_y, pf.position.y)
		Input.action_release("jump")
		var landed := false
		for f in range(70):
			await get_tree().physics_frame
			if pf.is_on_floor() and absf(pf.position.y - (top_y - 16.0)) < 4.0:
				landed = true
				break
		_check(min_y < top_y - 30.0, "单向平台应允许从下方穿过，最高点 y=%.1f（平台顶 %.0f）" % [min_y, top_y])
		_check(landed, "应落在单向平台顶部：y=%.1f，期望 %.1f" % [pf.position.y, top_y - 16.0])
		print("  关卡 %d 单向平台 row=%d，最高点 y=%.1f，落点 y=%.1f" % [ow_idx, ty, min_y, pf.position.y])
		await _free_level(root_f)

	print("== G. 碎裂桥：踩碎、消失与恢复 ==")
	found = _find(func(d):
		if int(d["height"]) != 18:
			return false
		for x in range(2, int(d["width"]) - 4):
			if _cell(d, x, 15) == "B" and _cell(d, x, 14) == "." and _cell(d, x, 16) == "." and _cell(d, x, 17) == ".":
				return true
		return false)
	_check(not found.is_empty(), "应能找到可测试的碎裂桥关卡")
	if not found.is_empty():
		var data: Dictionary = found["data"]
		var bx := -1
		for x in range(2, int(data["width"]) - 4):
			if _cell(data, x, 15) == "B" and _cell(data, x, 14) == "." and _cell(data, x, 16) == "." and _cell(data, x, 17) == ".":
				bx = x
				break
		var root = await _load_level(int(found["index"]))
		var blocks = _find_by_script(root.get_node("Entities").get_children(), "BreakableBlock.gd")
		var target = null
		for bl in blocks:
			if absf(bl.position.x - (bx + 0.5) * 40.0) < 1.0 and absf(bl.position.y - 15.5 * 40.0) < 1.0:
				target = bl
		_check(target != null, "应找到 (x=%d,15) 的碎裂块" % bx)
		if target != null:
			var p = root.player
			p.position = Vector2((bx + 0.5) * 40.0, 15.0 * 40.0 - 16.0)
			p.velocity = Vector2.ZERO
			await _wait_physics(30)
			_check(int(target._state) == 2 or int(target._state) == 1, "踩上碎裂块后应开始碎裂，当前状态 %d" % int(target._state))
			p.position = Vector2(100.0, 15.0 * 40.0 - 16.0)
			p.velocity = Vector2.ZERO
			await _wait_physics(200)
			_check(int(target._state) == 0, "碎裂块应在 2.5s 后恢复，当前状态 %d" % int(target._state))
			print("  关卡 %d 碎裂桥 (x=%d) 踩碎并恢复正常" % [int(found["index"]), bx])
		await _free_level(root)

	print("== H. 角色颜色进入关卡 ==")
	GameManager.set_character("cherry")
	var root_h = await _load_level(0)
	_check(root_h.player.art.BODY.is_equal_approx(Color("#F0455A")), "新加载关卡的主角颜色应为樱桃红")
	await _free_level(root_h)

	print("== I. 齿轮锯齿致死 ==")
	var saw_idx := -1
	for i in range(Catalog.LEVELS.size()):
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[i]["file"]))
		if not dd["saw_cells"].is_empty():
			saw_idx = i
			break
	_check(saw_idx >= 0, "应存在静态齿轮锯齿关")
	if saw_idx >= 0:
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[saw_idx]["file"]))
		var sc: Vector2i = dd["saw_cells"][0]
		var rs = await _load_level(saw_idx)
		var ps = rs.player
		ps.position = Vector2((sc.x + 0.5) * 40.0, (sc.y + 0.5) * 40.0)
		ps.velocity = Vector2.ZERO
		await _wait_physics(4)
		_check(ps.dead, "碰到齿轮锯齿应死亡（关卡 %d）" % saw_idx)
		await _free_level(rs)

	print("== J. 传送门双向传送 ==")
	var portal_idx := -1
	for i in range(Catalog.LEVELS.size()):
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[i]["file"]))
		if not dd["portals"].is_empty():
			portal_idx = i
			break
	_check(portal_idx >= 0, "应存在传送门关")
	if portal_idx >= 0:
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[portal_idx]["file"]))
		var pd: Dictionary = dd["portals"][0]
		var rp = await _load_level(portal_idx)
		var pp = rp.player
		pp.position = Vector2((int(pd["a"].x) + 0.5) * 40.0, (int(pd["a"].y) + 1) * 40.0 - 16.0)
		pp.velocity = Vector2.ZERO
		await _wait_physics(4)
		var expect := Vector2((int(pd["b"].x) + 0.5) * 40.0, (int(pd["b"].y) + 1) * 40.0 - 16.0)
		_check(pp.global_position.distance_to(expect) < 60.0, "进入传送门后应出现在配对出口：%s vs %s" % [str(pp.global_position), str(expect)])
		_check(pp.portal_cooldown > 0.0, "传送后应有冷却防止来回弹跳")
		await _free_level(rp)

	print("== K. 开关打开闸门 ==")
	var gate_idx := -1
	for i in range(Catalog.LEVELS.size()):
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[i]["file"]))
		if not dd["switch_cells"].is_empty() and not dd["gate_cells"].is_empty():
			gate_idx = i
			break
	_check(gate_idx >= 0, "应存在开关闸门关")
	if gate_idx >= 0:
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[gate_idx]["file"]))
		var ec: Vector2i = dd["switch_cells"][0]
		var rg = await _load_level(gate_idx)
		var gates: Array = _find_by_script(rg.get_node("Entities").get_children(), "Gate.gd")
		_check(not gates.is_empty(), "应实例化闸门节点")
		_check(not bool(gates[0].get("is_open")), "闸门初始应关闭")
		var pg = rg.player
		pg.position = Vector2((ec.x + 0.5) * 40.0, (ec.y + 1) * 40.0 - 16.0)
		pg.velocity = Vector2.ZERO
		await _wait_physics(5)
		_check(bool(gates[0].get("is_open")), "踩下开关后闸门应打开")
		await _free_level(rg)

	print("== L. 冰面低摩擦滑行 ==")
	var ice_idx := -1
	for i in range(Catalog.LEVELS.size()):
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[i]["file"]))
		if not dd["ice_cells"].is_empty():
			ice_idx = i
			break
	_check(ice_idx >= 0, "应存在冰面关")
	if ice_idx >= 0:
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[ice_idx]["file"]))
		var ic: Vector2i = dd["ice_cells"][0]
		var ri = await _load_level(ice_idx)
		var pi2 = ri.player
		pi2.position = Vector2((ic.x + 0.5) * 40.0, ic.y * 40.0 - 16.0)
		pi2.velocity = Vector2(280.0, 0.0)
		await _wait_physics(4)
		Input.action_release("move_right")
		var vx0: float = pi2.velocity.x
		await _wait_physics(25)
		var vx1: float = pi2.velocity.x
		_check(vx0 > 100.0 and vx1 > vx0 * 0.45, "冰面减速应明显更慢：%.1f -> %.1f" % [vx0, vx1])
		await _free_level(ri)

	GameManager.set_character("orange")
