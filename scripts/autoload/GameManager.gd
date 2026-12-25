extends Node
## 全局流程与存档管理：关卡选择、死亡复活、计时、最佳成绩与场景切换。

const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const Characters = preload("res://scripts/data/CharacterCatalog.gd")
const UiPalette = preload("res://scripts/ui/UiKit.gd")

signal progress_changed
signal settings_changed
signal theme_changed

const DEFAULT_SAVE_PATH := "user://save.cfg"
const MENU_SCENE := "res://scenes/MainMenu.tscn"
const SELECT_SCENE := "res://scenes/LevelSelect.tscn"
const CHARACTER_SCENE := "res://scenes/CharacterSelect.tscn"
const LEVEL_SCENE := "res://scenes/level/LevelRoot.tscn"

const DEFAULT_KEYS := {
	"move_left": KEY_A,
	"move_right": KEY_D,
	"jump": KEY_SPACE,
	"restart": KEY_R,
	"pause": KEY_ESCAPE,
}
const EXTRA_KEYS := {
	"move_left": [KEY_LEFT],
	"move_right": [KEY_RIGHT],
	"jump": [KEY_W, KEY_UP],
}

var unlocked: int = 1
var best: Dictionary = {}  # int 关卡索引 -> {"time": float, "collected": int}
var current_level_index: int = 0
var run_elapsed: float = 0.0
var run_checkpoint: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false
var persistence_enabled: bool = true
var auto_respawn_enabled: bool = true
var save_path: String = DEFAULT_SAVE_PATH
var touch_mode: String = "auto"  # auto / on / off
var language: String = "zh_CN"   # zh_CN / en / ja / ko
var key_bindings: Dictionary = {}
var rebinding_action: String = ""
var character_id: String = "orange"
var character_colors: Dictionary = {}  # 角色 id -> 自定义主体色（缺省用图鉴默认色）

var _switching := false


func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	load_save()
	apply_character_theme()
	_apply_input_layout()
	Engine.max_fps = 60
	var win := get_window()
	if win != null:
		win.title = "橙方跃动 · Orange Roll"


func _apply_input_layout() -> void:
	for action in DEFAULT_KEYS.keys():
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		else:
			InputMap.action_erase_events(action)
		var primary: int = int(key_bindings.get(action, DEFAULT_KEYS[action]))
		_add_key_event(action, primary)
		for extra in EXTRA_KEYS.get(action, []):
			_add_key_event(action, int(extra))
		_add_gamepad_events(action)


func _add_key_event(action: String, keycode: int) -> void:
	if keycode <= 0:
		return
	var ev := InputEventKey.new()
	ev.physical_keycode = keycode
	InputMap.action_add_event(action, ev)


func _add_gamepad_events(action: String) -> void:
	# 手柄映射：左摇杆 X / 十字键 / A(Cross) / Start / X(Square)
	var buttons := {
		"move_left": [13], "move_right": [14],
		"jump": [0, 12], "restart": [2], "pause": [9],
	}
	for btn in buttons.get(action, []):
		var ev := InputEventJoypadButton.new()
		ev.button_index = int(btn)
		InputMap.action_add_event(action, ev)
	if action == "move_left":
		_add_axis_event(action, 0, -1.0)
	elif action == "move_right":
		_add_axis_event(action, 0, 1.0)
	elif action == "jump":
		_add_axis_event(action, 1, -1.0)


