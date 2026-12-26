extends Node
## 全局流程与存档管理：关卡选择、死亡复活、计时、星级、连胜、寄语解锁、每日挑战与场景切换。

const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const Characters = preload("res://scripts/data/CharacterCatalog.gd")
const UiPalette = preload("res://scripts/ui/UiKit.gd")
const Daily = preload("res://scripts/data/DailyChallenge.gd")
const CheckIn = preload("res://scripts/data/CheckInData.gd")

signal progress_changed
signal settings_changed
signal theme_changed
signal checkin_changed

const DEFAULT_SAVE_PATH := "user://save.cfg"
const MENU_SCENE := "res://scenes/MainMenu.tscn"
const SELECT_SCENE := "res://scenes/LevelSelect.tscn"
const CHARACTER_SCENE := "res://scenes/CharacterSelect.tscn"
const JOURNAL_SCENE := "res://scenes/WhisperJournal.tscn"
const CHECKIN_SCENE := "res://scenes/CheckIn.tscn"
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
var stars: Dictionary = {}  # int 关卡索引 -> int 0..3
var current_level_index: int = 0
var run_elapsed: float = 0.0
var run_deaths: int = 0
var run_checkpoint: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false
var persistence_enabled: bool = true
var auto_respawn_enabled: bool = true
var save_path: String = DEFAULT_SAVE_PATH
var touch_mode: String = "auto"
var language: String = "zh_CN"
var key_bindings: Dictionary = {}
var rebinding_action: String = ""
var character_id: String = "orange"
var character_colors: Dictionary = {}

var streak: int = 0
var best_streak: int = 0
var daily_mode: bool = false
var daily_path: String = ""
var daily_index: int = 0
var daily_record: Dictionary = {}
var checkin_dates: Dictionary = {}   # "YYYY-MM-DD" -> true
var makeup_cards: int = 0            # 补签卡数量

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


func is_character_unlocked(id: String) -> bool:
	if not Characters.has_id(id):
		return false
	if not CheckIn.is_reward_char(id):
		return true
	return checkin_total_days() >= CheckIn.reward_char_unlock_days(id)


func set_character(id: String) -> void:
	if not is_character_unlocked(id):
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
	stars.clear()
	streak = 0
	best_streak = 0
	daily_record.clear()
	checkin_dates.clear()
	makeup_cards = 0
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return
	unlocked = clampi(int(cfg.get_value("progress", "unlocked", 1)), 1, Catalog.LEVELS.size())
	streak = maxi(0, int(cfg.get_value("progress", "streak", 0)))
	best_streak = maxi(0, int(cfg.get_value("progress", "best_streak", 0)))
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
	checkin_dates = CheckIn.normalize_dates(cfg.get_value("checkin", "dates", {}))
	makeup_cards = maxi(0, int(cfg.get_value("checkin", "makeup_cards", 0)))
	if not is_character_unlocked(character_id):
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
	var saved_daily = cfg.get_value("daily", "record", {})
	if saved_daily is Dictionary:
		daily_record = saved_daily.duplicate(true)
	for i in range(Catalog.LEVELS.size()):
		var rec := {}
		var time_key := "time_%d" % i
		var collected_key := "collected_%d" % i
		var star_key := "stars_%d" % i
		if cfg.has_section_key("best", time_key):
			rec["time"] = float(cfg.get_value("best", time_key, 0.0))
		if cfg.has_section_key("best", collected_key):
			rec["collected"] = int(cfg.get_value("best", collected_key, 0))
		if not rec.is_empty():
			best[i] = rec
		if cfg.has_section_key("best", star_key):
			stars[i] = clampi(int(cfg.get_value("best", star_key, 0)), 0, 3)


func save_progress() -> void:
	if not persistence_enabled:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked", unlocked)
	cfg.set_value("progress", "streak", streak)
	cfg.set_value("progress", "best_streak", best_streak)
	cfg.set_value("settings", "touch_mode", touch_mode)
	cfg.set_value("settings", "language", language)
	cfg.set_value("settings", "key_bindings", key_bindings)
	cfg.set_value("character", "id", character_id)
	var color_map := {}
	for key in character_colors.keys():
		color_map[str(key)] = character_colors[key]
	cfg.set_value("character", "colors", color_map)
	if not daily_record.is_empty():
		cfg.set_value("daily", "record", daily_record)
	var date_list := CheckIn.sorted_keys(checkin_dates)
	cfg.set_value("checkin", "dates", date_list)
	cfg.set_value("checkin", "makeup_cards", makeup_cards)
	for i in range(Catalog.LEVELS.size()):
		var rec: Dictionary = best.get(i, {})
		if rec.has("time"):
			cfg.set_value("best", "time_%d" % i, float(rec["time"]))
		if rec.has("collected"):
			cfg.set_value("best", "collected_%d" % i, int(rec["collected"]))
		if stars.has(i):
			cfg.set_value("best", "stars_%d" % i, int(stars[i]))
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


