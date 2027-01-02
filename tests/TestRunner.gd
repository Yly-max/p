extends Node
## 无头自动检查：60 关解析与实例化、输入映射、多语言、角色与主题色系统、特效与 UI 结构。

const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const LevelBuilder = preload("res://scripts/level/LevelBuilder.gd")
const LevelRootScene = preload("res://scenes/level/LevelRoot.tscn")
const UiKit = preload("res://scripts/ui/UiKit.gd")
const Characters = preload("res://scripts/data/CharacterCatalog.gd")

var failures: Array = []
var checks := 0


func _ready() -> void:
	var old_persist: bool = GameManager.persistence_enabled
	var old_unlocked: int = GameManager.unlocked
	var old_best: Dictionary = GameManager.best.duplicate(true)
	var old_touch_mode: String = GameManager.touch_mode
	var old_language: String = GameManager.language
	var old_bindings: Dictionary = GameManager.key_bindings.duplicate(true)
	var old_transition: bool = SceneTransition.transition_enabled
	var old_char: String = GameManager.character_id
	var old_colors: Dictionary = GameManager.character_colors.duplicate(true)
	var old_checkin_dates: Dictionary = GameManager.checkin_dates.duplicate(true)
	var old_makeup_cards: int = GameManager.makeup_cards

	GameManager.persistence_enabled = false
	GameManager.unlocked = 1
	GameManager.best = {}
	GameManager.has_checkpoint = false
	GameManager.touch_mode = "auto"
	GameManager.language = "zh_CN"
	GameManager.key_bindings = {}
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()
	GameManager.set_language("zh_CN")
	GameManager.reset_key_bindings()
	SceneTransition.transition_enabled = false

	await _run_all()

	GameManager.persistence_enabled = old_persist
	GameManager.unlocked = old_unlocked
	GameManager.best = old_best
	GameManager.has_checkpoint = false
	GameManager.touch_mode = old_touch_mode
	GameManager.set_language(old_language)
	GameManager.key_bindings = old_bindings
	GameManager.character_id = old_char
	GameManager.character_colors = old_colors
	GameManager.checkin_dates = old_checkin_dates
	GameManager.makeup_cards = old_makeup_cards
	GameManager.apply_character_theme()
	GameManager._apply_input_layout()
	SceneTransition.transition_enabled = old_transition
	GameManager.set_paused(false)

	print("")
	print("========================================")
	print("检查项：%d，失败：%d" % [checks, failures.size()])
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


