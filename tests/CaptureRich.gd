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
	get_tree().current_scene = m
	await _frames(28)
	await _shot("menu_v23_01_cn")

	# 悬停签到按钮（展示左侧色条生长微交互）
	Input.warp_mouse(Vector2(430, 330))
	await _frames(16)
	await _shot("menu_v23_02_hover")
	m.queue_free()
	await _frames(5)

	# 蓝色主题 + 英文界面全新实例（色票点击切换的效果）
	GameManager.set_character("sky")
	GameManager.set_language("en")
	var m2 = MainMenuScene.instantiate()
	add_child(m2)
	get_tree().current_scene = m2
	Input.warp_mouse(Vector2(640, 260))
	await _frames(28)
	await _shot("menu_v23_03_sky_en")
	m2.queue_free()
	await _frames(5)

	GameManager.set_language("zh_CN")
	GameManager.set_character("orange")
	GameManager.daily_mode = false
	GameManager.daily_path = ""
	GameManager.has_checkpoint = false

	# 关卡 3-03（第二章? L23 = 第三章锋芒 index 22）：展示锋芒章节的锯齿几何天际风貌 + 主角腾空中运动拖影
	await _capture_level_action(22, "rich_level_ch3_saw", true)
	# 关卡 5-01（L41 index 40，第五章折跃）：传送门折线天际风貌 + 终点信标方环特写
	await _capture_level_action(40, "rich_level_ch5_portal_goal", false)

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
