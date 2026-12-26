extends RefCounted
## 每日签到纯逻辑数据层：日期运算、当前/最高连签、近 7 日窗口、补签卡规则、6 个累计里程碑与每日寄语。
## 规则说明：
## - 每日可签到一次；累计签到天数与已解锁奖励永久保留，断签不会清零累计。
## - 今日未签时，当前连签按「截至昨日的连续天数」显示；今日签后计入今天，跨日断签才归零。
## - 补签卡可补「最近 3 天（前 1~3 天）」中漏签的日子，每张卡补 1 天；补签后连签与里程碑同步重算。

const Daily = preload("res://scripts/data/DailyChallenge.gd")

const MAKEUP_WINDOW_DAYS := 3
const WEEK_DAYS := 7

# 6 个累计里程碑：颜色对 CL 沿用 Lucian #386 原色板，每个里程碑授予徽章与特殊奖励。
const MILESTONES := [
	{"id": "m1", "days": 1, "title_key": "ci_b1_name", "desc_key": "ci_b1_desc", "light": "#74C0FC", "dark": "#1C7ED6", "cards": 1, "char": ""},
	{"id": "m2", "days": 3, "title_key": "ci_b2_name", "desc_key": "ci_b2_desc", "light": "#FFA94D", "dark": "#E8590C", "cards": 1, "char": "reward_amber"},
	{"id": "m3", "days": 7, "title_key": "ci_b3_name", "desc_key": "ci_b3_desc", "light": "#B197FC", "dark": "#6741D9", "cards": 2, "char": ""},
	{"id": "m4", "days": 14, "title_key": "ci_b4_name", "desc_key": "ci_b4_desc", "light": "#63E6BE", "dark": "#0CA678", "cards": 1, "char": "reward_aurora"},
	{"id": "m5", "days": 21, "title_key": "ci_b5_name", "desc_key": "ci_b5_desc", "light": "#FF8787", "dark": "#E03131", "cards": 1, "char": "reward_crimson"},
	{"id": "m6", "days": 30, "title_key": "ci_b6_name", "desc_key": "ci_b6_desc", "light": "#FFE066", "dark": "#F08C00", "cards": 2, "char": "reward_lime"},
]

# 签到限定角色配色：按累计天数解锁，不改变角色造型，只改变配色与主题。
const REWARD_CHARACTERS := [
	{"id": "reward_amber", "color": Color("#D97706"), "name_key": "char_reward_amber_name", "tag_key": "char_reward_amber_tag", "unlock_days": 3},
	{"id": "reward_aurora", "color": Color("#06B6D4"), "name_key": "char_reward_aurora_name", "tag_key": "char_reward_aurora_tag", "unlock_days": 14},
	{"id": "reward_crimson", "color": Color("#C026D3"), "name_key": "char_reward_crimson_name", "tag_key": "char_reward_crimson_tag", "unlock_days": 21},
	{"id": "reward_lime", "color": Color("#84CC16"), "name_key": "char_reward_lime_name", "tag_key": "char_reward_lime_tag", "unlock_days": 30},
]


static func today_key() -> String:
	return Daily.today_key()


## 将 YYYY-MM-DD 转为自 1970-01-01 起的天数（纯整数公历算法，不受时区与夏令时影响）。
static func key_to_daynum(key: String) -> int:
	var p := key.split("-")
	if p.size() != 3 or key.length() != 10:
		return 0
	var y := int(p[0])
	var m := int(p[1])
	var d := int(p[2])
	if y < 1970 or m < 1 or m > 12 or d < 1 or d > 31:
		return 0
	if m <= 2:
		y -= 1
	var era := int(y / 400.0)
	var yoe := y - era * 400
	var mp := m + (-3 if m > 2 else 9)
	var doy := int((153 * mp + 2) / 5) + d - 1
	var doe := yoe * 365 + yoe / 4 - yoe / 100 + doy
	return era * 146097 + doe - 719468