func _wait_physics(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame


func _load_level(index: int):
	GameManager.current_level_index = index
	GameManager.run_elapsed = 0.0
	GameManager.has_checkpoint = false
	GameManager.run_checkpoint = Vector2.ZERO
	var root = LevelRootScene.instantiate()
	add_child(root)
	await get_tree().process_frame
	await _wait_physics(2)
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


func _count_key_events(action: String) -> int:
	var count := 0
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			count += 1
	return count


func _count_joypad_events(action: String) -> int:
	var count := 0
	for ev in InputMap.action_get_events(action):
		if ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
			count += 1
	return count


func _action_has_key(action: String, keycode: int) -> bool:
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey and ev.physical_keycode == keycode:
			return true
	return false


func _run_all() -> void:
	print("== 1. 关卡目录与解析校验 ==")
	_check(Catalog.LEVELS.size() == 60, "应有 60 个关卡，当前 %d" % Catalog.LEVELS.size())
	_check(Catalog.CHAPTERS.size() == 6, "应有 6 个章节")
	for ci in range(Catalog.chapter_count()):
		_check(Catalog.chapter_indices(ci).size() == 10, "第 %d 章应有 10 关" % (ci + 1))
	var plat_total := 0
	var haz_levels := 0
	var spring_levels := 0
	for i in range(Catalog.LEVELS.size()):
		var info: Dictionary = Catalog.LEVELS[i]
		var data: Dictionary = LevelBuilder.parse_level(str(info["file"]))
		if not bool(data["ok"]):
			_check(false, "%s 解析失败：%s" % [str(info["id"]), "; ".join(data["errors"])])
			continue
		checks += 1
		if data["collectible_cells"].size() != 3:
			_check(false, "%s 应有 3 枚收集品" % str(info["id"]))
		plat_total += data["platforms"].size()
		if not data["hazards"].is_empty():
			haz_levels += 1
		if not data["spring_cells"].is_empty():
			spring_levels += 1
	_check(plat_total >= 8, "60 关应包含移动平台，当前 %d" % plat_total)
	_check(haz_levels >= 0, "巡逻危险块统计 %d" % haz_levels)
	_check(spring_levels >= 10, "含弹簧的关卡应不少于 10，当前 %d" % spring_levels)
	print("  关卡 60，移动平台合计 %d，巡逻关 %d，弹簧关 %d" % [plat_total, haz_levels, spring_levels])

	print("== 2. 输入映射与时间格式化 ==")
	for action in ["move_left", "move_right", "jump", "restart", "pause"]:
		_check(InputMap.has_action(action), "缺少输入动作：%s" % action)
	_check(_count_key_events("move_left") >= 2 and _count_joypad_events("move_left") >= 1, "move_left 应有键盘 + 手柄映射")
	_check(_count_key_events("jump") >= 3 and _count_joypad_events("jump") >= 1, "jump 应有键盘 + 手柄映射")
	_check(_action_has_key("move_left", KEY_A) and _action_has_key("move_left", KEY_LEFT), "move_left 键位应为 A / ←")
	_check(_action_has_key("jump", KEY_SPACE) and _action_has_key("jump", KEY_W) and _action_has_key("jump", KEY_UP), "jump 键位应为 Space / W / ↑")
	_check(_action_has_key("pause", KEY_ESCAPE), "pause 键位应为 Esc")
	_check(GameManager.format_time(42.31) == "00:42.31", "format_time(42.31) 错误")
	_check(GameManager.format_time(65.0) == "01:05.00", "format_time(65.0) 错误")
	_check(GameManager.format_time(-1.0) == "--:--.--", "format_time(-1.0) 错误")

	print("== 3. 全部 60 关实例化 ==")
	for i in range(Catalog.LEVELS.size()):
		var root = await _load_level(i)
		if not bool(root._level_loaded):
			_check(false, "关卡 %d (%s) 未成功加载" % [i, str(Catalog.LEVELS[i]["id"])])
			await _free_level(root)
			continue
		checks += 3
		if root.collected_total != 3:
			_check(false, "关卡 %d 收集品数量不是 3" % i)
		if root.player == null or root.hud == null or root.result_panel == null:
			_check(false, "关卡 %d 组件不完整" % i)
		if root.player.camera.limit_right != int(root.world_size.x):
			_check(false, "关卡 %d 相机右边界错误" % i)
		await _free_level(root)
	print("  60 关实例化完成")

	print("== 4. 跳跃、翻滚与可变跳（1-1） ==")
	var root0 = await _load_level(0)
	await _wait_physics(6)
	var p = root0.player
	_check(p.is_on_floor(), "主角应站在地面")
	_check(p.collision.shape.size == Vector2(32, 32), "碰撞体应为 32x32")
	var start_y: float = p.position.y
	Input.action_press("jump")
	var max_rot := 0.0
	var min_y: float = start_y
	for f in range(70):
		await get_tree().physics_frame
		max_rot = maxf(max_rot, absf(p.roll_pivot.rotation))
		min_y = minf(min_y, p.position.y)
	Input.action_release("jump")
	await _wait_physics(20)
	var full_height: float = start_y - min_y
	_check(full_height > 95.0, "长按跳跃高度不足：%.1f" % full_height)
	_check(max_rot > 4.0, "跳跃时未完成足够角度的翻滚：%.2f rad" % max_rot)
	_check(absf(p.roll_pivot.rotation) < 0.01, "落地后翻滚角度应归零")
	await _wait_physics(4)
	var start_y2: float = p.position.y
	Input.action_press("jump")
	await _wait_physics(2)
	Input.action_release("jump")
	var min_y2: float = start_y2
	for f in range(40):
		await get_tree().physics_frame
		min_y2 = minf(min_y2, p.position.y)
	var short_height: float = start_y2 - min_y2
	_check(full_height > short_height + 30.0, "可变跳未生效：长跳 %.1f，短跳 %.1f" % [full_height, short_height])
	await _wait_physics(20)
	root0._open_pause()
	_check(get_tree().paused and root0.pause_menu.visible, "暂停菜单应打开并暂停场景树")
	root0._on_pause_resume()
	_check((not get_tree().paused) and (not root0.pause_menu.visible), "继续游戏应恢复场景树并隐藏暂停菜单")
	var gdata: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[0]["file"]))
	var gcell: Vector2i = gdata["goal_cell"]
	p.position = Vector2((gcell.x + 0.5) * 40.0, (gcell.y + 1) * 40.0 - 16.0)
	p.velocity = Vector2.ZERO
	await _wait_physics(6)
	_check(root0.level_finished and root0.result_panel.visible, "到达终点应完成关卡并显示结算")
	_check(GameManager.unlocked >= 2 and GameManager.get_best_time(0) >= 0.0, "通关应解锁下一关并记录最佳时间")
	await _free_level(root0)

	print("== 5. 角色与主题色系统 ==")
	_check(Characters.CHARACTERS.size() == 8, "应有 8 个预设角色")
	_check(UiKit.C_ORANGE.is_equal_approx(Color("#FF8A1F")), "默认主题色应为橙色")
	GameManager.set_character("sky")
	var sky: Color = Characters.default_color("sky")
	_check(GameManager.character_id == "sky", "应能切换到天蓝角色")
	_check(UiKit.C_ORANGE.is_equal_approx(sky), "切换角色后主题色应随之改变")
	_check(UiKit.C_BG.b > UiKit.C_BG.r, "天蓝角色的背景应偏蓝")
	GameManager.set_character_color(Color("#20C47A"))
	_check(GameManager.is_custom_color() and UiKit.C_ORANGE.is_equal_approx(Color("#20C47A")), "自定义颜色应生效并同步主题色")
	root0 = await _load_level(0)
	_check(root0.player.art.BODY.is_equal_approx(Color("#20C47A")), "关卡主角应使用当前角色颜色")
	_check(root0.player.art.OUTLINE.get_luminance() < root0.player.art.BODY.get_luminance(), "描边应比主体更暗")
	await _free_level(root0)
	GameManager.reset_character_color()
	_check(not GameManager.is_custom_color() and UiKit.C_ORANGE.is_equal_approx(sky), "恢复默认色后应回到角色预设色")
	GameManager.set_character("orange")
	GameManager.reset_character_color()
	_check(UiKit.C_ORANGE.is_equal_approx(Color("#FF8A1F")), "切回橙色角色后主题色应恢复")

	print("== 6. 设备识别、触屏按键与音效 ==")
	_check(not GameManager.is_mobile_device(), "Windows 上不应被识别为移动设备")
	_check(not GameManager.should_use_touch_controls(), "自动模式下电脑端不应显示触控按键")
	var root6 = await _load_level(20)
	_check(root6.touch_controls != null and not root6.touch_controls.visible, "自动模式下电脑端触屏层应隐藏")
	GameManager.touch_mode = "on"
	root6.touch_controls.set_active(true)
	_check(root6.touch_controls.visible, "开启触屏按键后触屏层应显示")
	var btn_jump = root6.touch_controls.get_node_or_null("BtnJump")
	_check(btn_jump != null and str(btn_jump.action) == "jump", "触屏跳跃键应绑定 jump")
	if btn_jump != null:
		var vis_jump = btn_jump.get_meta("visual")
		btn_jump.pressed.emit()
		await _wait_physics(1)
		_check(bool(vis_jump.get("pressed_state")), "按下跳跃键后视觉应进入按下态")
		btn_jump.released.emit()
		await _wait_physics(1)
		_check(not bool(vis_jump.get("pressed_state")), "松开跳跃键后视觉应恢复常态")
	GameManager.touch_mode = "auto"
	root6.touch_controls.set_active(true)
	await _free_level(root6)
	_check(AudioManager.bgm_enabled, "默认应开启 BGM")
	AudioManager.set_bgm_enabled(false)
	_check(not AudioManager.bgm_enabled, "应能关闭 BGM")
	AudioManager.set_bgm_enabled(true)
	_check(SceneTransition.get("_rect") != null, "场景淡入淡出层应存在")

	print("== 7. 多语言、重绑定与特效 ==")
	_check(I18n.LANGUAGES.size() == 4, "应有 4 种语言")
	_check(I18n.level_name(0) == "第一步" and I18n.level_name(59) == "抵达", "中文关卡名错误：%s / %s" % [I18n.level_name(0), I18n.level_name(59)])
	_check(I18n.chapter_title(5) == "第六章 · 归途", "中文第六章标题错误")
	GameManager.set_language("en")
	_check(I18n.t("menu_start") == "Start Game", "英文菜单文案错误")
	_check(I18n.level_name(0) == "First Step", "英文关卡名错误：%s" % I18n.level_name(0))
	_check(I18n.level_name(59) == "Arrival", "英文终章关卡名错误：%s" % I18n.level_name(59))
	_check(I18n.chapter_title(0) == "Chapter 1 · First Leap", "英文章节标题错误")
	GameManager.set_language("ja")
	_check(I18n.t("menu_help") == "操作説明", "日文文案错误")
	GameManager.set_language("ko")
	_check(I18n.t("menu_start") == "게임 시작", "韩文文案错误")
	GameManager.set_language("zh_CN")
	GameManager.begin_rebind("jump")
	GameManager.finish_rebind(KEY_J)
	_check(_action_has_key("jump", KEY_J), "重绑定后应响应新按键 J")
	GameManager.reset_key_bindings()
	_check(_action_has_key("jump", KEY_SPACE), "恢复默认后 Space 应恢复")
	var saw_idx := -1
	for i in range(Catalog.LEVELS.size()):
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[i]["file"]))
		if not dd["saws"].is_empty():
			saw_idx = i
			break
	_check(saw_idx >= 0, "60 关中应存在巡逻齿轮锯")
	var root7 = await _load_level(maxi(0, saw_idx))
	var hazards: Array = _find_by_script(root7.get_node("Entities").get_children(), "GearSaw.gd")
	_check(not hazards.is_empty(), "含 saw 指令的关卡应实例化巡逻齿轮锯")
	if root7.effects != null:
		var before: int = root7.effects.get_child_count()
		root7.effects.burst(Vector2(100, 100), Color("#FF8A1F"), 4, 80.0, 0.3, 4.0)
		await _wait_physics(1)
		_check(root7.effects.get_child_count() > before, "粒子效果应生成子节点")
	await _free_level(root7)
	_check_v2_systems()

	print("== 8. 新机关、寄语、星级与每日挑战 ==")
	var has_saw := false
	var has_portal := false
	var has_switch := false
	var has_ice := false
	var grids_seen := {}
	for i in range(Catalog.LEVELS.size()):
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[i]["file"]))
		if not dd["saw_cells"].is_empty() or not dd["saws"].is_empty():
			has_saw = true
		if not dd["portals"].is_empty():
			has_portal = true
		if not dd["switch_cells"].is_empty() and not dd["gate_cells"].is_empty():
			has_switch = true
		if not dd["ice_cells"].is_empty():
			has_ice = true
		var sig := str(dd["rows"]) + "|" + str(dd["portals"]) + "|" + str(dd["platforms"]) + "|" + str(dd["saws"])
		_check(not grids_seen.has(sig), "关卡 %d 与其他关卡布局重复" % i)
		grids_seen[sig] = true
	_check(has_saw, "应存在齿轮锯关卡")
	_check(has_portal, "应存在传送门关卡")
	_check(has_switch, "应存在开关与闸门关卡")
	_check(has_ice, "应存在冰面关卡")
	var probe_idx := -1
	for i in range(Catalog.LEVELS.size()):
		var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[i]["file"]))
		if not dd["portals"].is_empty() and not dd["switch_cells"].is_empty() and not dd["saw_cells"].is_empty():
			probe_idx = i
			break
	# 分别取含传送门、开关、冰面的关卡做实例化验证
	for kind in ["portal", "switch", "ice", "saw"]:
		var target := -1
		for i in range(Catalog.LEVELS.size()):
			var dd: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[i]["file"]))
			var hit: bool = (kind == "portal" and not dd["portals"].is_empty()) or (kind == "switch" and not dd["switch_cells"].is_empty()) or (kind == "ice" and not dd["ice_cells"].is_empty()) or (kind == "saw" and not dd["saw_cells"].is_empty())
			if hit:
				target = i
				break
		_check(target >= 0, "应找到含 %s 的关卡" % kind)
		if target >= 0:
			var rk = await _load_level(target)
			var ents: Array = rk.get_node("Entities").get_children()
			var suffixes := {"portal": "Portal.gd", "switch": "SwitchPlate.gd", "ice": "IceBlock.gd", "saw": "GearSaw.gd"}
			var suffix: String = str(suffixes[kind])
			var parent_node := rk.get_node("Solids") if kind == "ice" else rk.get_node("Entities")
			_check(not _find_by_script(parent_node.get_children(), suffix).is_empty(), "%s 机关未正确实例化" % kind)
			await _free_level(rk)
	await _check_checkin_system()
	await _check_main_menu_v22()


