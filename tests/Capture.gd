extends Node
## 截图验收脚本：主菜单、操作说明、按键设置、角色选择（橙/蓝/紫）、选关（10 章）、
## 以及代表关卡（含齿轮锯、传送门、开关闸门、冰面等新机关）。

const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const MainMenuScene = preload("res://scenes/MainMenu.tscn")
const LevelSelectScene = preload("res://scenes/LevelSelect.tscn")
const CharacterScene = preload("res://scenes/CharacterSelect.tscn")
const LevelRootScene = preload("res://scenes/level/LevelRoot.tscn")

const OUT_DIR := "res://screenshots"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	GameManager.persistence_enabled = false
	GameManager.auto_respawn_enabled = false
	GameManager.unlocked = 200
	GameManager.best = {
		0: {"time": 26.42, "collected": 3}, 1: {"time": 31.10, "collected": 2},
		2: {"time": 28.70, "collected": 3}, 20: {"time": 38.10, "collected": 3},
		52: {"time": 44.50, "collected": 2}, 72: {"time": 33.20, "collected": 3},
		132: {"time": 39.80, "collected": 1},
	}
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()
	GameManager.touch_mode = "auto"
	GameManager.has_checkpoint = false
	GameManager.set_paused(false)

	# 主菜单 / 说明 / 按键
	var menu = MainMenuScene.instantiate()
	add_child(menu)
	await _frames(12)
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

	# 英文菜单
	GameManager.set_language("en")
	var menu_en = MainMenuScene.instantiate()
	add_child(menu_en)
	await _frames(10)
	await _shot("01b_main_menu_en")
	menu_en._show_help()
	await _frames(6)
	await _shot("02b_help_en")
	menu_en.queue_free()
	await _frames(4)
	GameManager.set_language("zh_CN")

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

	# 选关（第 1 / 3 / 7 / 10 章）
	var select = LevelSelectScene.instantiate()
	add_child(select)
	await _frames(12)
	for ch in [0, 2, 6, 9]:
		select._set_chapter(ch, false)
		await _frames(4)
		await _shot("03_level_select_ch%d" % (ch + 1))
	select._set_chapter(0, false)
	await _frames(4)
	await _shot("03_level_select")
	select.queue_free()
	await _frames(4)

	# 代表关卡：原版 + 各章与全新机关
	var shots := [
		[0, "level_001"], [52, "level_053_saw"], [72, "level_073_ice"],
		[92, "level_093_rail"], [112, "level_113_cloud"], [132, "level_133_portal"],
		[152, "level_153_switch"], [172, "level_173_speed"], [192, "level_193_final"],
		[199, "level_200"],
	]
	for item in shots:
		var idx: int = int(item[0])
		GameManager.current_level_index = idx
		GameManager.run_elapsed = 0.0
		GameManager.has_checkpoint = false
		var root = LevelRootScene.instantiate()
		add_child(root)
		await _frames(26)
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
			await _frames(12)
			await _shot("05_result")
		if idx == 52:
			GameManager.touch_mode = "on"
			root.touch_controls.set_active(true)
			await _frames(6)
			await _shot("06_touch_controls")
			var jump_btn = root.touch_controls.get_node("BtnJump")
			jump_btn.pressed.emit()
			await _frames(3)
			await _shot("06b_touch_pressed")
			jump_btn.released.emit()
			root.touch_controls.set_active(false)
			GameManager.touch_mode = "auto"
		root.queue_free()
		await _frames(4)

	GameManager.persistence_enabled = true
	GameManager.auto_respawn_enabled = true
	GameManager.unlocked = 1
	GameManager.best = {}
	print("CAPTURE DONE")
	get_tree().quit(0)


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
