extends Node
const MainMenuScene = preload("res://scenes/MainMenu.tscn")

func _ready() -> void:
	_run.call_deferred()

func _frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame

func _move_mouse(pos: Vector2) -> void:
	for m in get_children():
		if m is Control and m.get_script() and str(m.get_script().resource_path).ends_with("MainMenu.gd"):
			m.has_forced_mouse = true
			m.forced_mouse_pos = pos

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://screenshots/" + name + ".png")
	print("SAVED " + name)

func _run() -> void:
	GameManager.persistence_enabled = false
	SceneTransition.transition_enabled = false
	GameManager.set_language("zh_CN")
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()
	Input.warp_mouse(Vector2(2, 2))
	_move_mouse(Vector2(640, 438))

	var menu = MainMenuScene.instantiate()
	add_child(menu)
	get_tree().current_scene = menu
	await _frames(160)
	await _shot("menu_v22_01_cn")

	# 鼠标移到粒子字中央拨开粒子 + 展示网格点亮
	_move_mouse(Vector2(486, 214))
	await _frames(18)
	await _shot("menu_v22_02_particles_scatter")

	# 鼠标移到功能卡行右侧：测试跨卡辉光、视差与悬停滚字/抬升
	_move_mouse(Vector2(1040, 486))
	await _frames(22)
	await _shot("menu_v22_03_card_glow_hover")

	# 移开鼠标并展开公告胶囊面板
	_move_mouse(Vector2(640, 30))
	menu._pill252.toggle_open(true)
	await _frames(45)
	await _shot("menu_v22_04_pill_expanded")
	menu._pill252.is_open = false
	menu._pill252._open_t = 0.0
	await _frames(5)

	# 切到蓝色角色主题，验证舞台/按钮/卡片主题色联动 + 重播开场
	GameManager.set_character("sky")
	var menu2 = MainMenuScene.instantiate()
	menu.queue_free()
	await _frames(4)
	add_child(menu2)
	get_tree().current_scene = menu2
	await _frames(150)
	await _shot("menu_v22_05_sky_theme")

	# 英文界面
	GameManager.set_language("en")
	GameManager.character_id = "orange"
	GameManager.character_colors = {}
	GameManager.apply_character_theme()
	var menu3 = MainMenuScene.instantiate()
	menu2.queue_free()
	await _frames(4)
	add_child(menu3)
	get_tree().current_scene = menu3
	await _frames(155)
	await _shot("menu_v22_06_en")
	GameManager.set_language("zh_CN")
	AudioServer.set_bus_mute(0, false)
	print("MENU CAPTURE DONE")
	get_tree().quit(0)