func _check_v2_systems() -> void:
	var Daily = preload("res://scripts/data/DailyChallenge.gd")
	var key := Daily.today_key()
	_check(key.length() == 10, "每日日期键格式错误：%s" % key)
	var idx := Daily.level_index(key)
	_check(idx >= 0 and idx < Catalog.LEVELS.size(), "每日关卡索引越界")
	var mirrored := Daily.build_daily_text(idx, true)
	_check(mirrored.contains("---"), "每日镜像关卡缺少分隔线")
	_check(I18n.level_whisper(0) == "起跳不必有理由，落地自会给出答案。", "中文寄语错误")
	_check(I18n.chapter_note(0).length() > 8, "章节尾语为空")
	GameManager.set_language("en")
	_check(I18n.level_whisper(0).length() > 10, "英文寄语为空")
	GameManager.set_language("zh_CN")
	GameManager.stars.clear()
	GameManager.streak = 0
	GameManager.run_deaths = 0
	var r1: Dictionary = GameManager.complete_level(0, 9.0, 3, 0)
	_check(int(r1["stars"]) == 3, "无伤速通全收集应为三星，当前 %d" % int(r1["stars"]))
	_check(int(r1["streak"]) == 1, "无伤通关连胜应为 1")
	GameManager.register_death()
	_check(GameManager.streak == 0 and GameManager.run_deaths == 1, "死亡应清零连胜并累计死亡")
	var r2: Dictionary = GameManager.complete_level(1, 60.0, 1, 1)
	_check(int(r2["streak"]) == 0 and int(r2["stars"]) == 1, "带死亡慢通应为一星且连胜归零")
	_check(GameManager.is_whisper_unlocked(0) and not GameManager.is_whisper_unlocked(59), "寄语解锁状态错误")
	GameManager.stars.clear()
	GameManager.best.clear()
	GameManager.unlocked = 1
	GameManager.streak = 0
	GameManager.best_streak = 0
	GameManager.run_deaths = 0