func _add_axis_event(action: String, axis: int, value: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	InputMap.action_add_event(action, ev)


func begin_rebind(action: String) -> void:
	rebinding_action = action if DEFAULT_KEYS.has(action) else ""


func finish_rebind(keycode: int) -> void:
	if rebinding_action == "" or keycode <= 0:
		return
	key_bindings[rebinding_action] = keycode
	rebinding_action = ""
	save_progress()
	_apply_input_layout()
	settings_changed.emit()


func reset_key_bindings() -> void:
	key_bindings.clear()
	rebinding_action = ""
	save_progress()
	_apply_input_layout()
	settings_changed.emit()


func key_name(action: String) -> String:
	var code: int = int(key_bindings.get(action, DEFAULT_KEYS[action]))
	return OS.get_keycode_string(code)


# ---------------------------------------------------------------------------
# 角色与主题色
# ---------------------------------------------------------------------------

func active_color() -> Color:
	return character_colors.get(character_id, Characters.default_color(character_id))


func is_custom_color() -> bool:
	return character_colors.has(character_id)


func apply_character_theme() -> void:
	UiPalette.apply_accent(active_color())


func set_character(id: String) -> void:
	if not Characters.has_id(id):
		return
	character_id = id
	apply_character_theme()
	save_progress()
	theme_changed.emit()


func set_character_color(color: Color) -> void:
	character_colors[character_id] = color
	apply_character_theme()
	save_progress()
	theme_changed.emit()


func reset_character_color() -> void:
	if character_colors.has(character_id):
		character_colors.erase(character_id)
	apply_character_theme()
	save_progress()
	theme_changed.emit()


# ---------------------------------------------------------------------------
# 设备识别与触屏设置
# ---------------------------------------------------------------------------

func is_mobile_device() -> bool:
	var os_name := OS.get_name()
	return os_name == "Android" or os_name == "iOS" or OS.has_feature("mobile")


func should_use_touch_controls() -> bool:
	match touch_mode:
		"on":
			return true
		"off":
			return false
		_:
			return is_mobile_device()


func get_device_label() -> String:
	var os_name := OS.get_name()
	if os_name == "Android":
		return I18n.t("device_android")
	if os_name == "iOS":
		return I18n.t("device_ios")
	if is_mobile_device():
		return I18n.t("device_mobile")
	return I18n.t("device_windows") % os_name


func set_touch_mode(mode: String) -> void:
	if mode not in ["auto", "on", "off"]:
		return
	if touch_mode == mode:
		return
	touch_mode = mode
	save_progress()
	settings_changed.emit()


func set_language(code: String) -> void:
	if code not in ["zh_CN", "en", "ja", "ko"]:
		return
	if language == code:
		return
	language = code
	I18n.locale = code
	save_progress()
	settings_changed.emit()


# ---------------------------------------------------------------------------
# 存档
# ---------------------------------------------------------------------------

func load_save() -> void:
	unlocked = 1
	best.clear()
	var cfg := ConfigFile.new()
	var err := cfg.load(save_path)
	if err != OK:
		return
	unlocked = clampi(int(cfg.get_value("progress", "unlocked", 1)), 1, Catalog.LEVELS.size())
	var loaded_language := str(cfg.get_value("settings", "language", "zh_CN"))
	language = loaded_language if loaded_language in ["zh_CN", "en", "ja", "ko"] else "zh_CN"
	var loaded_bindings: Dictionary = cfg.get_value("settings", "key_bindings", {})
	key_bindings.clear()
	for action in DEFAULT_KEYS.keys():
		if loaded_bindings.has(action):
			var code := int(loaded_bindings[action])
			if code > 0:
				key_bindings[action] = code
	character_id = str(cfg.get_value("character", "id", "orange"))
	if not Characters.has_id(character_id):
		character_id = "orange"
	character_colors.clear()
	var saved_colors = cfg.get_value("character", "colors", {})
	if saved_colors is Dictionary:
		for key in saved_colors.keys():
			if Characters.has_id(str(key)):
				var c = saved_colors[key]
				if c is Color:
					character_colors[str(key)] = c
				elif c is String:
					character_colors[str(key)] = Color(str(c))
	for i in range(Catalog.LEVELS.size()):
		var rec := {}
		var time_key := "time_%d" % i
		var collected_key := "collected_%d" % i
		if cfg.has_section_key("best", time_key):
			rec["time"] = float(cfg.get_value("best", time_key, 0.0))
		if cfg.has_section_key("best", collected_key):
			rec["collected"] = int(cfg.get_value("best", collected_key, 0))
		if not rec.is_empty():
			best[i] = rec


func save_progress() -> void:
	if not persistence_enabled:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked", unlocked)
	cfg.set_value("settings", "touch_mode", touch_mode)
	cfg.set_value("settings", "language", language)
	cfg.set_value("settings", "key_bindings", key_bindings)
	cfg.set_value("character", "id", character_id)
	var color_map := {}
	for key in character_colors.keys():
		color_map[str(key)] = character_colors[key]
	cfg.set_value("character", "colors", color_map)
	for i in range(Catalog.LEVELS.size()):
		var rec: Dictionary = best.get(i, {})
		if rec.has("time"):
			cfg.set_value("best", "time_%d" % i, float(rec["time"]))
		if rec.has("collected"):
			cfg.set_value("best", "collected_%d" % i, int(rec["collected"]))
	var err := cfg.save(save_path)
	if err != OK:
		push_error("保存进度失败：%s (错误码 %d)" % [save_path, err])


# ---------------------------------------------------------------------------
# 成绩查询
# ---------------------------------------------------------------------------

func get_best(index: int) -> Dictionary:
	return best.get(index, {})


func get_best_time(index: int) -> float:
	var rec: Dictionary = best.get(index, {})
	return float(rec.get("time", -1.0))


func get_best_collected(index: int) -> int:
	var rec: Dictionary = best.get(index, {})
	return int(rec.get("collected", 0))


func get_total_collected() -> int:
	var total := 0
	for i in range(Catalog.LEVELS.size()):
		total += get_best_collected(i)
	return total


func format_time(seconds: float) -> String:
	if seconds < 0.0:
		return "--:--.--"
	var total_cs := int(round(seconds * 100.0))
	var minutes := total_cs / 6000
	var secs := (total_cs / 100) % 60
	var cs := total_cs % 100
	return "%02d:%02d.%02d" % [minutes, secs, cs]


# ---------------------------------------------------------------------------
# 关卡流程
# ---------------------------------------------------------------------------

func start_level(index: int) -> void:
	if index < 0 or index >= Catalog.LEVELS.size():
		return
	current_level_index = index
	run_elapsed = 0.0
	has_checkpoint = false
	run_checkpoint = Vector2.ZERO
	_switch_to(LEVEL_SCENE)


func retry_level() -> void:
	run_elapsed = 0.0
	has_checkpoint = false
	run_checkpoint = Vector2.ZERO
	_switch_to(LEVEL_SCENE)


func respawn_at_checkpoint() -> void:
	_switch_to(LEVEL_SCENE)


func set_checkpoint(pos: Vector2) -> void:
	has_checkpoint = true
	run_checkpoint = pos


func complete_level(index: int, elapsed: float, collected: int) -> Dictionary:
	var old: Dictionary = best.get(index, {})
	var old_time := float(old.get("time", -1.0))
	var old_collected := int(old.get("collected", 0))
	var new_best_time := old_time < 0.0 or elapsed < old_time
	var new_best_collected := collected > old_collected
	var rec := {
		"time": elapsed if new_best_time else old_time,
		"collected": maxi(old_collected, collected),
	}
	best[index] = rec

	var unlocked_new := false
	if index + 1 >= unlocked and index + 1 < Catalog.LEVELS.size():
		unlocked = index + 2
		unlocked_new = true
	save_progress()
	progress_changed.emit()
	return {
		"new_best_time": new_best_time,
		"new_best_collected": new_best_collected,
		"best_time": float(rec["time"]),
		"best_collected": int(rec["collected"]),
		"unlocked_new": unlocked_new,
	}


func goto_menu() -> void:
	_reset_run()
	_switch_to(MENU_SCENE)


func goto_character_select() -> void:
	_reset_run()
	_switch_to(CHARACTER_SCENE)


func goto_level_select() -> void:
	_reset_run()
	_switch_to(SELECT_SCENE)


func set_paused(paused: bool) -> void:
	get_tree().paused = paused


func _reset_run() -> void:
	run_elapsed = 0.0
	has_checkpoint = false
	run_checkpoint = Vector2.ZERO


func _switch_to(path: String) -> void:
	if _switching:
		return
	_switching = true
	get_tree().paused = false
	call_deferred("_do_switch", path)


func _do_switch(path: String) -> void:
	_switching = false
	SceneTransition.play_switch(path)
