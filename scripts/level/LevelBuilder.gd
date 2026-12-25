extends RefCounted
## 关卡文本解析、校验与场景组装。
## 文本格式：头部键值对 + "---" + 字符网格；移动平台用 platform=x1,y1,x2,y2,speed 指令定义。

const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const SolidBlock = preload("res://scripts/level/SolidBlock.gd")
const TrackDots = preload("res://scripts/level/TrackDots.gd")

const HAZARD_SCENE = preload("res://scenes/objects/Hazard.tscn")
const COLLECTIBLE_SCENE = preload("res://scenes/objects/Collectible.tscn")
const SPRING_SCENE = preload("res://scenes/objects/Spring.tscn")
const PLATFORM_SCENE = preload("res://scenes/objects/MovingPlatform.tscn")
const BREAKABLE_SCENE = preload("res://scenes/objects/BreakableBlock.tscn")
const CHECKPOINT_SCENE = preload("res://scenes/objects/Checkpoint.tscn")
const ONEWAY_SCENE = preload("res://scenes/objects/OneWayPlatform.tscn")
const GOAL_SCENE = preload("res://scenes/objects/Goal.tscn")
const MOVING_HAZARD_SCENE = preload("res://scenes/objects/MovingHazard.tscn")
const GEAR_SAW_SCENE = preload("res://scenes/objects/GearSaw.tscn")
const PORTAL_SCENE = preload("res://scenes/objects/Portal.tscn")
const SWITCH_SCENE = preload("res://scenes/objects/SwitchPlate.tscn")
const GATE_SCENE = preload("res://scenes/objects/Gate.tscn")
const ICE_SCENE = preload("res://scenes/objects/IceBlock.tscn")

const TILE := 40
const ALLOWED := ".#=PGC^SBKXEDI"
const REQUIRED_COLLECTIBLES := 3
const MIN_SIZE := 8


# ---------------------------------------------------------------------------
# 解析与校验
# ---------------------------------------------------------------------------