static func daynum_to_key(z0: int) -> String:
	var z := z0 + 719468
	var era := int(z / 146097.0)
	var doe := z - era * 146097
	var yoe := (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
	var y := yoe + era * 400
	var doy := doe - (365 * yoe + yoe / 4 - yoe / 100)
	var mp := (5 * doy + 2) / 153
	var d := doy - (153 * mp + 2) / 5 + 1
	var m := mp + (3 if mp < 10 else -9)
	if m <= 2:
		y += 1
	return "%04d-%02d-%02d" % [y, m, d]


static func offset_key(key: String, delta_days: int) -> String:
	return daynum_to_key(key_to_daynum(key) + delta_days)


static func days_between(from_key: String, to_key: String) -> int:
	return key_to_daynum(to_key) - key_to_daynum(from_key)


static func is_valid_key(key: String) -> bool:
	if key.length() != 10:
		return false
	return daynum_to_key(key_to_daynum(key)) == key


static func normalize_dates(raw) -> Dictionary:
	var out := {}
	if raw is Dictionary:
		for k in raw.keys():
			var s := str(k)
			if is_valid_key(s):
				out[s] = true
	elif raw is Array:
		for item in raw:
			var s := str(item)
			if is_valid_key(s):
				out[s] = true
	return out


static func sorted_keys(dates: Dictionary) -> Array:
	var arr: Array = []
	for k in dates.keys():
		arr.append(str(k))
	arr.sort()
	return arr


## 当前连签：今日已签则算到今日；今日未签则算到昨日（给玩家留足今日打卡时间）。
static func current_streak(dates: Dictionary, today: String) -> int:
	var cursor := today
	if not dates.has(cursor):
		cursor = offset_key(today, -1)
	var n := 0
	while dates.has(cursor):
		n += 1
		cursor = offset_key(cursor, -1)
	return n


static func best_streak(dates: Dictionary) -> int:
	var keys := sorted_keys(dates)
	var best := 0
	var run := 0
	var prev := ""
	for k in keys:
		if prev != "" and days_between(prev, str(k)) == 1:
			run += 1
		else:
			run = 1
		best = maxi(best, run)
		prev = str(k)
	return best


## 最近 7 天（6 天前 → 今天）的格子数据。
static func week_slots(dates: Dictionary, today: String, makeup_cards: int) -> Array:
	var out: Array = []
	for ago in range(6, -1, -1):
		var key := offset_key(today, -ago)
		var checked := dates.has(key)
		var can_makeup := (not checked) and ago >= 1 and ago <= MAKEUP_WINDOW_DAYS and makeup_cards > 0
		out.append({
			"key": key,
			"ago": ago,
			"checked": checked,
			"is_today": ago == 0,
			"can_makeup": can_makeup,
		})
	return out


static func has_any_makeup_target(dates: Dictionary, today: String) -> bool:
	for ago in range(1, MAKEUP_WINDOW_DAYS + 1):
		if not dates.has(offset_key(today, -ago)):
			return true
	return false


## 指定日期是否可用补签卡补签。
static func can_makeup(dates: Dictionary, makeup_cards: int, key: String, today: String) -> bool:
	if makeup_cards <= 0 or dates.has(key) or not is_valid_key(key):
		return false
	var ago := days_between(key, today)
	return ago >= 1 and ago <= MAKEUP_WINDOW_DAYS


## 徽章解锁日期：第 N 天累计签到那天即为第 N 个里程碑达成日。
static func unlocked_badge_date(dates: Dictionary, threshold: int) -> String:
	var keys := sorted_keys(dates)
	if keys.size() < threshold or threshold < 1:
		return ""
	return str(keys[threshold - 1]).replace("-", ".")


## 当前角色是否已解锁（默认 8 角色直接可用，签到限定角色按累计天数解锁）。
static func is_reward_char(id: String) -> bool:
	for c in REWARD_CHARACTERS:
		if str(c["id"]) == id:
			return true
	return false


static func reward_char_unlock_days(id: String) -> int:
	for c in REWARD_CHARACTERS:
		if str(c["id"]) == id:
			return int(c["unlock_days"])
	return 0


static func unlocked_reward_char_ids(total_days: int) -> Array:
	var out: Array = []
	for c in REWARD_CHARACTERS:
		if total_days >= int(c["unlock_days"]):
			out.append(str(c["id"]))
	return out


## 每日寄语：按日期哈希稳定抽取，签到成功后作为当天赠礼展示。
static func daily_whisper_key(today: String) -> String:
	return "ci_whisper_%d" % (Daily.hash_key(today + "|whisper") % 14)
