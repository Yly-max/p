extends Node
## 引擎内自动通关测试：真实实例化 LevelRoot，用 BotPlanner/BotSearch 驱动真实 Player 跑关。
## 用法：godot --headless --fixed-fps 60 res://tests/AutoPlayAll.tscn -- --from=0 --to=60 --tag=p1

const LevelRootScene = preload("res://scenes/level/LevelRoot.tscn")
const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const LevelBuilder = preload("res://scripts/level/LevelBuilder.gd")
const PlannerScript = preload("res://tests/BotPlanner.gd")
const SearchScript = preload("res://tests/BotSearch.gd")

var from_idx := 0
var to_idx := 60
var tag := "p0"
var max_sim_sec := 85.0
var trace_idx := -1
var custom_list: Array = []
var mirror_mode := false
const DailyScript = preload("res://scripts/data/DailyChallenge.gd")
var rng := RandomNumberGenerator.new()
var cur_deaths := 0
var cur_sim_clock := 0.0
var _tl: Array = []
var report_path := "res://build/autoplay_p0.json"


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if str(arg).begins_with("--from="):
			from_idx = int(str(arg).substr(7))
		elif str(arg).begins_with("--to="):
			to_idx = int(str(arg).substr(5))
		elif str(arg).begins_with("--tag="):
			tag = str(arg).substr(6)
		elif str(arg) == "--mirror=1":
			mirror_mode = true
		elif str(arg).begins_with("--list="):
			for part in str(arg).substr(7).split(","):
				if str(part).strip_edges() != "":
					custom_list.append(int(part))
		elif str(arg).begins_with("--trace="):
			trace_idx = int(str(arg).substr(8))
		elif str(arg).begins_with("--maxsec="):
			max_sim_sec = float(str(arg).substr(9))
	report_path = "res://build/autoplay_%s.json" % tag

	SceneTransition.transition_enabled = false
	GameManager.persistence_enabled = false
	GameManager.auto_respawn_enabled = false
	GameManager.unlocked = 60
	GameManager.set_language("zh_CN")

	var results: Array = []
	var indices: Array = custom_list if not custom_list.is_empty() else range(from_idx, mini(to_idx, Catalog.LEVELS.size()))
	for idx in indices:
		var r: Dictionary = await _play_level(idx)
		results.append(r)
		if trace_idx >= 0 and r.get("index", -1) == trace_idx:
			print("\n".join(_tl))
			_tl.clear()
		print("LEVEL %02d (%s) finished=%s time=%.1fs deaths=%d gems=%d/%d teleports=%d switch=%s fail=%s wall=%.2fs" % [
			idx + 1, str(Catalog.LEVELS[idx]["id"]), str(r["finished"]), float(r["sim_time"]), int(r["deaths"]),
			int(r["max_gems"]), int(r["total_gems"]), int(r["teleports"]), str(r["saw_switch"]), str(r["fail_reason"]), float(r["wall_sec"])
		])
		var f := FileAccess.open(report_path, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(results, "  "))
			f.close()

	_release_input()
	GameManager.daily_mode = false
	GameManager.has_checkpoint = false
	GameManager.persistence_enabled = false
	print("AUTOPLAY BATCH %s DONE (%d-%d)" % [tag, from_idx, to_idx])
	get_tree().quit(0)


func _release_input() -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("jump")


func _load_level_instance(idx: int):
	var root = LevelRootScene.instantiate()
	add_child(root)
	await get_tree().process_frame
	for i in range(3):
		await get_tree().physics_frame
	return root


func _gates_open_live(root) -> bool:
	var entities = root.get_node("Entities")
	for n in entities.get_children():
		if n.get("is_open") != null and bool(n.get("is_open")):
			return true
	# 若本关有开关且至少一个激活也算已开闸
	for n in entities.get_children():
		var s = n.get_script()
		if s != null and str(s.resource_path).ends_with("SwitchPlate.gd") and bool(n.get("is_active")):
			return true
	return false


