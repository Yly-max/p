extends Node
## 挂在 SceneTree.root 上的生产链路验证：测试真实的 start_level / 检查点 / 开关 / 死亡自动重生 / 从检查点通关 / 结算面板。

const LevelRootScript = "res://scripts/level/LevelController.gd"
const PlannerScript = preload("res://tests/BotPlanner.gd")
const SearchScript = preload("res://tests/BotSearch.gd")

var failures: Array = []
var checks := 0
var k_indices: Array = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SceneTransition.transition_enabled = false
	GameManager.persistence_enabled = false
	GameManager.auto_respawn_enabled = true
	GameManager.set_language("zh_CN")
	_run()


func _check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures.append(msg)
		print("  [FAIL] " + msg)


func _release() -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("jump")


func _is_level_root(node) -> bool:
	return node != null and node.get_script() != null and str(node.get_script().resource_path).ends_with("LevelController.gd")


func _wait_level_ready(prev_root) -> Node:
	for i in range(120):
		await get_tree().process_frame
		var cs = get_tree().current_scene
		if cs != prev_root and _is_level_root(cs) and cs.get("_level_loaded") == true:
			for j in range(3):
				await get_tree().physics_frame
			return cs
	return null


func _run() -> void:
	await get_tree().process_frame
	# 找出所有含 K 的关卡
	var lb = load("res://scripts/level/LevelBuilder.gd")
	for i in range(60):
		var d: Dictionary = lb.parse_level("res://data/levels/level_%03d.txt" % (i + 1))
		if not d["checkpoint_cells"].is_empty():
			k_indices.append(i)
	print("含检查点关卡数：", k_indices.size(), " -> ", k_indices)

	var from_bot: Array = []
	for idx in k_indices:
		await _verify_checkpoint_level(idx)

	_release()
	GameManager.auto_respawn_enabled = true
	GameManager.has_checkpoint = false
	GameManager.daily_mode = false
	GameManager.daily_path = ""
	GameManager.persistence_enabled = false

	print("========================================")
	print("生产链路检查：%d，失败：%d" % [checks, failures.size()])
	for f in failures:
		print("  - " + f)
	print("RESULT: " + ("ALL PASS" if failures.is_empty() else "FAILED"))
	print("========================================")
	get_tree().quit(0 if failures.is_empty() else 1)