static func parse_level(path: String) -> Dictionary:
	var result := {
		"ok": false,
		"errors": [],
		"path": path,
		"name": "",
		"theme": "cream",
		"rows": [],
		"width": 0,
		"height": 0,
		"spawn_cell": Vector2i(-1, -1),
		"goal_cell": Vector2i(-1, -1),
		"collectible_cells": [],
		"checkpoint_cells": [],
		"spring_cells": [],
		"hazard_cells": [],
		"breakable_cells": [],
		"oneway_cells": [],
		"platforms": [],
		"hazards": [],
		"portals": [],
		"saws": [],
		"saw_cells": [],
		"switch_cells": [],
		"gate_cells": [],
		"ice_cells": [],
	}

	if not FileAccess.file_exists(path):
		result["errors"].append("找不到关卡文件：%s" % path)
		return result
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		result["errors"].append("无法打开关卡文件：%s" % path)
		return result
	var text := file.get_as_text()
	file.close()
	text = text.replace("\r\n", "\n").replace("\r", "\n")
	var lines := text.split("\n")

	var sep_index := -1
	for i in range(lines.size()):
		if lines[i].strip_edges() == "---":
			sep_index = i
			break
	if sep_index == -1:
		result["errors"].append("缺少 --- 分隔线")
		return result

	var platform_directives: Array = []
	var hazard_directives: Array = []
	var portal_directives: Array = []
	var saw_directives: Array = []
	for i in range(sep_index):
		var line := lines[i].strip_edges()
		if line == "" or line.begins_with("#"):
			continue
		var eq := line.find("=")
		if eq <= 0:
			result["errors"].append("头部第 %d 行格式错误：%s" % [i + 1, line])
			continue
		var key := line.substr(0, eq).strip_edges()
		var value := line.substr(eq + 1).strip_edges()
		match key:
			"name":
				result["name"] = value
			"theme":
				result["theme"] = value
			"platform":
				platform_directives.append(value)
			"hazard":
				hazard_directives.append(value)
			"portal":
				portal_directives.append(value)
			"saw":
				saw_directives.append(value)
			_:
				result["errors"].append("未知头部字段：%s" % key)

	var grid: Array = []
	for i in range(sep_index + 1, lines.size()):
		var raw: String = lines[i]
		if raw.strip_edges() == "":
			continue
		grid.append(raw)

	if grid.size() < MIN_SIZE:
		result["errors"].append("关卡至少需要 %d 行，当前 %d 行" % [MIN_SIZE, grid.size()])
		return result
	var width: int = grid[0].length()
	if width < MIN_SIZE:
		result["errors"].append("关卡至少需要 %d 列，当前 %d 列" % [MIN_SIZE, width])
		return result

	var errors: Array = result["errors"]
	for y in range(grid.size()):
		var row: String = grid[y]
		if row.length() != width:
			errors.append("第 %d 行长度为 %d，应为 %d" % [y + 1, row.length(), width])
			continue
		for x in range(width):
			if not ALLOWED.contains(row[x]):
				errors.append("第 %d 行第 %d 列出现非法字符 '%s'" % [y + 1, x + 1, row[x]])
	if not errors.is_empty():
		return result

	result["rows"] = grid
	result["width"] = width
	result["height"] = grid.size()

	# 扫描符号
	var spawn_cells: Array = []
	var goal_cells: Array = []
	var collectible_cells: Array = []
	var checkpoint_cells: Array = []
	var spring_cells: Array = []
	var hazard_cells: Array = []
	var breakable_cells: Array = []
	var oneway_cells: Array = []
	var saw_cells: Array = []
	var switch_cells: Array = []
	var gate_cells: Array = []
	var ice_cells: Array = []
	for y in range(grid.size()):
		var row: String = grid[y]
		for x in range(width):
			var ch := row[x]
			var cell := Vector2i(x, y)
			match ch:
				"P":
					spawn_cells.append(cell)
				"G":
					goal_cells.append(cell)
				"C":
					collectible_cells.append(cell)
				"K":
					checkpoint_cells.append(cell)
				"S":
					spring_cells.append(cell)
				"^":
					hazard_cells.append(cell)
				"B":
					breakable_cells.append(cell)
				"=":
					oneway_cells.append(cell)
				"X":
					saw_cells.append(cell)
				"E":
					switch_cells.append(cell)
				"D":
					gate_cells.append(cell)
				"I":
					ice_cells.append(cell)

	if spawn_cells.size() != 1:
		errors.append("出生点 P 必须恰好 1 个，当前 %d 个" % spawn_cells.size())
	if goal_cells.size() != 1:
		errors.append("终点 G 必须恰好 1 个，当前 %d 个" % goal_cells.size())
	if collectible_cells.size() != REQUIRED_COLLECTIBLES:
		errors.append("收集品 C 必须恰好 %d 个，当前 %d 个" % [REQUIRED_COLLECTIBLES, collectible_cells.size()])

	# 解析移动平台指令
	var platforms: Array = []
	for raw in platform_directives:
		var parts: PackedStringArray = str(raw).split(",")
		if parts.size() != 5:
			errors.append("platform 指令需要 5 个参数 x1,y1,x2,y2,speed：%s" % raw)
			continue
		var valid := true
		for idx in range(4):
			if not parts[idx].strip_edges().is_valid_int():
				valid = false
		if not parts[4].strip_edges().is_valid_float():
			valid = false
		if not valid:
			errors.append("platform 指令参数不是有效数字：%s" % raw)
			continue
		var fx := parts[0].strip_edges().to_int()
		var fy := parts[1].strip_edges().to_int()
		var tx := parts[2].strip_edges().to_int()
		var ty := parts[3].strip_edges().to_int()
		var speed := parts[4].strip_edges().to_float()
		if fx < 0 or fx >= width or tx < 0 or tx >= width or fy < 0 or fy >= grid.size() or ty < 0 or ty >= grid.size():
			errors.append("platform 端点越界：%s" % raw)
			continue
		if speed < 30.0 or speed > 200.0:
			errors.append("platform 速度需在 30–200 之间：%s" % raw)
			continue
		if fx == tx and fy == ty:
			errors.append("platform 起点与终点不能相同：%s" % raw)
			continue
		if grid[fy][fx] != "." or grid[ty][tx] != ".":
			errors.append("platform 起点与终点必须为空气格：%s" % raw)
			continue
		platforms.append({"from_cell": Vector2i(fx, fy), "to_cell": Vector2i(tx, ty), "speed": speed})
	result["platforms"] = platforms

	# 解析移动危险块指令
	var mv_hazards: Array = []
	for raw in hazard_directives:
		var parts: PackedStringArray = str(raw).split(",")
		if parts.size() != 5:
			errors.append("hazard 指令需要 5 个参数 x1,y1,x2,y2,speed：%s" % raw)
			continue
		var valid := true
		for idx in range(4):
			if not parts[idx].strip_edges().is_valid_int():
				valid = false
		if not parts[4].strip_edges().is_valid_float():
			valid = false
		if not valid:
			errors.append("hazard 指令参数不是有效数字：%s" % raw)
			continue
		var fx := parts[0].strip_edges().to_int()
		var fy := parts[1].strip_edges().to_int()
		var tx := parts[2].strip_edges().to_int()
		var ty := parts[3].strip_edges().to_int()
		var hspeed := parts[4].strip_edges().to_float()
		if fx < 0 or fx >= width or tx < 0 or tx >= width or fy < 0 or fy >= grid.size() or ty < 0 or ty >= grid.size():
			errors.append("hazard 端点越界：%s" % raw)
			continue
		if hspeed < 20.0 or hspeed > 160.0:
			errors.append("hazard 速度需在 20–160 之间：%s" % raw)
			continue
		if fx == tx and fy == ty:
			errors.append("hazard 起点与终点不能相同：%s" % raw)
			continue
		if grid[fy][fx] != "." or grid[ty][tx] != ".":
			errors.append("hazard 起点与终点必须为空气格：%s" % raw)
			continue
		mv_hazards.append({"from_cell": Vector2i(fx, fy), "to_cell": Vector2i(tx, ty), "speed": hspeed})
	result["hazards"] = mv_hazards

	# 解析传送门指令（双向成对）
	var portals: Array = []
	for raw in portal_directives:
		var parts: PackedStringArray = str(raw).split(",")
		if parts.size() != 4:
			errors.append("portal 指令需要 4 个参数 x1,y1,x2,y2：%s" % raw)
			continue
		var valid := true
		for idx in range(4):
			if not parts[idx].strip_edges().is_valid_int():
				valid = false
		if not valid:
			errors.append("portal 指令参数不是有效整数：%s" % raw)
			continue
		var ax := parts[0].strip_edges().to_int()
		var ay := parts[1].strip_edges().to_int()
		var bx := parts[2].strip_edges().to_int()
		var by := parts[3].strip_edges().to_int()
		if ax < 0 or ax >= width or bx < 0 or bx >= width or ay < 0 or ay >= grid.size() or by < 0 or by >= grid.size():
			errors.append("portal 端点越界：%s" % raw)
			continue
		if ax == bx and ay == by:
			errors.append("portal 两端不能相同：%s" % raw)
			continue
		if grid[ay][ax] != "." or grid[by][bx] != ".":
			errors.append("portal 端点必须为空气格：%s" % raw)
			continue
		portals.append({"a": Vector2i(ax, ay), "b": Vector2i(bx, by), "pair": portals.size()})
	result["portals"] = portals

	# 解析移动齿轮锯指令
	var saws: Array = []
	for raw in saw_directives:
		var parts: PackedStringArray = str(raw).split(",")
		if parts.size() != 5:
			errors.append("saw 指令需要 5 个参数 x1,y1,x2,y2,speed：%s" % raw)
			continue
		var valid := true
		for idx in range(4):
			if not parts[idx].strip_edges().is_valid_int():
				valid = false
		if not parts[4].strip_edges().is_valid_float():
			valid = false
		if not valid:
			errors.append("saw 指令参数不是有效数字：%s" % raw)
			continue
		var fx := parts[0].strip_edges().to_int()
		var fy := parts[1].strip_edges().to_int()
		var tx := parts[2].strip_edges().to_int()
		var ty := parts[3].strip_edges().to_int()
		var sspd := parts[4].strip_edges().to_float()
		if fx < 0 or fx >= width or tx < 0 or tx >= width or fy < 0 or fy >= grid.size() or ty < 0 or ty >= grid.size():
			errors.append("saw 端点越界：%s" % raw)
			continue
		if sspd < 20.0 or sspd > 160.0:
			errors.append("saw 速度需在 20–160 之间：%s" % raw)
			continue
		if fx == tx and fy == ty:
			errors.append("saw 起点与终点不能相同：%s" % raw)
			continue
		if grid[fy][fx] != "." or grid[ty][tx] != ".":
			errors.append("saw 端点必须为空气格：%s" % raw)
			continue
		saws.append({"from_cell": Vector2i(fx, fy), "to_cell": Vector2i(tx, ty), "speed": sspd})
	result["saws"] = saws

	# 支撑检查
	if spawn_cells.size() == 1:
		var spawn_cell: Vector2i = spawn_cells[0]
		result["spawn_cell"] = spawn_cell
		if not _cell_is_solid(spawn_cell + Vector2i(0, 1), grid):
			errors.append("出生点 P 位于 (%d,%d)，其下方必须是实心地形" % [spawn_cell.x, spawn_cell.y])
	if goal_cells.size() == 1:
		result["goal_cell"] = goal_cells[0]
	for item in [["G", goal_cells], ["S", spring_cells], ["K", checkpoint_cells]]:
		var symbol: String = item[0]
		var cells: Array = item[1]
		for cell in cells:
			if not _is_supported(cell, grid, platforms):
				errors.append("符号 %s 位于 (%d,%d)，下方 1 格内缺少实心地形或移动平台路径" % [symbol, cell.x, cell.y])

	result["collectible_cells"] = collectible_cells
	result["checkpoint_cells"] = checkpoint_cells
	result["spring_cells"] = spring_cells
	result["hazard_cells"] = hazard_cells
	result["breakable_cells"] = breakable_cells
	result["oneway_cells"] = oneway_cells
	result["saw_cells"] = saw_cells
	result["switch_cells"] = switch_cells
	result["gate_cells"] = gate_cells
	result["ice_cells"] = ice_cells
	result["ok"] = errors.is_empty()
	return result