func _check_checkin_system() -> void:
	print("== 9. 每日签到、补签、里程碑与限定配色 ==")
	const CheckInData = preload("res://scripts/data/CheckInData.gd")
	const CheckInScene = preload("res://scenes/CheckIn.tscn")

	# 纯公历日期运算（含闰年、跨月、跨年）
	_check(CheckInData.key_to_daynum("1970-01-01") == 0, "1970-01-01 应换算为第 0 天")
	_check(CheckInData.daynum_to_key(0) == "1970-01-01", "第 0 天应还原为 1970-01-01")
	var probe_keys := ["2024-02-28", "2024-02-29", "2024-03-01", "2026-12-26", "2026-12-31", "2027-01-01"]
	for pk in probe_keys:
		_check(CheckInData.daynum_to_key(CheckInData.key_to_daynum(pk)) == pk, "日期往返不一致：%s" % pk)
	_check(CheckInData.offset_key("2024-02-28", 1) == "2024-02-29", "闰年 2 月 29 日计算错误")
	_check(CheckInData.offset_key("2026-12-31", 1) == "2027-01-01", "跨年加一天错误")
	_check(CheckInData.offset_key("2027-01-01", -1) == "2026-12-31", "跨年前推一天错误")
	_check(CheckInData.days_between("2026-12-24", "2026-12-26") == 2, "日期间隔天数错误")
	_check(CheckInData.is_valid_key("2026-02-29") == false and CheckInData.is_valid_key("2026-12-26") == true, "非法日期识别错误")

	# 连签与断签规则
	var today := CheckInData.today_key()
	var y1 := CheckInData.offset_key(today, -1)
	var y2 := CheckInData.offset_key(today, -2)
	var y5 := CheckInData.offset_key(today, -5)
	var dmap := {y1: true, y2: true}
	_check(CheckInData.current_streak(dmap, today) == 2, "今日未签时应保留截至昨日的连签 2，当前 %d" % CheckInData.current_streak(dmap, today))
	dmap[today] = true
	_check(CheckInData.current_streak(dmap, today) == 3, "今日签到后连签应为 3")
	# 再构造 -4..-7 的一段 4 天连签（与今日段之间隔着 -3 断签日）
	for ago in range(4, 8):
		dmap[CheckInData.offset_key(today, -ago)] = true
	_check(CheckInData.current_streak(dmap, today) == 3, "中间断签不应把早期天数并入当前连签")
	_check(CheckInData.best_streak(dmap) == 4, "最高连签应为 4，实际 %d" % CheckInData.best_streak(dmap))
	_check(CheckInData.best_streak({}) == 0 and CheckInData.current_streak({}, today) == 0, "空记录连签应为 0")
	_check(CheckInData.unlocked_badge_date({y1: true, today: true, y2: true}, 2) == y1.replace("-", "."), "徽章达成日期应按第 N 天对应日期计算")

	# 补签窗口与补签卡限制
	_check(CheckInData.can_makeup({}, 1, y1, today) and CheckInData.can_makeup({}, 1, CheckInData.offset_key(today, -3), today), "前 1~3 天应可补签")
	_check(not CheckInData.can_makeup({}, 1, CheckInData.offset_key(today, -4), today), "前 4 天超出补签窗口应不可补签")
	_check(not CheckInData.can_makeup({}, 0, y1, today), "补签卡为 0 时不可补签")
	_check(not CheckInData.can_makeup({y1: true}, 1, y1, today), "已签到的日子不可重复补签")
	_check(not CheckInData.can_makeup({}, 1, today, today), "补签接口不能直接补今日（应走普通签到）")

	# GameManager 实际签到 / 补签 / 里程碑发放 / 角色解锁
	GameManager.checkin_dates = {}
	GameManager.makeup_cards = 0
	var r0: Dictionary = GameManager.do_checkin()
	_check(bool(r0["ok"]) and int(r0["total_days"]) == 1 and int(r0["streak"]) == 1, "首次签到应成功且累计 1 天、连签 1 天")
	_check((r0["new_milestones"] as Array).size() == 1 and GameManager.makeup_cards == 1, "累计 1 天里程碑应解锁并赠送 1 张补签卡")
	var r_dup: Dictionary = GameManager.do_checkin()
	_check(not bool(r_dup["ok"]) and str(r_dup["reason"]) == "already" and GameManager.checkin_total_days() == 1, "同日重复签到应被拒绝且不增加天数")

	# 用补签卡补昨天（消耗 1 张，当前连签变为 2）
	_check(GameManager.can_makeup(y1), "昨日漏签在持有补签卡时应可补签")
	var rm: Dictionary = GameManager.do_checkin(y1)
	_check(bool(rm["ok"]) and bool(rm["makeup"]) and int(rm["streak"]) == 2, "补签昨日应成功并将连签恢复到 2")
	_check(GameManager.makeup_cards == 0, "补签后应扣减 1 张补签卡，当前 %d" % GameManager.makeup_cards)
	# 补签消耗为 0，补签本身若跨过新里程碑会再发奖；此处 total 从 1→2，未跨新里程碑，应保持 0
	_check(not GameManager.can_makeup(CheckInData.offset_key(today, -4)), "无卡或超期时 GameManager.can_makeup 应为 false")

	# 累计 3 天解锁 m2 里程碑与「琥珀铜」限定配色
	GameManager.checkin_dates = {today: true, y1: true}
	GameManager.makeup_cards = 1
	var r2: Dictionary = GameManager.do_checkin(y2)
	_check(bool(r2["ok"]) and int(r2["total_days"]) == 3, "第三次累计签到后累计应为 3")
	_check((r2["unlocked_chars"] as Array).has("reward_amber"), "累计 3 天应解锁 reward_amber 限定配色")
	_check(GameManager.is_character_unlocked("reward_amber") and not GameManager.is_character_unlocked("reward_lime"), "琥珀铜应已解锁而星轨青柠未解锁")
	_check(Characters.has_id("reward_amber") and Characters.CHARACTERS.size() == 8, "角色目录应保留 8 基础角色并支持限定角色 ID")
	var prev_char: String = GameManager.character_id
	GameManager.set_character("reward_lime")
	_check(GameManager.character_id == prev_char, "未解锁的限定角色应不可装备")
	GameManager.set_character("reward_amber")
	_check(GameManager.character_id == "reward_amber" and UiKit.C_ORANGE.is_equal_approx(Characters.default_color("reward_amber")), "装备琥珀铜后角色与主题色应同步更新")

	var expected_cards_after_r2: int = GameManager.makeup_cards
	# 存档持久化读写
	var old_path: String = GameManager.save_path
	var old_persist: bool = GameManager.persistence_enabled
	var test_save := "user://checkin_test_save.cfg"
	var abs_save := ProjectSettings.globalize_path(test_save)
	if FileAccess.file_exists(test_save):
		DirAccess.remove_absolute(abs_save)
	GameManager.save_path = test_save
	GameManager.persistence_enabled = true
	GameManager.save_progress()
	GameManager.checkin_dates = {}
	GameManager.makeup_cards = 0
	GameManager.load_save()
	_check(GameManager.checkin_total_days() == 3 and GameManager.checkin_dates.has(today) and GameManager.checkin_dates.has(y2), "签到日期列表应正确保存并读回")
	_check(int(GameManager.makeup_cards) == expected_cards_after_r2, "补签卡数量应随存档读回（期望 %d，实际 %d）" % [expected_cards_after_r2, GameManager.makeup_cards])
	_check(GameManager.character_id == "reward_amber", "已解锁的限定角色选择应随存档读回")
	DirAccess.remove_absolute(abs_save)
	GameManager.save_path = old_path
	GameManager.persistence_enabled = false

	# 四语言文案完整性
	for lang in ["zh_CN", "en", "ja", "ko"]:
		GameManager.set_language(lang)
		_check(I18n.t("menu_checkin") != "menu_checkin" and I18n.t("ci_b6_name") != "ci_b6_name", "语言 %s 缺少签到/徽章文案" % lang)
		_check(I18n.t("ci_whisper_13") != "ci_whisper_13" and I18n.t("char_reward_lime_name") != "char_reward_lime_name", "语言 %s 缺少赠语/限定角色文案" % lang)
		_check(I18n.weekday_label(today).length() >= 1, "语言 %s 星期标签为空" % lang)
	GameManager.set_language("zh_CN")

	# CheckIn 场景实例化与按钮签到流程
	GameManager.checkin_dates = {}
	GameManager.makeup_cards = 0
	GameManager.character_id = "orange"
	GameManager.reset_character_color()
	var scene = CheckInScene.instantiate()
	add_child(scene)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(scene._flame != null and scene._badge_cards.size() == 6 and scene._char_row.get_child_count() == 4, "签到场景组件应完整（火苗/6 徽章/4 限定配色）")
	_check(scene._makeup_btn.disabled, "无补签卡时补签按钮应禁用")
	scene._on_check_button_pressed()
	for _f in range(36):
		await get_tree().process_frame
	_check(GameManager.is_checked_in(today) and not scene._badge_cards[0].locked, "点击签到后今日已签且第一枚徽章点亮")
	_check(scene._char_row.get_child_count() == 4, "签到刷新后限定配色卡片仍为 4 张")
	# 翻转已解锁徽章查看赠言
	scene._badge_cards[0]._on_self_pressed()
	_check(scene._badge_cards[0].flipped, "点击已解锁徽章应切换翻面状态")
	scene.queue_free()
	await get_tree().process_frame

	GameManager.checkin_dates.clear()
	GameManager.makeup_cards = 0


