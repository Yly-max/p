extends Node
## 完整流程验证：主菜单 → 角色选择 → 选关（6 章 60 关）→ 关卡 → 暂停/重开 → 结算 → 下一关 → 存档读写。

const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const LevelBuilder = preload("res://scripts/level/LevelBuilder.gd")
const Characters = preload("res://scripts/data/CharacterCatalog.gd")
const UiKit = preload("res://scripts/ui/UiKit.gd")

var failures: Array = []
var checks := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().process_frame
	var dummy := Node.new()
	dummy.name = "FlowDummy"
	get_tree().root.add_child(dummy)
	get_tree().current_scene = dummy

	GameManager.persistence_enabled = false
	GameManager.unlocked = 1
	GameManager.best = {}
	GameManager.has_checkpoint = false
	var old_touch_mode: String = GameManager.touch_mode
	var old_language: String = GameManager.language
	var old_transition: bool = SceneTransition.transition_enabled
	var old_char: String = GameManager.character_id
	var old_colors: Dictionary = GameManager.character_colors.duplicate(true)
	GameManager.touch_mode = "auto"
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()
	GameManager.language = "zh_CN"
	GameManager.set_language("zh_CN")
	SceneTransition.transition_enabled = false
	GameManager.set_paused(false)

	await _run_all()

	GameManager.set_paused(false)
	GameManager.has_checkpoint = false
	GameManager.touch_mode = old_touch_mode
	GameManager.set_language(old_language)
	GameManager.character_id = old_char
	GameManager.character_colors = old_colors
	GameManager.apply_character_theme()
	SceneTransition.transition_enabled = old_transition
	print("")
	print("========================================")
	print("流程检查：%d，失败：%d" % [checks, failures.size()])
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


func _wait_frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame


func _wait_physics(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame


func _wait_scene(expected_name: String, previous = null, max_frames: int = 90):
	for i in range(max_frames):
		await get_tree().process_frame
		var cs = get_tree().current_scene
		if cs != null and cs != previous and cs.name == expected_name:
			await _wait_physics(3)
			return cs
	return null


func _tap_action(action_name: String) -> void:
	var down := InputEventAction.new()
	down.action = action_name
	down.pressed = true
	Input.parse_input_event(down)
	var up := InputEventAction.new()
	up.action = action_name
	up.pressed = false
	Input.parse_input_event(up)
	await _wait_frames(3)


func _run_all() -> void:
	print("== 1. 主菜单 → 角色选择 → 选关 ==")
	GameManager.goto_menu()
	var menu = await _wait_scene("MainMenu")
	_check(menu != null, "应能进入主菜单")
	if menu == null:
		return
	_check(menu._start_button != null and menu._char_button != null and menu._help_button != null, "主菜单应有开始/角色/说明按钮")
	_check(menu._continue_button != null and menu._daily_button != null and menu._journal_button != null, "主菜单应有继续/每日/寄语册按钮")
	_check(menu._checkin_button != null, "主菜单应有每日签到按钮")
	menu._on_checkin_pressed()
	var ci = await _wait_scene("CheckIn", menu)
	_check(ci != null and ci._badge_cards.size() == 6, "每日签到按钮应进入签到界面")
	if ci != null:
		ci._on_back()
		menu = await _wait_scene("MainMenu", ci)
		_check(menu != null, "签到界面返回应回到主菜单")
		if menu == null:
			return
	menu._on_journal_pressed()
	var journal = await _wait_scene("WhisperJournal", menu)
	_check(journal != null, "寄语册按钮应进入寄语册界面")
	if journal != null:
		journal._on_back()
		menu = await _wait_scene("MainMenu", journal)
		_check(menu != null, "寄语册返回应回到主菜单")
		if menu == null:
			return
	menu._show_help()
	await _wait_frames(2)
	_check(menu._help_overlay.visible, "操作说明弹窗应打开")
	menu._hide_help()
	await _wait_frames(2)
	menu._on_char_pressed()
	var csel = await _wait_scene("CharacterSelect", menu)
	_check(csel != null, "角色按钮应进入角色选择界面")
	if csel != null:
		csel._on_char_pressed("sky")
		await _wait_frames(3)
		_check(GameManager.character_id == "sky" and UiKit.C_ORANGE.is_equal_approx(Characters.default_color("sky")), "选择天蓝角色应即时生效")
		_check(csel._name_label.text == "晴空", "角色预览名应更新为晴空")
		csel._on_swatch_pressed(Color("#20C47A"))
		await _wait_frames(3)
		_check(GameManager.is_custom_color() and UiKit.C_ORANGE.is_equal_approx(Color("#20C47A")), "点击推荐色应套用到当前角色")
		csel._on_reset_pressed()
		await _wait_frames(3)
		_check(not GameManager.is_custom_color() and UiKit.C_ORANGE.is_equal_approx(Characters.default_color("sky")), "恢复默认色应清除自定义")
		# 签到限定角色：未解锁不可选，解锁后可正常切换
		csel._on_char_pressed("reward_amber")
		_check(GameManager.character_id == "sky", "未解锁的签到限定角色不应被选中")
		var saved_dates: Dictionary = GameManager.checkin_dates.duplicate(true)
		var today := GameManager.checkin_dates
		GameManager.checkin_dates = {}
		for k in range(1, 4):
			GameManager.checkin_dates["2026-11-%02d" % k] = true
		csel._rebuild()
		csel._on_char_pressed("reward_amber")
		await _wait_frames(3)
		_check(GameManager.character_id == "reward_amber", "累计 3 天解锁后应可选中琥珀铜角色")
		GameManager.checkin_dates = saved_dates
		GameManager.set_character("sky")
		csel._on_back_pressed()
		menu = await _wait_scene("MainMenu", csel)
		_check(menu != null, "角色界面返回应回到主菜单")
		if menu == null:
			return
	menu._on_start_pressed()
	var select = await _wait_scene("LevelSelect", menu)
	_check(select != null, "开始游戏应进入选关界面")
	if select == null:
		return
	_check(select._tab_buttons.size() == 6, "选关界面应有 6 个章节标签，当前 %d" % select._tab_buttons.size())
	_check(select._cards.size() == 10, "当前章节应有 10 张卡片，当前 %d" % select._cards.size())
	_check(not select._cards[0].disabled, "第 1 关应可进入")
	_check(select._cards[1].disabled, "第 2 关初始应锁定")
	select._set_chapter(5, false)
	_check(select._cards.size() == 10 and select._cards[0].disabled, "第六章初始应全部锁定")
	select._set_chapter(0, false)

	print("== 2. 选关 → 关卡 ==")
	select._cards[0].pressed.emit()
	var level = await _wait_scene("LevelRoot", select)
	_check(level != null, "点击第 1 关应进入关卡场景")
	if level == null:
		return
	_check(level._level_loaded and level.level_index == 0, "应加载 1-1")
	await _wait_physics(8)

	print("== 3. Esc 暂停与恢复 ==")
	await _tap_action("pause")
	_check(get_tree().paused, "按 Esc 应暂停场景树")
	_check(level.pause_menu.visible, "暂停菜单应显示")
	await _tap_action("pause")
	_check(not get_tree().paused and not level.pause_menu.visible, "再按 Esc 应恢复游戏")

	print("== 4. R 重开本关 ==")
	GameManager.run_elapsed = 12.34
	GameManager.has_checkpoint = true
	GameManager.run_checkpoint = Vector2(100, 584)
	await _tap_action("restart")
	var level_retry = await _wait_scene("LevelRoot", level)
	_check(level_retry != null, "按 R 应重载关卡")
	if level_retry == null:
		return
	_check(GameManager.run_elapsed < 1.0, "重开后计时应清零")
	_check(not GameManager.has_checkpoint, "重开后应清空检查点")
	level = level_retry
	await _wait_physics(8)

	print("== 5. 到达终点 → 结算 → 下一关 ==")
	var data: Dictionary = LevelBuilder.parse_level(str(Catalog.LEVELS[0]["file"]))
	var g: Vector2i = data["goal_cell"]
	level.player.position = Vector2((g.x + 0.5) * 40.0, (g.y + 1) * 40.0 - 16.0)
	level.player.velocity = Vector2.ZERO
	await _wait_physics(8)
	_check(level.level_finished and level.result_panel.visible, "到达终点应完成关卡并显示结算面板")
	_check(GameManager.unlocked == 2, "通关 1-1 应解锁 1-2，当前 unlocked=%d" % GameManager.unlocked)
	_check(GameManager.get_best_time(0) >= 0.0, "应记录 1-1 最佳时间")
	_check(level.result_panel._next_button.visible, "非最终关应显示下一关按钮")
	_check(level.result_panel._whisper_label.text == I18n.level_whisper(0), "结算应显示本关寄语")
	_check(GameManager.get_stars(0) >= 1, "通关应至少获得一星")
	level.result_panel._on_next()
	var level2 = await _wait_scene("LevelRoot", level)
	_check(level2 != null and GameManager.current_level_index == 1, "下一关应进入 1-2")
	if level2 == null:
		return
	level = level2
	await _wait_physics(8)

	print("== 6. 暂停菜单重玩 / 返回选关 ==")
	level._open_pause()
	_check(get_tree().paused and level.pause_menu.visible, "暂停菜单应打开")
	level._on_pause_retry()
	var level2_retry = await _wait_scene("LevelRoot", level)
	_check(level2_retry != null and GameManager.current_level_index == 1, "暂停菜单重玩应重载 1-2")
	if level2_retry == null:
		return
	level = level2_retry
	await _wait_physics(6)
	level._open_pause()
	level._on_pause_level_select()
	var select2 = await _wait_scene("LevelSelect", level)
	_check(select2 != null, "暂停菜单返回选关应进入选关界面")
	if select2 != null:
		_check(not select2._cards[1].disabled, "通关后 1-2 应可进入")
		_check(select2._cards[2].disabled, "未通关 1-3 仍应锁定")
		select2._set_chapter(1, false)
		_check(select2._cards[0].disabled, "尚未通关 1-10 时第二章应锁定")
		select2._set_chapter(0, false)

	print("== 7. 存档读写（进度 / 设置 / 角色） ==")
	var old_persist: bool = GameManager.persistence_enabled
	var old_path: String = GameManager.save_path
	var old_unlocked: int = GameManager.unlocked
	var old_best: Dictionary = GameManager.best.duplicate(true)
	var test_path := "user://flow_test_save.cfg"
	var abs_path := ProjectSettings.globalize_path(test_path)
	if FileAccess.file_exists(test_path):
		DirAccess.remove_absolute(abs_path)
	GameManager.save_path = test_path
	GameManager.persistence_enabled = true
	GameManager.unlocked = 1
	GameManager.best = {}
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	var res: Dictionary = GameManager.complete_level(0, 41.23, 2)
	_check(FileAccess.file_exists(test_path), "通关后应写出存档文件")
	_check(bool(res["new_best_time"]), "首次通关应标记新纪录")
	GameManager.set_character("violet")
	GameManager.set_character_color(Color("#33AA88"))
	GameManager.set_touch_mode("on")
	GameManager.set_language("ja")
	GameManager.unlocked = 1
	GameManager.best = {}
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.load_save()
	GameManager.apply_character_theme()
	_check(GameManager.unlocked == 2, "读档后解锁进度应为 2，实际 %d" % GameManager.unlocked)
	_check(is_equal_approx(GameManager.get_best_time(0), 41.23), "读档后最佳时间应保持 41.23")
	_check(GameManager.get_best_collected(0) == 2, "读档后收集数应为 2")
	_check(GameManager.touch_mode == "on", "触控按键设置应随存档保存并读回")
	_check(GameManager.language == "ja", "语言设置应随存档保存并读回")
	_check(GameManager.character_id == "violet", "角色选择应随存档保存并读回")
	_check(GameManager.is_custom_color() and UiKit.C_ORANGE.is_equal_approx(Color("#33AA88")), "自定义角色颜色应随存档保存并读回")
	var res2: Dictionary = GameManager.complete_level(0, 99.0, 1)
	_check(not bool(res2["new_best_time"]), "更慢成绩不应刷新最佳时间")
	_check(is_equal_approx(GameManager.get_best_time(0), 41.23) and GameManager.get_best_collected(0) == 2, "最佳成绩不应被覆盖")
	DirAccess.remove_absolute(abs_path)
	GameManager.save_path = old_path
	GameManager.persistence_enabled = old_persist
	GameManager.unlocked = old_unlocked
	GameManager.best = old_best
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()
	GameManager.set_language("zh_CN")
	GameManager.touch_mode = "auto"
	_check(not FileAccess.file_exists(test_path), "测试存档应已清理")
