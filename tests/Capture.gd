extends Node
## 截图验收脚本：主菜单、寄语册、角色选择、选关（6 章）与代表关卡（含寄语结算）。

const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const MainMenuScene = preload("res://scenes/MainMenu.tscn")
const LevelSelectScene = preload("res://scenes/LevelSelect.tscn")
const CharacterScene = preload("res://scenes/CharacterSelect.tscn")
const JournalScene = preload("res://scenes/WhisperJournal.tscn")
const CheckInScene = preload("res://scenes/CheckIn.tscn")
const CheckInData = preload("res://scripts/data/CheckInData.gd")
const LevelRootScene = preload("res://scenes/level/LevelRoot.tscn")

const OUT_DIR := "res://screenshots"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	GameManager.persistence_enabled = false
	GameManager.auto_respawn_enabled = false
	GameManager.unlocked = 60
	GameManager.best = {}
	GameManager.stars = {}
	for i in range(42):
		GameManager.best[i] = {"time": 12.0 + float(i % 9), "collected": 3}
		GameManager.stars[i] = 3 if i % 3 != 0 else 2
	GameManager.streak = 7
	GameManager.best_streak = 12
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()
	GameManager.touch_mode = "auto"
	GameManager.has_checkpoint = false
	GameManager.set_paused(false)

	# 主菜单 / 说明 / 按键
	var menu = MainMenuScene.instantiate()
	add_child(menu)
	menu.has_forced_mouse = true
	menu.forced_mouse_pos = Vector2(640, 438)
	await _frames(150)
	await _shot("01_main_menu")
	menu._show_help()
	await _frames(6)
	await _shot("02_help")
	menu._show_rebind()
	await _frames(6)
	await _shot("02c_rebind")
	menu._hide_rebind()
	menu._hide_help()
	await _frames(4)
	menu.queue_free()
	await _frames(4)

	GameManager.set_language("en")
	var menu_en = MainMenuScene.instantiate()
	add_child(menu_en)
	menu_en.has_forced_mouse = true
	menu_en.forced_mouse_pos = Vector2(640, 438)
	await _frames(155)
	await _shot("01b_main_menu_en")
	menu_en.queue_free()
	await _frames(4)
	GameManager.set_language("zh_CN")

	# 每日签到（每张截图使用全新实例，规避 ANGLE 软件渲染多次回读伪影）
	var saved_ci_dates: Dictionary = GameManager.checkin_dates.duplicate(true)
	var saved_ci_cards: int = GameManager.makeup_cards
	var ci_today := CheckInData.today_key()
	var pre_dates := {
		CheckInData.offset_key(ci_today, -1): true,
		CheckInData.offset_key(ci_today, -4): true,
	}
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()

	# 1) 待签到状态：部分周进度、可补签格、徽章进度
	GameManager.checkin_dates = pre_dates.duplicate(true)
	GameManager.makeup_cards = 2
	var ci_a = _spawn_fresh_checkin()
	await _frames(12)
	await _shot("08_checkin_ready")
	ci_a.queue_free()
	await _frames(4)

	# 2) 签到瞬间庆祝：火苗 flare、纸屑喷射、里程碑进度填满
	GameManager.checkin_dates = pre_dates.duplicate(true)
	GameManager.makeup_cards = 2
	var ci_b = _spawn_fresh_checkin()
	await _frames(12)
	ci_b._on_check_button_pressed()
	await _frames(26)
	await _shot("08b_checkin_celebrate")
	ci_b.queue_free()
	await _frames(4)

	# 3) 解锁后：翻面赠言 + 装备琥珀铜联动主题 + 今日赠语
	GameManager.checkin_dates = pre_dates.duplicate(true)
	GameManager.checkin_dates[ci_today] = true
	GameManager.makeup_cards = 3
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()
	var ci_c = _spawn_fresh_checkin()
	await _frames(12)
	ci_c._badge_cards[0]._on_self_pressed()
	ci_c._on_reward_char_pressed("reward_amber")
	await _frames(40)
	await _shot("08c_checkin_done")
	await _shot("08d_checkin_amber_theme")
	ci_c.queue_free()
	await _frames(4)

	# 4) 英文界面独立实例
	GameManager.set_language("en")
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()
	var ci_en = _spawn_fresh_checkin()
	await _frames(12)
	await _shot("08e_checkin_en")
	ci_en.queue_free()
	await _frames(4)
	GameManager.set_language("zh_CN")
	GameManager.checkin_dates = saved_ci_dates
	GameManager.makeup_cards = saved_ci_cards
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()

	# 角色选择：橙 / 天蓝 / 自定义紫
	var csel = CharacterScene.instantiate()
	add_child(csel)
	await _frames(12)
	await _shot("01c_character_orange")
	csel._on_char_pressed("sky")
	await _frames(10)
	await _shot("01d_character_sky")
	csel._on_swatch_pressed(Color("#8B6CF6"))
	await _frames(10)
	await _shot("01e_character_violet")
	csel.queue_free()
	await _frames(4)
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()

	# 寄语册
	var journal = JournalScene.instantiate()
	add_child(journal)
	await _frames(10)
	await _shot("07_journal")
	journal.queue_free()
	await _frames(4)

	# 选关（第 1 / 3 / 6 章）
	var select = LevelSelectScene.instantiate()
	add_child(select)
	await _frames(12)
	for ch in [0, 2, 5]:
		select._set_chapter(ch, false)
		await _frames(75)
		await _shot("03_level_select_ch%d" % (ch + 1))
	select._set_chapter(0, false)
	await _frames(75)
	await _shot("03_level_select")
	select.queue_free()
	await _frames(4)

	# 代表关卡：6 章各取代表
	var shots := [
		[0, "level_001"], [11, "level_012"], [22, "level_023_saw"],
		[32, "level_033_ice"], [42, "level_043_portal"], [52, "level_053_final"],
		[59, "level_060_arrival"],
	]
	for item in shots:
		var idx: int = int(item[0])
		GameManager.current_level_index = idx
		GameManager.run_elapsed = 0.0
		GameManager.has_checkpoint = false
		GameManager.run_deaths = 0
		GameManager.daily_mode = false
		var root = LevelRootScene.instantiate()
		add_child(root)
		await _frames(24)
		await _shot(str(item[1]))
		if idx == 0:
			root._open_pause()
			await _frames(4)
			await _shot("04_pause")
			root._on_pause_resume()
			await _frames(4)
			var cell: Vector2i = root.level_data["goal_cell"]
			root.player.position = Vector2((cell.x + 0.5) * 40.0, (cell.y + 1) * 40.0 - 16.0)
			root.player.velocity = Vector2.ZERO
			await _frames(90)
			await _shot("05_result")
		if idx == 11:
			GameManager.touch_mode = "on"
			root.touch_controls.set_active(true)
			await _frames(6)
			await _shot("06_touch_controls")
			root.touch_controls.set_active(false)
			GameManager.touch_mode = "auto"
		root.queue_free()
		await _frames(4)

	GameManager.persistence_enabled = true
	GameManager.auto_respawn_enabled = true
	GameManager.unlocked = 1
	GameManager.best = {}
	GameManager.stars = {}
	GameManager.streak = 0
	GameManager.best_streak = 0
	print("CAPTURE DONE")
	get_tree().quit(0)


func _spawn_fresh_checkin() -> Control:
	var ci = CheckInScene.instantiate()
	if not ci.has_method("_on_check_button_pressed"):
		push_error("CheckIn 脚本未挂载，终止截图")
		get_tree().quit(1)
		return null
	add_child(ci)
	return ci


func _frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("%s/%s.png" % [OUT_DIR, shot_name])
	var err := img.save_png(path)
	if err != OK:
		push_error("截图保存失败：%s (%d)" % [path, err])
	else:
		print("saved ", path)