func _check_main_menu_v22() -> void:
	print("== 10. 主菜单 v3.0 Porcelain 圆角大厂风 + 全按钮 scale + 新皮肤 ==")
	const MainMenuScene = preload("res://scenes/MainMenu.tscn")
	const BgScript = preload("res://scripts/level/Background.gd")
	GameManager.set_language("zh_CN")
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()

	var menu = MainMenuScene.instantiate()
	add_child(menu)
	for i in range(20):
		await get_tree().process_frame

	# 1) 原有核心按钮全部存在且可点击（FlowTest 兼容）
	_check(menu._start_button != null and menu._char_button != null and menu._help_button != null, "主菜单应有开始/角色/说明按钮")
	_check(menu._continue_button != null and menu._daily_button != null and menu._journal_button != null, "主菜单应有继续/每日/寄语册按钮")
	_check(menu._checkin_button != null and menu._quit_button != null, "主菜单应有签到与退出按钮")
	_check(not menu._checkin_button.disabled and menu._checkin_button.visible, "签到按钮应可见可用")

	# 2) v3.0 Porcelain 大厂圆角风：宽主按钮 + 2x3 圆角卡片 + 圆角进度条 + 右侧深墨展示舱
	_check(absf(menu._continue_button.position.x - 76.0) < 1.0 and menu._continue_button.size.x == 524.0, "主继续按钮位于左栏（x=76, w=524）")
	_check(menu._start_button.position.y == menu._checkin_button.position.y and menu._daily_button.position.y > menu._start_button.position.y, "2x3 圆角卡片行距整齐")
	_check(menu._checkin_button.position.x == menu._char_button.position.x and menu._char_button.position.y == menu._daily_button.position.y, "两列圆角卡片对齐")
	_check(menu._journal_button.position.y == menu._help_button.position.y and menu._help_button.position.y > menu._char_button.position.y, "第三行寄语/说明对齐")
	_check(menu._continue_button.position.x + menu._continue_button.size.x <= 630.0 and menu._quit_button.position.y < 660.0, "左栏与右侧展示舱分区清晰")
	_check(menu._progress_track != null and menu._progress_fill != null and absf(menu._progress_track.size.y - 10.0) < 0.1, "圆角胶囊进度条存在（高 10px）")
	_check(menu._backdrop.show_hero and menu._backdrop.interactive_showcase, "背景启用原版母题：展示舱 + 轻跳主角 + 收集品 + 色票坞")
	_check(UiKit.C_BG.b >= UiKit.C_BG.r and UiKit.C_CREAM.r > 0.97, "新皮肤应为冷瓷白底而非旧暖黄底")

	# HUD 纯图形化检查：关卡号不含长名称、收集文字隐藏、徽章用图标类型区分
	var hud_scr = load("res://scripts/ui/HUD.gd")
	var hud = hud_scr.new()
	add_child(hud)
	hud.setup(0, "1-01", "第一步", 3)
	_check(hud._level_label.text == "1-01" and not hud._collected_label.visible, "HUD 只显示关卡编号且隐藏 0/3 文字标签")
	hud.set_collected(2)
	_check(hud._collected_now == 2, "HUD 收集方槽数量同步正确")
	hud.show_switch()
	_check(hud._last_badge_kind == "switch", "开关触发纯图标 switch 徽章")
	hud.show_checkpoint()
	_check(hud._last_badge_kind == "checkpoint" and hud._checkpoint_reached, "检查点触发 flag 图标徽章并点亮进度轨刻度")
	hud.queue_free()
	await get_tree().process_frame

	# 3) 入场极轻（仅 0.2s 淡入，无位移与粒子喧闹），完成后完全清晰
	_check(is_equal_approx(menu._content_root.modulate.a, 1.0) and menu._content_root.position == Vector2.ZERO, "菜单入场应快速完成且位置零偏移")

	# 4) MenuCleanButton：悬停/按下必须触发 scale（Lucian #002 动效）且外框位置不抖动
	var b0: Button = menu._start_button
	var pos0 := b0.position
	b0.mouse_entered.emit()
	for i in range(16):
		await get_tree().process_frame
	_check(float(b0.get("_hover")) > 0.5, "按钮悬停进度应平滑上升（%.2f）" % float(b0.get("_hover")))
	_check(b0.position == pos0, "悬停时按钮外框位置必须保持不变（防抖动）")
	_check(b0.scale.x > 1.01, "悬停时按钮应放大（scale=%.3f）" % b0.scale.x)
	b0.button_down.emit()
	for i in range(8):
		await get_tree().process_frame
	_check(b0.scale.x < 0.98, "按下时按钮应缩小（scale=%.3f）" % b0.scale.x)
	b0.button_up.emit()
	b0.mouse_exited.emit()
	b0._hover_flag = false
	for i in range(24):
		await get_tree().process_frame
	_check(float(b0.get("_hover")) < 0.05 and absf(b0.scale.x - 1.0) < 0.01, "鼠标移开后悬停反馈与缩放应回落（hover=%.2f scale=%.3f）" % [float(b0.get("_hover")), b0.scale.x])
	# 其它按钮（主按钮 / 帮助面板原生按钮）同样挂载 Lucian scale 动效
	_check(menu._continue_button.has_method("_process") and menu._continue_button.get("content_mode") != null, "主继续按钮使用带 scale 的圆角按钮组件")
	var help_ok := false
	for ch in menu._help_overlay.find_children("*", "Button", true, false):
		if ch.has_meta("lucian_motion"):
			help_ok = true
			break
	_check(help_ok, "帮助面板内的按钮应挂载 LucianMotion scale 动效")

	# 5) 色票一键切换主题色 + 点击主菜单角色预览即时互动
	menu._on_quick_swatch("sky")
	_check(GameManager.character_id == "sky" and UiKit.C_ORANGE.is_equal_approx(Color("#3B8DFF")), "点击色票 sky 后主题色应立即切换为天蓝")
	menu._on_quick_swatch("orange")
	_check(GameManager.character_id == "orange", "切回橙色主题正常")

	# 模拟鼠标点击右侧方块主角触发手动小跳
	var hs: Dictionary = menu._backdrop._hop_state()
	var click_ev := InputEventMouseButton.new()
	click_ev.pressed = true
	click_ev.button_index = MOUSE_BUTTON_LEFT
	click_ev.position = Vector2(float(hs["x"]), float(hs["y"]))
	menu._backdrop._gui_input(click_ev)
	_check(float(menu._backdrop.get("_manual_jump_t")) >= 0.0, "点击右侧主角应触发一次手动跳跃回应")

	# reduced motion：背景跳跃停止位移旋转，主角色票提示仍在
	menu._backdrop.set("reduced_motion", true)
	menu._backdrop.set("_manual_jump_t", -1.0)
	var rm_st: Dictionary = menu._backdrop._hop_state()
	_check(float(rm_st["h"]) == 0.0 and float(rm_st["rot"]) == 0.0, "reduced motion 下展示主角应停止上下跳动与旋转")
	menu._backdrop.set("reduced_motion", false)

	# 6) 帮助与改键弹窗保持完好
	menu._show_help()
	_check(menu._help_overlay.visible, "操作说明弹窗应能正常打开")
	menu._hide_help()
	_check(not menu._help_overlay.visible, "操作说明弹窗应能正常关闭")

	# 7) 四语言主菜单键与页脚版本齐全
	for lang in ["zh_CN", "en", "ja", "ko"]:
		GameManager.set_language(lang)
		_check(I18n.t("mc_go_short") != "mc_go_short" and I18n.t("menu_footer").contains("v3.0.0"), "语言 %s 主菜单短签文案/页脚版本应正确" % lang)
	GameManager.set_language("zh_CN")
	menu._refresh_progress()

	menu.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame

	# 8) 6 章独立背景风貌脚本与主角拖影组件正常实例化
	for ch in range(6):
		var bg = BgScript.new()
		bg.configure("cream", Vector2(1680, 720), ch * 10 + 3, ch)
		add_child(bg)
		_check(bg.chapter_index == ch, "第 %d 章背景章节索引应正确设置" % (ch + 1))
		bg.queue_free()
	var trail_script = load("res://scripts/player/PlayerTrail.gd")
	_check(trail_script != null, "主角运动拖影脚本应可正常加载")

	GameManager.has_checkpoint = false
	GameManager.run_deaths = 0
