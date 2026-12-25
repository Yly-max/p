extends RefCounted
## 每日一关：按系统日期确定性抽取一关并可选水平镜像（物理完全对称，保证可解），
## 让玩家每天都有一份固定、可刷新最佳成绩的小目标。

const Catalog = preload("res://scripts/level/LevelCatalog.gd")


static func today_key() -> String:
	return Time.get_datetime_string_from_system(false, true).substr(0, 10)


static func yesterday_key() -> String:
	var dt := Time.get_datetime_dict_from_system(false)
	var unix := Time.get_unix_time_from_datetime_dict(dt) - 86400.0
	return Time.get_datetime_string_from_unix_time(unix, true).substr(0, 10)


static func hash_key(key: String) -> int:
	var h := 2166136261
	for i in range(key.length()):
		h = ((h ^ key.unicode_at(i)) * 16777619) & 0xFFFFFFFF
	return h


static func level_index(key: String) -> int:
	return hash_key(key) % Catalog.LEVELS.size()


static func is_mirror(key: String) -> bool:
	return (hash_key(key + "|mirror") % 2) == 0


static func build_daily_text(index: int, mirror: bool) -> String:
	var rec: Dictionary = Catalog.LEVELS[index]
	var f := FileAccess.open(str(rec["file"]), FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	text = text.replace("\r\n", "\n").replace("\r", "\n")
	if not mirror:
		return text
	var parts := text.split("---", false, 1)
	var header_lines := parts[0].strip_edges().split("\n")
	var grid_lines: Array = []
	for raw in parts[1].split("\n"):
		if raw.strip_edges() != "":
			grid_lines.append(raw)
	var width: int = str(grid_lines[0]).length()
	var out: Array = []
	for raw in header_lines:
		var line := raw.strip_edges()
		if line == "":
			continue
		var eq := line.find("=")
		var k := line.substr(0, eq)
		var v := line.substr(eq + 1)
		if k in ["platform", "hazard", "saw", "portal"]:
			var p := v.split(",")
			for ci in [0, 2]:
				if ci < p.size():
					p[ci] = str(width - 1 - int(str(p[ci])))
			out.append(k + "=" + ",".join(p))
		elif k == "name":
			out.append("name=" + v + " · 每日镜像")
		else:
			out.append(line)
	out.append("---")
	for row in grid_lines:
		var s := str(row)
		var rev := ""
		for i in range(s.length() - 1, -1, -1):
			rev += s[i]
		out.append(rev)
	return "\n".join(out) + "\n"