func get_stars(index: int) -> int:
	return clampi(int(stars.get(index, 0)), 0, 3)


func get_total_stars() -> int:
	var total := 0
	for i in range(Catalog.LEVELS.size()):
		total += get_stars(i)
	return total


func get_total_collected() -> int:
	var total := 0
	for i in range(Catalog.LEVELS.size()):
		total += get_best_collected(i)
	return total


func is_whisper_unlocked(index: int) -> bool:
	return best.has(index)


func chapter_cleared_count(chapter: int) -> int:
	var idxs: Array = Catalog.chapter_indices(chapter)
	var n := 0
	for i in idxs:
		if best.has(int(i)):
			n += 1
	return n


func is_chapter_complete(chapter: int) -> bool:
	return chapter_cleared_count(chapter) >= Catalog.LEVELS_PER_CHAPTER


func next_unplayed_index() -> int:
	for i in range(Catalog.LEVELS.size()):
		if not best.has(i) and i < unlocked:
			return i
	return clampi(unlocked - 1, 0, Catalog.LEVELS.size() - 1)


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
	daily_mode = false
	daily_path = ""
	current_level_index = index
	_reset_run()
	_switch_to(LEVEL_SCENE)


func retry_level() -> void:
	_reset_run()
	_switch_to(LEVEL_SCENE)


func respawn_at_checkpoint() -> void:
	_switch_to(LEVEL_SCENE)


func set_checkpoint(pos: Vector2) -> void:
	has_checkpoint = true
	run_checkpoint = pos


func register_death() -> void:
	run_deaths += 1
	streak = 0


func level_file_for_current() -> String:
	if daily_mode and daily_path != "":
		return daily_path
	return str(Catalog.LEVELS[clampi(current_level_index, 0, Catalog.LEVELS.size() - 1)]["file"])


func complete_level(index: int, elapsed: float, collected: int, deaths: int = 0) -> Dictionary:
	if daily_mode:
		return _complete_daily(elapsed, collected)
	var old: Dictionary = best.get(index, {})
	var old_time := float(old.get("time", -1.0))
	var old_collected := int(old.get("collected", 0))
	var new_best_time := old_time < 0.0 or elapsed < old_time
	var new_best_collected := collected > old_collected
	var par := float(Catalog.LEVELS[index].get("par", 20.0))
	var earned_stars := 1
	if collected >= 3:
		earned_stars += 1
	if deaths == 0 and elapsed <= par:
		earned_stars += 1
	stars[index] = maxi(get_stars(index), earned_stars)
	var rec := {
		"time": elapsed if new_best_time else old_time,
		"collected": maxi(old_collected, collected),
	}
	best[index] = rec

	if deaths == 0:
		streak += 1
		best_streak = maxi(best_streak, streak)
	else:
		streak = 0

	var unlocked_new := false
	if index + 1 >= unlocked and index + 1 < Catalog.LEVELS.size():
		unlocked = index + 2
		unlocked_new = true
	var ch := int(Catalog.LEVELS[index].get("chapter", 0))
	var chapter_complete := is_chapter_complete(ch)
	save_progress()
	progress_changed.emit()
	return {
		"new_best_time": new_best_time,
		"new_best_collected": new_best_collected,
		"best_time": float(rec["time"]),
		"best_collected": int(rec["collected"]),
		"unlocked_new": unlocked_new,
		"stars": earned_stars,
		"best_stars": get_stars(index),
		"streak": streak,
		"chapter": ch,
		"chapter_complete": chapter_complete,
		"par": par,
		"deaths": deaths,
	}