static func _cell_is_solid(cell: Vector2i, grid: Array) -> bool:
	if cell.y < 0 or cell.y >= grid.size():
		return false
	var row: String = grid[cell.y]
	if cell.x < 0 or cell.x >= row.length():
		return false
	return row[cell.x] == "#" or row[cell.x] == "I"


static func _is_supported(cell: Vector2i, grid: Array, platforms: Array) -> bool:
	var below := cell + Vector2i(0, 1)
	if _cell_is_solid(below, grid):
		return true
	var brow: String = grid[below.y][below.x] if below.y >= 0 and below.y < grid.size() and below.x >= 0 and below.x < grid[below.y].length() else "."
	if brow == "=" or brow == "B" or brow == "D":
		return true
	for p in platforms:
		var a: Vector2i = p["from_cell"]
		var b: Vector2i = p["to_cell"]
		if a.y == b.y:
			if below.y == a.y and below.x >= mini(a.x, b.x) - 1 and below.x <= maxi(a.x, b.x) + 1:
				return true
		else:
			if absi(below.x - a.x) <= 1 and below.y >= mini(a.y, b.y) and below.y <= maxi(a.y, b.y):
				return true
	return false


# ---------------------------------------------------------------------------
# 坐标换算
# ---------------------------------------------------------------------------

