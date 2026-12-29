extends Node2D
## 关卡控制器：组装关卡、定位玩家、维护计时/收集/死亡/过关流程，并协调 HUD 与暂停/结算面板。

const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const LevelBuilder = preload("res://scripts/level/LevelBuilder.gd")
const PlayerScene = preload("res://scenes/player/Player.tscn")
const HudScene = preload("res://scenes/ui/HUD.tscn")
const PauseMenuScene = preload("res://scenes/ui/PauseMenu.tscn")
const ResultPanelScene = preload("res://scenes/ui/ResultPanel.tscn")
const TouchControlsScene = preload("res://scenes/ui/TouchControls.tscn")
const RectParticles = preload("res://scripts/objects/RectParticles.gd")

@onready var background: Node2D = $Background
@onready var solids: Node2D = $Solids
@onready var entities: Node2D = $Entities
@onready var ui_layer: CanvasLayer = $UILayer

var player
var hud
var pause_menu
var result_panel
var touch_controls
var effects

var level_index := 0
var level_info: Dictionary = {}
var level_data: Dictionary = {}
var world_size := Vector2(1280, 720)
var collected_total := 3
var collected_count := 0
var level_finished := false
var respawning := false
var _start_x := 0.0
var _goal_x := 1200.0
var _respawn_timer: Timer
var _level_loaded := false


func _ready() -> void:
	level_index = clampi(GameManager.current_level_index, 0, Catalog.LEVELS.size() - 1)
	GameManager.current_level_index = level_index
	level_info = Catalog.LEVELS[level_index]

	_setup_ui()

	level_data = LevelBuilder.parse_level(GameManager.level_file_for_current())
	if not bool(level_data["ok"]):
		_show_level_error(level_data["errors"])
		return

	var built: Dictionary = LevelBuilder.build(level_data, solids, entities)
	world_size = built["world_size"]
	background.configure(str(level_info["theme"]), world_size, level_index + 1, int(level_info.get("chapter", 0)))

	var spawn_pos: Vector2 = built["spawn_position"]
	_start_x = spawn_pos.x
	if built.get("goal") != null:
		_goal_x = (built["goal"] as Node2D).global_position.x
	else:
		_goal_x = maxf(_start_x + 200.0, world_size.x - 120.0)
	if GameManager.has_checkpoint:
		spawn_pos = GameManager.run_checkpoint

	player = PlayerScene.instantiate()
	player.position = spawn_pos
	add_child(player)
	player.died.connect(_on_player_died)

	var cam = player.camera
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(world_size.x)
	cam.limit_bottom = int(world_size.y)
	cam.reset_smoothing()

	collected_total = built["collectibles"].size()
	for col in built["collectibles"]:
		col.collected.connect(_on_collectible_collected)
	for cp in built["checkpoints"]:
		cp.activated.connect(_on_checkpoint_activated)
	for sw in built["switches"]:
		sw.switch_activated.connect(_on_switch_activated.bind(built["gates"]))
	if built["goal"] != null:
		built["goal"].reached.connect(_on_goal_reached)

	if GameManager.daily_mode:
		hud.setup(level_index, I18n.t("daily_tag"), str(level_info["name"]), collected_total)
	else:
		hud.setup(level_index, str(level_info["id"]), I18n.level_name(level_index), collected_total)
	hud.set_collected(0)
	hud.set_time(GameManager.run_elapsed)
	hud.set_streak(GameManager.streak)
	if AudioManager != null:
		AudioManager.play_bgm("calm" if int(level_info.get("chapter", 0)) == 5 else "main")

	_respawn_timer = Timer.new()
	_respawn_timer.one_shot = true
	_respawn_timer.wait_time = 0.45
	add_child(_respawn_timer)
	_respawn_timer.timeout.connect(_on_respawn_timeout)

	effects = RectParticles.new()
	effects.name = "Effects"
	effects.add_to_group("effects")
	add_child(effects)

	_level_loaded = true


func _setup_ui() -> void:
	hud = HudScene.instantiate()
	ui_layer.add_child(hud)
	hud.pause_requested.connect(_on_hud_pause)

	pause_menu = PauseMenuScene.instantiate()
	ui_layer.add_child(pause_menu)
	pause_menu.resume_requested.connect(_on_pause_resume)
	pause_menu.retry_requested.connect(_on_pause_retry)
	pause_menu.level_select_requested.connect(_on_pause_level_select)
	pause_menu.main_menu_requested.connect(_on_pause_main_menu)

	result_panel = ResultPanelScene.instantiate()
	ui_layer.add_child(result_panel)
	result_panel.next_requested.connect(_on_result_next)
	result_panel.retry_requested.connect(_on_result_retry)
	result_panel.level_select_requested.connect(_on_result_select)

	touch_controls = TouchControlsScene.instantiate()
	add_child(touch_controls)
	touch_controls.set_active(true)


func _show_level_error(errors: Array) -> void:
	var label := Label.new()
	label.text = I18n.t("error_level_load") + "\n".join(errors)
	label.position = Vector2(80, 140)
	label.size = Vector2(1120, 420)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("#8D1B26"))
	label.add_theme_font_size_override("font_size", 20)
	add_child(label)
	push_error("关卡 %s 加载失败：%s" % [str(level_info.get("id", "?")), "; ".join(errors)])


