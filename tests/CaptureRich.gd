extends Node
const LevelRootScene = preload("res://scenes/level/LevelRoot.tscn")
const MainMenuScene = preload("res://scenes/MainMenu.tscn")

func _ready() -> void:
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame

func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://screenshots/" + n + ".png")
	print("SAVED ", n)

func _run() -> void:
	GameManager.persistence_enabled = false
	SceneTransition.transition_enabled = false
	GameManager.auto_respawn_enabled = false
	GameManager.set_language("zh_CN")
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()
	Input.warp_mouse(Vector2(640, 260))

	var m = MainMenuScene.instantiate()
	add_child(m)
	Input.warp_mouse(Vector2(1180, 680))
	await _frames(28)
	await _shot("menu_v25_01_cn")

	# 悬停签到图标砖（展示内部微交互与右侧方核联动）
	Input.warp_mouse(Vector2(316, 328))
	await _frames(18)
	await _shot("menu_v25_02_hover")
	m.queue_free()
	await _frames(5)

	# 蓝色主题 + 英文界面全新实例（色票点击切换的效果）
	GameManager.set_character("sky")
	GameManager.set_language("en")
	var m2 = MainMenuScene.instantiate()
	add_child(m2)
	Input.warp_mouse(Vector2(1180, 680))
	await _frames(28)
	await _shot("menu_v25_03_sky_en")
	m2.queue_free()
	await _frames(5)

	GameManager.set_language("zh_CN")
	GameManager.set_character("orange")
	GameManager.daily_mode = false
	GameManager.daily_path = ""
	GameManager.has_checkpoint = false

	# 关卡 3-03：锋芒章节锯齿天际 + 纯图形 HUD + 主角腾空拖影
	await _capture_level_action(22, "rich_level_ch3_saw", true)

	# 纯图标检查点徽章 + 纯箭头触屏键 + 暂停面板取景
	GameManager.current_level_index = 40
	GameManager.has_checkpoint = false
	var lroot = LevelRootScene.instantiate()
	get_tree().root.add_child(lroot)
	await _frames(10)
	lroot.hud.set_collected(2)
	lroot.hud.set_progress(0.58)
	lroot.hud.show_checkpoint()
	GameManager.touch_mode = "on"
	lroot.touch_controls.set_active(true)
	await _frames(10)
	await _shot("hud_v25_badge_touch")
	lroot._open_pause()
	await _frames(8)
	await _shot("pause_v25")
	lroot._on_pause_resume()
	lroot.queue_free()
	GameManager.touch_mode = "auto"
	await _frames(6)

	# 关卡 5-01：传送门折线天际风貌 + 终点信标方环特写
	await _capture_level_action(40, "rich_level_ch5_portal_goal", false)

	# 选关界面低文字卡片取景
	GameManager.unlocked = maxi(GameManager.unlocked, 19)
	var sel = load("res://scenes/LevelSelect.tscn").instantiate()
	get_tree().root.add_child(sel)
	await _frames(36)
	await _shot("level_select_v25")
	sel.queue_free()
	await _frames(6)

	print("RICH CAPTURE DONE")
	get_tree().quit(0)

func _capture_level_action(idx: int, shot_name: String, show_midair_trail: bool) -> void:
	GameManager.current_level_index = idx
	GameManager.has_checkpoint = false
	var root = LevelRootScene.instantiate()
	get_tree().root.add_child(root)
	await _frames(8)
	var p = root.player
	p.camera.position_smoothing_enabled = false
	if show_midair_trail:
		# 从出生点直接助跑向右跳起，确保落在安全平台上空并带干净方块拖影
		p.camera.position_smoothing_enabled = true
		await _frames(4)
		Input.action_press("move_right")
		await _frames(6)
		Input.action_press("jump")
		for i in range(13):
			await get_tree().physics_frame
		Input.action_release("jump")
		Input.action_release("move_right")
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://screenshots/" + shot_name + ".png")
		print("SAVED ", shot_name)
	else:
		# 传送到终点左前方，取景终点信标与背景折跃门框
		var goal_node = null
		for n in root.get_node("Entities").get_children():
			if n.get_script() and str(n.get_script().resource_path).ends_with("Goal.gd"):
				goal_node = n
				break
		if goal_node != null:
			p.global_position = goal_node.global_position + Vector2(-110, -8)
			p.velocity = Vector2.ZERO
		await _frames(16)
		await _shot(shot_name)
	root.queue_free()
	await _frames(6)