static func cell_center(cell: Vector2i) -> Vector2:
	return Vector2((cell.x + 0.5) * TILE, (cell.y + 0.5) * TILE)


static func cell_bottom_center(cell: Vector2i) -> Vector2:
	return Vector2((cell.x + 0.5) * TILE, (cell.y + 1) * TILE)


static func spawn_position(cell: Vector2i) -> Vector2:
	return Vector2((cell.x + 0.5) * TILE, (cell.y + 1) * TILE - Catalog.PLAYER_HALF)


# ---------------------------------------------------------------------------
# 构建场景节点
# ---------------------------------------------------------------------------

static func build(data: Dictionary, solids_parent: Node, entities_parent: Node) -> Dictionary:
	var grid: Array = data["rows"]
	var width: int = data["width"]
	var height: int = data["height"]
	var out := {
		"spawn_position": spawn_position(data["spawn_cell"]),
		"world_size": Vector2(width * TILE, height * TILE),
		"collectibles": [],
		"checkpoints": [],
		"hazards": [],
		"springs": [],
		"breakables": [],
		"oneway": [],
		"platforms": [],
		"moving_hazards": [],
		"portals": [],
		"saws": [],
		"switches": [],
		"gates": [],
		"goal": null,
		"solid_count": 0,
	}

	# 合并实心地形
	var rects := _merge_solids(grid, width, height)
	for rect in rects:
		var block = SolidBlock.new()
		block.configure(Vector2(rect.size.x * TILE, rect.size.y * TILE), true)
		block.position = Vector2((rect.position.x + rect.size.x * 0.5) * TILE, (rect.position.y + rect.size.y * 0.5) * TILE)
		solids_parent.add_child(block)
	out["solid_count"] = rects.size()

	# 实例化网格对象
	for y in range(height):
		var row: String = grid[y]
		for x in range(width):
			var ch := row[x]
			var cell := Vector2i(x, y)
			match ch:
				"G":
					var goal: Node2D = GOAL_SCENE.instantiate()
					goal.position = cell_bottom_center(cell)
					entities_parent.add_child(goal)
					out["goal"] = goal
				"C":
					var col: Node2D = COLLECTIBLE_SCENE.instantiate()
					col.position = cell_center(cell)
					entities_parent.add_child(col)
					out["collectibles"].append(col)
				"^":
					var haz: Node2D = HAZARD_SCENE.instantiate()
					haz.position = cell_center(cell)
					entities_parent.add_child(haz)
					out["hazards"].append(haz)
				"S":
					var spring: Node2D = SPRING_SCENE.instantiate()
					spring.position = cell_bottom_center(cell)
					entities_parent.add_child(spring)
					out["springs"].append(spring)
				"B":
					var brk: Node2D = BREAKABLE_SCENE.instantiate()
					brk.position = cell_center(cell)
					entities_parent.add_child(brk)
					out["breakables"].append(brk)
				"K":
					var cp: Node2D = CHECKPOINT_SCENE.instantiate()
					cp.position = cell_bottom_center(cell)
					entities_parent.add_child(cp)
					out["checkpoints"].append(cp)
				"=":
					var ow: Node2D = ONEWAY_SCENE.instantiate()
					ow.position = Vector2((x + 0.5) * TILE, y * TILE)
					entities_parent.add_child(ow)
					out["oneway"].append(ow)
				"X":
					var saw: Node2D = GEAR_SAW_SCENE.instantiate()
					saw.set("from_pos", cell_center(cell))
					saw.set("to_pos", cell_center(cell))
					saw.set("speed", 0.0)
					saw.position = cell_center(cell)
					entities_parent.add_child(saw)
					out["saws"].append(saw)
				"E":
					var sw: Node2D = SWITCH_SCENE.instantiate()
					sw.position = cell_bottom_center(cell)
					entities_parent.add_child(sw)
					out["switches"].append(sw)
				"D":
					var gate: Node2D = GATE_SCENE.instantiate()
					gate.position = cell_center(cell)
					entities_parent.add_child(gate)
					out["gates"].append(gate)
				"I":
					var ice: Node2D = ICE_SCENE.instantiate()
					ice.call("configure", Vector2(TILE, TILE))
					ice.position = cell_center(cell)
					solids_parent.add_child(ice)

	# 移动平台与轨迹提示
	for p in data["platforms"]:
		var from_world := cell_center(p["from_cell"])
		var to_world := cell_center(p["to_cell"])
		var track = TrackDots.new()
		track.configure(from_world, to_world)
		track.z_index = -1
		solids_parent.add_child(track)

		var plat: Node2D = PLATFORM_SCENE.instantiate()
		plat.set("from_pos", from_world)
		plat.set("to_pos", to_world)
		plat.set("speed", float(p["speed"]))
		plat.position = from_world
		entities_parent.add_child(plat)
		out["platforms"].append(plat)

	# 巡逻危险块
	for h in data.get("hazards", []):
		var hfrom := cell_center(h["from_cell"])
		var hto := cell_center(h["to_cell"])
		var mh: Area2D = MOVING_HAZARD_SCENE.instantiate()
		mh.set("from_pos", hfrom)
		mh.set("to_pos", hto)
		mh.set("speed", float(h["speed"]))
		mh.position = hfrom
		entities_parent.add_child(mh)
		out["moving_hazards"].append(mh)

	# 移动齿轮锯
	for sw in data.get("saws", []):
		var sfrom := cell_center(sw["from_cell"])
		var sto := cell_center(sw["to_cell"])
		var gs: Area2D = GEAR_SAW_SCENE.instantiate()
		gs.set("from_pos", sfrom)
		gs.set("to_pos", sto)
		gs.set("speed", float(sw["speed"]))
		gs.position = sfrom
		entities_parent.add_child(gs)
		out["saws"].append(gs)

	# 传送门（双向配对）
	# 同一对的两扇门互为 target_portal，延迟设置确保双方都已入树。
	var portal_pairs: Array = []
	for pd in data.get("portals", []):
		var pa: Area2D = PORTAL_SCENE.instantiate()
		var pb: Area2D = PORTAL_SCENE.instantiate()
		pa.set("pair_index", int(pd["pair"]))
		pb.set("pair_index", int(pd["pair"]))
		pa.position = cell_bottom_center(pd["a"])
		pb.position = cell_bottom_center(pd["b"])
		entities_parent.add_child(pa)
		entities_parent.add_child(pb)
		portal_pairs.append([pa, pb])
		out["portals"].append(pa)
		out["portals"].append(pb)
	for pair in portal_pairs:
		pair[0].set("target_portal", pair[1])
		pair[1].set("target_portal", pair[0])

	return out


## 贪心矩形合并：先把当前行向右扩到最大，再整行向下扩到最大。
static func _merge_solids(grid: Array, width: int, height: int) -> Array:
	var visited: Array = []
	for y in range(height):
		var vis_row: Array = []
		vis_row.resize(width)
		vis_row.fill(false)
		visited.append(vis_row)

	var rects: Array = []
	for y in range(height):
		for x in range(width):
			if grid[y][x] != "#" or visited[y][x]:
				continue
			var rw := 0
			while x + rw < width and grid[y][x + rw] == "#" and not visited[y][x + rw]:
				rw += 1
			var rh := 1
			while y + rh < height:
				var full := true
				for i in range(rw):
					if grid[y + rh][x + i] != "#" or visited[y + rh][x + i]:
						full = false
						break
				if not full:
					break
				rh += 1
			for yy in range(y, y + rh):
				for xx in range(x, x + rw):
					visited[yy][xx] = true
			rects.append(Rect2i(x, y, rw, rh))
	return rects