func start_daily() -> void:
	var key := Daily.today_key()
	var idx := Daily.level_index(key)
	var mirror := Daily.is_mirror(key)
	var text := Daily.build_daily_text(idx, mirror)
	daily_path = "user://daily_%s.txt" % key
	var f := FileAccess.open(daily_path, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()
	daily_mode = true
	daily_index = idx
	current_level_index = idx
	_reset_run()
	_switch_to(LEVEL_SCENE)


func _complete_daily(elapsed: float, collected: int) -> Dictionary:
	var key := Daily.today_key()
	var old_date := str(daily_record.get("date", ""))
	var days := int(daily_record.get("days", 0))
	if old_date != key:
		if old_date == Daily.yesterday_key():
			days += 1
		else:
			days = 1
	var old_time := float(daily_record.get("time", -1.0))
	var new_best := old_date != key or old_time < 0.0 or elapsed < old_time
	daily_record = {
		"date": key,
		"time": elapsed if new_best else old_time,
		"collected": maxi(int(daily_record.get("collected", 0)) if old_date == key else 0, collected),
		"days": days,
	}
	save_progress()
	progress_changed.emit()
	return {
		"daily": true,
		"daily_date": key,
		"daily_days": days,
		"new_best_time": new_best,
		"best_time": float(daily_record["time"]),
		"collected": collected,
		"streak": streak,
		"stars": 3 if collected >= 3 else 2,
		"has_next": false,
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


func goto_journal() -> void:
	_reset_run()
	_switch_to(JOURNAL_SCENE)


func goto_checkin() -> void:
	_reset_run()
	_switch_to(CHECKIN_SCENE)


# ---------------------------------------------------------------------------
# 每日签到与补签
# ---------------------------------------------------------------------------

func checkin_total_days() -> int:
	return checkin_dates.size()


func checkin_current_streak(today: String = "") -> int:
	if today == "":
		today = CheckIn.today_key()
	return CheckIn.current_streak(checkin_dates, today)


func checkin_best_streak() -> int:
	return CheckIn.best_streak(checkin_dates)


func is_checked_in(key: String = "") -> bool:
	if key == "":
		key = CheckIn.today_key()
	return checkin_dates.has(key)


func can_checkin_today() -> bool:
	return not checkin_dates.has(CheckIn.today_key())


func can_makeup(key: String, today: String = "") -> bool:
	if today == "":
		today = CheckIn.today_key()
	return CheckIn.can_makeup(checkin_dates, makeup_cards, key, today)


func checkin_week_slots() -> Array:
	return CheckIn.week_slots(checkin_dates, CheckIn.today_key(), makeup_cards)


func is_badge_unlocked(milestone_index: int) -> bool:
	if milestone_index < 0 or milestone_index >= CheckIn.MILESTONES.size():
		return false
	return checkin_total_days() >= int(CheckIn.MILESTONES[milestone_index]["days"])


## 执行签到（key 为空 = 今日签到；指定过去日期 = 使用补签卡补签）。
## 返回 ok / reason / date / makeup / streak / total_days / new_milestones / new_cards / unlocked_chars。
func do_checkin(key: String = "") -> Dictionary:
	var today := CheckIn.today_key()
	var target := today if key == "" else key
	if target == today:
		if checkin_dates.has(target):
			return {"ok": false, "reason": "already", "date": target}
	elif not CheckIn.can_makeup(checkin_dates, makeup_cards, target, today):
		return {"ok": false, "reason": "cannot_makeup", "date": target}
	else:
		makeup_cards -= 1

	var before_total := checkin_total_days()
	var before_chars := CheckIn.unlocked_reward_char_ids(before_total)
	checkin_dates[target] = true
	var after_total := checkin_total_days()

	var new_milestones: Array = []
	var new_cards := 0
	for m in CheckIn.MILESTONES:
		var need := int(m["days"])
		if need > before_total and need <= after_total:
			new_milestones.append(m)
			makeup_cards += int(m["cards"])
			new_cards += int(m["cards"])

	var after_chars := CheckIn.unlocked_reward_char_ids(after_total)
	var unlocked_chars: Array = []
	for cid in after_chars:
		if not before_chars.has(cid):
			unlocked_chars.append(cid)

	save_progress()
	checkin_changed.emit()
	progress_changed.emit()
	return {
		"ok": true,
		"date": target,
		"makeup": target != today,
		"streak": checkin_current_streak(today),
		"total_days": after_total,
		"new_milestones": new_milestones,
		"new_cards": new_cards,
		"unlocked_chars": unlocked_chars,
		"whisper_key": CheckIn.daily_whisper_key(today),
	}


func set_paused(paused: bool) -> void:
	get_tree().paused = paused


func _reset_run() -> void:
	run_elapsed = 0.0
	run_deaths = 0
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