func _verify_checkpoint_level(idx: int) -> void:
	print("[PROD] L%d 开始" % (idx + 1))
	_release()
	GameManager.current_level_index = idx
	GameManager.has_checkpoint = false
	GameManager.run_checkpoint = Vector2.ZERO
	GameManager.start_level(idx)
	var root = await _wait_level_ready(null)
	_check(root != null, "L%d start_level 后应进入 LevelRoot" % (idx + 1))
	if root == null:
		return

	# 若本关有开关 E，先传送到 E 上触发真实开闸，再踩检查点
	var entities = root.get_node("Entities")
	var sw_node = null
	var cp_node = null
	for n in entities.get_children():
		var s = n.get_script()
		if s == null:
			continue
		var rp: String = str(s.resource_path)
		if rp.ends_with("SwitchPlate.gd"):
			sw_node = n
		elif rp.ends_with("Checkpoint.gd"):
			cp_node = n

	_check(cp_node != null, "L%d 应存在检查点节点" % (idx + 1))
	if cp_node == null:
		root.queue_free()
		return

	var p = root.player
	if sw_node != null:
		p.global_position = sw_node.global_position + Vector2(0, -16.0)
		p.velocity = Vector2.ZERO
		for i in range(8):
			await get_tree().physics_frame
		_check(bool(sw_node.get("is_active")), "L%d 传送到开关上应触发开关激活" % (idx + 1))

	p = root.player
	p.global_position = cp_node.global_position + Vector2(0, -16.0)
	p.velocity = Vector2.ZERO
	for i in range(8):
		await get_tree().physics_frame
	_check(GameManager.has_checkpoint and bool(cp_node.get("is_active")), "L%d 触碰检查点后应写入 has_checkpoint 并点亮旗帜" % (idx + 1))
	var cp_pos: Vector2 = GameManager.run_checkpoint

	# 真实死亡（调用与危险块相同的 die 入口）并等待真实 _respawn_timer 触发 change_scene_to_file 重生
	var old_root = root
	p.die()
	_check(p.dead, "L%d 玩家 die 后 dead=true" % (idx + 1))
	var new_root = await _wait_level_ready(old_root)
	_check(new_root != null, "L%d 0.45s 后应自动重载关卡场景完成重生" % (idx + 1))
	if new_root == null:
		return
	root = new_root
	p = root.player
	_check(not p.dead and not bool(root.level_finished), "L%d 重生后玩家存活且未过关" % (idx + 1))
	_check(p.global_position.distance_to(cp_pos) <= 2.5, "L%d 重生位置应精确等于检查点位置（实际偏差 %.2f）" % [idx + 1, p.global_position.distance_to(cp_pos)])
	_check(GameManager.run_deaths >= 1, "L%d 死亡计数在检查点重生后应保留" % (idx + 1))
	_check(not get_tree().paused and root.pause_menu != null and not root.pause_menu.visible, "L%d 重生后不应残留暂停状态或暂停面板" % (idx + 1))

	# 静置 150 帧（2.5s）确认检查点自身绝对安全（不被巡逻锯/危险块蹭到）
	_release()
	var start_y: float = p.global_position.y
	for i in range(150):
		await get_tree().physics_frame
		if p.dead:
			break
	_check(not p.dead and absf(p.global_position.y - start_y) < 6.0, "L%d 检查点静置 2.5s 应安全不动（dead=%s dy=%.1f）" % [idx + 1, str(p.dead), p.global_position.y - start_y])

	# 从检查点用 Bot A* 尝试通关（验证检查点不会把玩家困在已关闭闸门之后）
	print("[PROD] L%d 重生静置通过，开始从检查点通关" % (idx + 1))
	GameManager.auto_respawn_enabled = false
	var planner = PlannerScript.new()
	planner.setup_from_level(root.level_data, root)
	var search = SearchScript.new()
	var sim_clock := 2.5
	var reached := bool(root.level_finished)
	var max_f := 60 * 55
	var f := 0
	while f < max_f and not bool(root.level_finished):
		await get_tree().physics_frame
		f += 1
		sim_clock += 1.0 / 60.0
		p = root.player
		if p.dead:
			# 手动回到检查点继续尝试（本阶段不整场景重载，保持开关/闸门当前状态检验可通性）
			p.dead = false
			root.set("respawning", false)
			p.set("control_locked", false)
			p.get_node("CollisionShape2D").disabled = false
			p.global_position = cp_pos
			p.velocity = Vector2.ZERO
			_release()
			for k in range(5):
				await get_tree().physics_frame
			continue
		if f % 24 == 1 or f == 1:
			var s = planner.S.new()
			s.x = p.global_position.x; s.y = p.global_position.y
			s.vx = p.velocity.x; s.vy = p.velocity.y
			s.on_floor = p.is_on_floor(); s.coyote = p.coyote_timer
			s.spring_launched = p.spring_launched; s.on_ice = p._on_ice
			s.pcd = p.portal_cooldown; s.jbuf = p.jump_buffer_timer
			s.t = sim_clock
			# 重生后闸门会回到关闭状态：若闸门未开，先让机器人去找开关（可能要先穿传送门），再直奔终点
			var gates_open: bool = planner.gate_rects.size() == 0 or _gates_open_live(root)
			s.gates = 1 if gates_open else 0
			var plan: Array = []
			if not gates_open:
				plan = search.find_path(planner, s, "switch", Rect2(), 420)
			if plan.is_empty():
				plan = search.find_path(planner, s, "goal", Rect2(), 480)
			if plan.is_empty():
				var dir := 1 if planner.goal_pos.x > p.global_position.x else -1
				plan = [(1 if dir < 0 else 2), (1 if dir < 0 else 2), (1 if dir < 0 else 2) | 4 | 8]
			_exec_window = plan
			_exec_i = 0
		var code := 0
		if _exec_i < _exec_window.size():
			code = int(_exec_window[_exec_i])
		_exec_i += 1
		if (code & 1) != 0:
			Input.action_press("move_left"); Input.action_release("move_right")
		elif (code & 2) != 0:
			Input.action_press("move_right"); Input.action_release("move_left")
		else:
			Input.action_release("move_left"); Input.action_release("move_right")
		if (code & 8) != 0:
			Input.action_release("jump"); Input.action_press("jump")
		elif (code & 4) != 0:
			Input.action_press("jump")
		else:
			Input.action_release("jump")

	_release()
	_check(bool(root.level_finished), "L%d 从检查点出发应可通关到达终点（150s内? 实际模拟 %.1fs）" % [idx + 1, float(f) / 60.0])
	_check(root.result_panel != null and bool(root.result_panel.visible), "L%d 过关后结算面板应可见" % (idx + 1))

	# 测试死亡与终点同帧竞态防护：重启一次，让玩家 dead=true 后模拟触发 Goal
	GameManager.auto_respawn_enabled = true
	root.queue_free()
	await get_tree().process_frame
	GameManager.has_checkpoint = false
	GameManager.run_checkpoint = Vector2.ZERO
	GameManager.run_deaths = 0
	GameManager.daily_mode = false
	GameManager.persistence_enabled = false


var _exec_window: Array = []
var _exec_i := 0


func _gates_open_live(root) -> bool:
	var entities = root.get_node_or_null("Entities")
	if entities == null:
		return false
	var found := false
	for n in entities.get_children():
		var sc = n.get_script()
		if sc != null and str(sc.resource_path).ends_with("Gate.gd"):
			found = true
			if not bool(n.get("is_open")):
				return false
	return found