func _play_level(idx: int) -> Dictionary:
	var wall_start := Time.get_ticks_msec()
	_release_input()
	GameManager.current_level_index = idx
	if mirror_mode:
		GameManager.daily_mode = true
		GameManager.daily_path = "user://mirror_%03d.txt" % (idx + 1)
		var mf := FileAccess.open(GameManager.daily_path, FileAccess.WRITE)
		if mf != null:
			mf.store_string(DailyScript.build_daily_text(idx, true))
			mf.close()
	else:
		GameManager.daily_mode = false
		GameManager.daily_path = ""
	GameManager.run_elapsed = 0.0
	GameManager.run_deaths = 0
	GameManager.has_checkpoint = false
	GameManager.run_checkpoint = Vector2.ZERO

	var root = await _load_level_instance(idx)
	var level_data: Dictionary = root.level_data
	if not bool(level_data.get("ok", false)):
		root.queue_free()
		return {"index": idx, "finished": false, "fail_reason": "关卡解析失败", "sim_time": 0.0, "deaths": 0, "max_gems": 0, "total_gems": 3, "teleports": 0, "saw_switch": false, "wall_sec": 0.0}

	var planner = PlannerScript.new()
	planner.setup_from_level(level_data, root)
	var search = SearchScript.new()

	var max_frames := int(max_sim_sec * 60.0)
	var sim_frames := 0
	var sim_clock := 0.0
	var deaths := 0
	var max_gems := 0
	var teleports := 0
	var saw_switch := false
	var plan: Array = []
	var plan_i := 0
	var chunk_limit := 24
	var need_replan := true
	var since_respawn := 99
	var failed_plans := 0
	var last_pos := Vector2.ZERO
	var stuck_frames := 0
	var death_spots := {}
	var gem_plan_budget := 0
	var finish_reason := ""

	while sim_frames < max_frames and not bool(root.level_finished):
		await get_tree().physics_frame
		sim_frames += 1
		sim_clock += 1.0 / 60.0
		cur_sim_clock = sim_clock

		var p = root.player
		if p == null:
			break

		# 统计宝石最高收集数、开关激活
		cur_deaths = deaths
		max_gems = maxi(max_gems, int(root.collected_count))
		for n in root.get_node("Entities").get_children():
			var s = n.get_script()
			if s != null and str(s.resource_path).ends_with("SwitchPlate.gd") and bool(n.get("is_active")):
				saw_switch = true

		# 检测传送（单帧位移 > 180px 且非死亡）
		since_respawn += 1
		if not p.dead and since_respawn > 8:
			if p.global_position.distance_to(last_pos) > 180.0 and last_pos.distance_to(p.global_position) < 4000.0:
				# 排除普通重生（死亡时 p.dead 已处理）
				if sim_frames > 5:
					teleports += 1
		if not p.dead:
			last_pos = p.global_position

		# 卡死检测
		if sim_frames > 10 and p.global_position.distance_to(last_pos) < 0.3 and absf(p.velocity.x) < 5.0 and p.is_on_floor():
			stuck_frames += 1
		else:
			stuck_frames = maxi(0, stuck_frames - 4)

		# 死亡与检查点重生（走 LevelRoot 重新加载的真实分支）
		if p.dead:
			deaths += 1
			var dcell := Vector2i(int(p.global_position.x / 40.0), int(p.global_position.y / 40.0))
			var cause := _death_cause(planner, p.global_position)
			var dkey := "%d,%d:%s" % [dcell.x, dcell.y, cause]
			death_spots[dkey] = int(death_spots.get(dkey, 0)) + 1
			_release_input()
			plan.clear()
			plan_i = 0

			if deaths > 24:
				finish_reason = "死亡次数超限（>24）"
				break

			for i in range(28):
				await get_tree().physics_frame

			# 重新加载关卡（保留 GameManager.has_checkpoint / run_checkpoint，与 respawn_at_checkpoint 一致）
			var saved_cp := GameManager.has_checkpoint
			var saved_cp_pos: Vector2 = GameManager.run_checkpoint
			root.queue_free()
			await get_tree().process_frame
			await get_tree().physics_frame
			root = await _load_level_instance(idx)

			# 校验检查点重生安全性：出生点不应嵌墙或立刻压危险块
			var np = root.player
			if saved_cp and np.global_position.distance_to(saved_cp_pos) > 40.0:
				finish_reason = "检查点重生位置偏移异常"
			planner.setup_from_level(root.level_data, root)
			sim_clock = 0.0
			need_replan = true
			stuck_frames = 0
			since_respawn = 0
			gem_plan_budget = 0
			# 重试前随机停顿或后退数帧改变遭遇危险块相位，打破确定性死循环
			var delay_n := rng.randi_range(8, 55)
			for dd in range(delay_n):
				if dd < delay_n / 2:
					Input.action_press("move_left" if root.player.global_position.x > 80.0 else "move_right")
					Input.action_release("move_right" if root.player.global_position.x > 80.0 else "move_left")
				else:
					_release_input()
				await get_tree().physics_frame
				sim_clock += 1.0 / 60.0
				cur_sim_clock = sim_clock
				sim_frames += 1
			_release_input()
			if finish_reason != "":
				break
			continue

		# 触发重规划条件
		if plan_i >= mini(plan.size(), chunk_limit) or need_replan or stuck_frames > 45:
			plan = _compute_plan(planner, search, root, p)
			plan_i = 0
			chunk_limit = 24
			need_replan = false
			stuck_frames = 0
			if plan.is_empty():
				failed_plans += 1
			else:
				failed_plans = maxi(0, failed_plans - 1)
			if failed_plans > 60 and sim_frames > 1800:
				finish_reason = "规划器多次找不到路径（疑似卡死/不可达）"
				break

		var code := 0
		if plan_i < plan.size():
			code = int(plan[plan_i])
		plan_i += 1

		# 应用按键（保持按住状态以便 jump_fresh 边沿正确触发）
		if (code & 1) != 0:
			Input.action_press("move_left")
			Input.action_release("move_right")
		elif (code & 2) != 0:
			Input.action_press("move_right")
			Input.action_release("move_left")
		else:
			Input.action_release("move_left")
			Input.action_release("move_right")

		if idx == trace_idx and sim_frames % 5 == 0:
			_tl.append("f%d x=%.0f y=%.0f vx=%.0f vy=%.0f fl=%d pi=%d/%d code=%d" % [sim_frames, p.global_position.x, p.global_position.y, p.velocity.x, p.velocity.y, 1 if p.is_on_floor() else 0, plan_i, plan.size(), code])
		if (code & 8) != 0:
			Input.action_release("jump")
			Input.action_press("jump")
		elif (code & 4) != 0:
			Input.action_press("jump")
		else:
			Input.action_release("jump")

	if bool(root.level_finished):
		finish_reason = ""
	var elapsed_live: float = GameManager.run_elapsed
	var result_panel_ok: bool = root.result_panel != null and bool(root.result_panel.visible)
	if bool(root.level_finished) and not result_panel_ok:
		finish_reason = "到达终点但结算面板未弹出"

	var did_finish := bool(root.level_finished)
	# 清理场景与临时状态
	_release_input()
	root.queue_free()
	await get_tree().process_frame
	await get_tree().physics_frame
	GameManager.set_paused(false)
	GameManager.has_checkpoint = false
	GameManager.run_elapsed = 0.0
	GameManager.run_deaths = 0

	# 把主要死亡点转成数组（按次数排序前 3）
	var dlist: Array = []
	for k in death_spots.keys():
		dlist.append([int(death_spots[k]), str(k)])
	dlist.sort_custom(func(a, b): return int(a[0]) > int(b[0]))
	if dlist.size() > 4:
		dlist.resize(4)

	return {
		"index": idx,
		"id": str(Catalog.LEVELS[idx]["id"]) + ("(M)" if mirror_mode else ""),
		"name": str(Catalog.LEVELS[idx]["name"]),
		"finished": did_finish,
		"sim_time": elapsed_live,
		"deaths": deaths,
		"max_gems": max_gems,
		"total_gems": 3,
		"teleports": teleports,
		"saw_switch": saw_switch,
		"fail_reason": finish_reason if finish_reason != "" else ("" if did_finish else "超最大模拟时长/未完成"),
		"top_deaths": dlist,
		"wall_sec": float(Time.get_ticks_msec() - wall_start) / 1000.0,
	}