func _process(delta: float) -> void:
	if not _level_loaded:
		return
	if level_finished or respawning:
		return
	GameManager.run_elapsed += delta
	if hud != null:
		hud.set_time(GameManager.run_elapsed)
		if player != null and hud.has_method("set_progress"):
			hud.set_progress((player.global_position.x - _start_x) / maxf(1.0, _goal_x - _start_x))
	if player != null and not player.dead and player.global_position.y > world_size.y + 70.0:
		player.die()


func _on_collectible_collected(_collectible) -> void:
	collected_count += 1
	if hud != null:
		hud.set_collected(collected_count)


func _on_checkpoint_activated(_checkpoint) -> void:
	if hud != null:
		hud.show_checkpoint()


func _on_switch_activated(_switch, gates: Array) -> void:
	for gate in gates:
		gate.call("open_gate")
	if hud != null:
		if hud.has_method("show_switch"):
			hud.show_switch()
		else:
			hud.show_checkpoint()


func _on_player_died() -> void:
	if level_finished or respawning:
		return
	respawning = true
	GameManager.register_death()
	if AudioManager != null:
		AudioManager.play_sfx("death")
	if pause_menu != null:
		pause_menu.close()
	if touch_controls != null:
		touch_controls.set_active(false)
	if _respawn_timer != null and GameManager.auto_respawn_enabled:
		_respawn_timer.start(0.45)


func _on_respawn_timeout() -> void:
	if not respawning:
		return
	GameManager.respawn_at_checkpoint()


func _on_goal_reached() -> void:
	if level_finished or respawning:
		return
	if player != null and bool(player.get("dead")):
		return
	level_finished = true
	if player != null:
		player.lock_control()
	if touch_controls != null:
		touch_controls.set_active(false)

	var result: Dictionary = GameManager.complete_level(level_index, GameManager.run_elapsed, collected_count, GameManager.run_deaths)
	var has_next := (not GameManager.daily_mode) and level_index + 1 < Catalog.LEVELS.size()
	var is_chapter_end := (not GameManager.daily_mode) and (level_index % Catalog.LEVELS_PER_CHAPTER == Catalog.LEVELS_PER_CHAPTER - 1)
	var data := {
		"daily": GameManager.daily_mode,
		"level_id": I18n.t("daily_tag") if GameManager.daily_mode else str(level_info["id"]),
		"level_name": str(level_info["name"]) if GameManager.daily_mode else I18n.level_name(level_index),
		"whisper": I18n.level_whisper(level_index),
		"chapter_note": I18n.chapter_note(int(level_info["chapter"])) if is_chapter_end and bool(result.get("chapter_complete", false)) else "",
		"time": GameManager.run_elapsed,
		"best_time": float(result["best_time"]),
		"collected": collected_count,
		"total": collected_total,
		"new_best_time": bool(result["new_best_time"]),
		"stars": int(result.get("stars", 0)),
		"streak": int(result.get("streak", 0)),
		"daily_days": int(result.get("daily_days", 0)),
		"par": float(result.get("par", 0.0)),
		"chapter": int(level_info["chapter"]),
		"has_next": has_next,
		"next_name": I18n.level_name(level_index + 1) if has_next else "",
	}
	result_panel.open(data)


func _unhandled_input(event: InputEvent) -> void:
	if not _level_loaded:
		return
	if event.is_action_pressed("pause"):
		if level_finished or respawning:
			return
		_open_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("restart"):
		if level_finished:
			return
		# 死亡重生等待期也允许手动重开，避免极端情况下卡死在重生状态
		respawning = false
		if _respawn_timer != null:
			_respawn_timer.stop()
		GameManager.retry_level()
		get_viewport().set_input_as_handled()


func _on_hud_pause() -> void:
	if not _level_loaded or level_finished or respawning:
		return
	if pause_menu != null and pause_menu.visible:
		return
	_open_pause()


func _open_pause() -> void:
	if touch_controls != null:
		touch_controls.set_active(false)
	GameManager.set_paused(true)
	pause_menu.open(I18n.t("daily_tag") if GameManager.daily_mode else str(level_info["id"]))


func _on_pause_resume() -> void:
	pause_menu.close()
	GameManager.set_paused(false)
	if touch_controls != null:
		touch_controls.set_active(true)


func _on_pause_retry() -> void:
	pause_menu.close()
	GameManager.set_paused(false)
	if touch_controls != null:
		touch_controls.set_active(false)
	GameManager.retry_level()


func _on_pause_level_select() -> void:
	pause_menu.close()
	GameManager.set_paused(false)
	if touch_controls != null:
		touch_controls.set_active(false)
	GameManager.goto_level_select()


func _on_pause_main_menu() -> void:
	pause_menu.close()
	GameManager.set_paused(false)
	if touch_controls != null:
		touch_controls.set_active(false)
	GameManager.goto_menu()


func _on_result_next() -> void:
	if level_index + 1 < Catalog.LEVELS.size():
		GameManager.start_level(level_index + 1)


func _on_result_retry() -> void:
	GameManager.retry_level()


func _on_result_select() -> void:
	GameManager.goto_level_select()


func _exit_tree() -> void:
	var tree := get_tree()
	if tree != null:
		tree.paused = false