func _death_cause(planner, pos: Vector2) -> String:
	if pos.y > planner.world_h + 50.0:
		return "坠落深渊"
	for r in planner.hazards:
		if Rect2(r.position - Vector2(16, 16), r.size + Vector2(32, 32)).has_point(pos):
			return "尖刺"
	for s in planner.saws:
		if Vector2(s["p0"]).distance_to(pos) < 200.0:
			return "齿轮"
	for r in planner.gate_rects:
		pass
	return "危险块/锯或坠落"


func _compute_plan(planner, search, root, p) -> Array:
	# 起点状态与真实玩家同步
	var s = planner.S.new()
	s.x = p.global_position.x
	s.y = p.global_position.y
	s.vx = p.velocity.x
	s.vy = p.velocity.y
	s.on_floor = p.is_on_floor()
	s.coyote = p.coyote_timer
	s.spring_launched = p.spring_launched
	s.on_ice = p._on_ice
	s.pcd = p.portal_cooldown
	s.jbuf = p.jump_buffer_timer
	s.t = cur_sim_clock
	# 闸门已真实打开时同步给规划器，避免后续寻路仍按关门状态空搜
	s.gates = 1 if (planner.gate_rects.size() > 0 and _gates_open_live(root)) else 0

	# 1) 优先收集未收集的宝石（限制尝试预算，避免绕路太久）
	if int(root.collected_count) < 3 and GameManager.run_deaths == 0:
		var gems: Array = _uncollected_gem_rects(root)
		gems.sort_custom(func(a, b): return (a.get_center() as Vector2).distance_squared_to(p.global_position) < (b.get_center() as Vector2).distance_squared_to(p.global_position))
		for gi in range(mini(gems.size(), 2)):
			var gp: Array = search.find_path(planner, s, "gem", gems[gi], 220, rng.randf_range(2.2, 3.6))
			if not gp.is_empty():
				return gp

	# 2) 若本关有闸门且尚未打开，先尝试踩开关
	if planner.gate_rects.size() > 0 and planner.switch_rects.size() > 0 and not _gates_open_live(root):
		var sp: Array = search.find_path(planner, s, "switch", Rect2(), 420, rng.randf_range(2.4, 3.6))
		if not sp.is_empty():
			return sp

	# 3) 直奔终点
	var goal_plan: Array = search.find_path(planner, s, "goal", Rect2(), 520, rng.randf_range(2.2, 3.8))
	if not goal_plan.is_empty():
		return goal_plan

	# 4) 兜底：朝终点方向走并小跳
	var dir := 1 if planner.goal_pos.x > p.global_position.x else -1
	return [dir_code(dir, false, false), dir_code(dir, false, false), dir_code(dir, true, true), dir_code(dir, true, false)]


func dir_code(dir: int, jh: bool, jf: bool) -> int:
	return (1 if dir < 0 else (2 if dir > 0 else 0)) | (4 if jh else 0) | (8 if jf else 0)


func _uncollected_gem_rects(root) -> Array:
	var out: Array = []
	for n in root.get_node("Entities").get_children():
		var s = n.get_script()
		if s != null and str(s.resource_path).ends_with("Collectible.gd"):
			if not bool(n.get("_collected")) and n.is_inside_tree():
				var c: Vector2 = n.global_position
				out.append(Rect2(c.x - 14.0, c.y - 14.0, 28.0, 28.0))
	return out
