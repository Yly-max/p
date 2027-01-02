#!/usr/bin/env python3
"""关卡文本解析、结构校验与物理可达性求解（v2，支持齿轮锯/传送门/开关闸门/冰面）。

物理常量与 Godot 工程 scripts/player/Player.gd 保持一致：
  跑速 300、跳跃 680、弹簧 1000、重力 1900、网格 40px、主角 32x32。
"""
from __future__ import annotations

import math
from collections import deque
from pathlib import Path

T = 40.0
RUN = 300.0
GRAV = 1900.0
JUMP_V = 680.0
SPRING_V = 1000.0
ALLOWED = ".#=PGC^SBKXEDI"
REQUIRED_C = 3
PLATFORM_HALF_W = 60.0
PLATFORM_HALF_H = 8.0
JUMP_RISE_MARGIN = 8.0
PLAYER_HALF = 16.0


class LevelParseError(Exception):
    pass


def parse_level_text(text: str) -> dict:
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    lines = text.split("\n")
    sep = -1
    for i, line in enumerate(lines):
        if line.strip() == "---":
            sep = i
            break
    if sep < 0:
        raise LevelParseError("缺少 --- 分隔线")
    out = {"name": "", "theme": "cream", "platforms": [], "hazards": [],
           "portals": [], "saws": [], "errors": []}
    for i in range(sep):
        line = lines[i].strip()
        if not line or line.startswith("#"):
            continue
        if "=" not in line:
            out["errors"].append(f"头部第 {i + 1} 行格式错误")
            continue
        k, v = line.split("=", 1)
        k, v = k.strip(), v.strip()
        if k == "name":
            out["name"] = v
        elif k == "theme":
            out["theme"] = v
        elif k in ("platform", "hazard", "saw"):
            parts = [p.strip() for p in v.split(",")]
            if len(parts) != 5:
                out["errors"].append(f"{k} 参数数量错误：{v}")
                continue
            try:
                x1, y1, x2, y2 = (int(round(float(p))) for p in parts[:4])
                speed = float(parts[4])
            except ValueError:
                out["errors"].append(f"{k} 参数不是数字：{v}")
                continue
            out[k + "s"].append((x1, y1, x2, y2, speed))
        elif k == "portal":
            parts = [p.strip() for p in v.split(",")]
            if len(parts) != 4:
                out["errors"].append(f"portal 参数数量错误：{v}")
                continue
            try:
                a, b, c, d = (int(round(float(p))) for p in parts)
            except ValueError:
                out["errors"].append(f"portal 参数不是数字：{v}")
                continue
            out["portals"].append((a, b, c, d))
        else:
            out["errors"].append(f"未知头部字段：{k}")
    grid = [ln for ln in lines[sep + 1:] if ln.strip() != ""]
    out["grid"] = grid
    counts = {ch: [] for ch in ALLOWED}
    for y, row in enumerate(grid):
        for x, ch in enumerate(row):
            if ch in counts:
                counts[ch].append((x, y))
    out["cells"] = counts
    return out


def validate(data: dict) -> list:
    errors = list(data.get("errors", []))
    grid = data["grid"]
    h = len(grid)
    if h < 8:
        errors.append(f"关卡至少 8 行，当前 {h}")
        return errors
    w = len(grid[0])
    if w < 8:
        errors.append(f"关卡至少 8 列，当前 {w}")
        return errors
    for y, row in enumerate(grid):
        if len(row) != w:
            errors.append(f"第 {y + 1} 行长度 {len(row)} != {w}")
            continue
        for x, ch in enumerate(row):
            if ch not in ALLOWED:
                errors.append(f"非法字符 {ch!r} @({x},{y})")
    if errors:
        return errors
    data["w"], data["h"] = w, h

    def cell(x, y):
        if 0 <= y < h and 0 <= x < w:
            return grid[y][x]
        return "."

    counts = {c: [] for c in "PGCKS^BXEDI"}
    for y, row in enumerate(grid):
        for x, ch in enumerate(row):
            if ch in counts:
                counts[ch].append((x, y))
    if len(counts["P"]) != 1:
        errors.append(f"P 必须恰好 1 个，当前 {len(counts['P'])}")
    if len(counts["G"]) != 1:
        errors.append(f"G 必须恰好 1 个，当前 {len(counts['G'])}")
    if len(counts["C"]) != REQUIRED_C:
        errors.append(f"C 必须恰好 {REQUIRED_C} 个，当前 {len(counts['C'])}")
    if counts["P"]:
        px, py = counts["P"][0]
        if cell(px, py + 1) not in ("#", "I"):
            errors.append(f"出生点 ({px},{py}) 下方必须是 # 或 I")

    platforms = data["platforms"]
    for (x1, y1, x2, y2, sp) in platforms:
        if not (0 <= x1 < w and 0 <= x2 < w and 0 <= y1 < h and 0 <= y2 < h):
            errors.append(f"platform 越界：{x1},{y1},{x2},{y2}")
            continue
        if not (30.0 <= sp <= 200.0):
            errors.append(f"platform 速度越界：{sp}")
        if (x1, y1) == (x2, y2):
            errors.append("platform 起止点相同")
        if cell(x1, y1) != "." or cell(x2, y2) != ".":
            errors.append(f"platform 端点必须为空气：{x1},{y1},{x2},{y2}")

    def supported(cx, cy):
        bx, by = cx, cy + 1
        if cell(bx, by) in ("#", "I", "=", "B", "D"):
            return True
        for (x1, y1, x2, y2, _sp) in platforms:
            if y1 == y2:
                if by == y1 and min(x1, x2) - 1 <= bx <= max(x1, x2) + 1:
                    return True
            else:
                if abs(bx - x1) <= 1 and min(y1, y2) <= by <= max(y1, y2):
                    return True
        return False

    for sym in ["G", "S", "K", "E"]:
        for (x, y) in counts[sym]:
            if not supported(x, y):
                errors.append(f"{sym} @({x},{y}) 下方 1 格缺少实心地形或平台路径")

    for key in ("hazards", "saws"):
        for (x1, y1, x2, y2, sp) in data.get(key, []):
            if not (0 <= x1 < w and 0 <= x2 < w and 0 <= y1 < h and 0 <= y2 < h):
                errors.append(f"{key} 越界：{x1},{y1},{x2},{y2}")
                continue
            if not (20.0 <= sp <= 160.0):
                errors.append(f"{key} 速度越界：{sp}")
            if (x1, y1) == (x2, y2):
                errors.append(f"{key} 起止点相同")
            if cell(x1, y1) != "." or cell(x2, y2) != ".":
                errors.append(f"{key} 端点必须为空气：{x1},{y1},{x2},{y2}")

    for (ax, ay, bx, by) in data.get("portals", []):
        if not (0 <= ax < w and 0 <= bx < w and 0 <= ay < h and 0 <= by < h):
            errors.append(f"portal 越界：{ax},{ay},{bx},{by}")
            continue
        if (ax, ay) == (bx, by):
            errors.append("portal 两端相同")
        if cell(ax, ay) != "." or cell(bx, by) != ".":
            errors.append(f"portal 端点必须为空气：{ax},{ay},{bx},{by}")

    data["cells"] = counts
    return errors


def build_surfaces(data: dict) -> list:
    grid = data["grid"]
    h, w = len(grid), len(grid[0])

    def cell(x, y):
        if 0 <= y < h and 0 <= x < w:
            return grid[y][x]
        return "."

    raw = []
    for y in range(h):
        for x in range(w):
            ch = grid[y][x]
            above = cell(x, y - 1)
            if above in "^#B=XDI":
                continue
            if ch in ("#", "I"):
                raw.append((x * T, (x + 1) * T, y * T, y, "solid"))
            elif ch == "=":
                raw.append((x * T, (x + 1) * T, y * T, y, "oneway"))
            elif ch == "B":
                raw.append((x * T, (x + 1) * T, y * T, y, "break"))
            elif ch == "D":
                # 闸门可由开关打开，视为可通行的门位：仅作为参考表面
                raw.append((x * T, (x + 1) * T, y * T, y, "gate"))
    raw.sort(key=lambda t: (t[2], t[0]))
    merged = []
    for it in raw:
        if merged and abs(merged[-1][2] - it[2]) < 0.01 and it[0] <= merged[-1][1] + 0.01 and it[4] == merged[-1][4]:
            p = merged[-1]
            merged[-1] = (p[0], max(p[1], it[1]), p[2], p[3], p[4])
        else:
            merged.append(it)
    surfaces = []
    for (x1, x2, ytop, row, kind) in merged:
        surfaces.append({"x1": x1, "x2": x2, "y": ytop, "row": row, "kind": kind,
                         "springs": [], "plat_group": -1, "c0": int(round(x1 / T)),
                         "c1": int(round(x2 / T)) - 1})
    for (sx, sy) in data["cells"].get("S", []):
        for s in surfaces:
            if s["row"] == sy + 1 and s["c0"] <= sx <= s["c1"]:
                s["springs"].append(sx * T + T * 0.5)
    for pi, (x1, y1, x2, y2, sp) in enumerate(data["platforms"]):
        for tag, (cx, cy) in (("a", (x1, y1)), ("b", (x2, y2))):
            px = cx * T + T * 0.5
            py = cy * T + T * 0.5
            surfaces.append({
                "x1": px - PLATFORM_HALF_W, "x2": px + PLATFORM_HALF_W,
                "y": py - PLATFORM_HALF_H, "row": cy, "kind": "plat",
                "springs": [], "plat_group": pi, "plat_side": tag, "c0": -1, "c1": -1,
            })
    for i, s in enumerate(surfaces):
        s["id"] = i
    return surfaces


def _t_window(v: float, rise: float):
    disc = v * v - 2.0 * GRAV * rise
    if disc < 0.0:
        return None
    sq = math.sqrt(disc)
    return max(0.0, (v - sq) / GRAV), (v + sq) / GRAV


def jump_reach(a: dict, b: dict, v: float = JUMP_V, rise_margin: float = JUMP_RISE_MARGIN):
    rise = a["y"] - b["y"]
    win = _t_window(v, rise + rise_margin if rise > 0 else rise)
    if win is None:
        return None
    _t1, t2 = win
    # 按 32px 主角完整身体计算：起跳中心最多到平台边缘内 16px，落点中心需进入目标平台 16px 以上
    if b["x1"] > a["x2"]:
        need = (b["x1"] + PLAYER_HALF) - (a["x2"] - PLAYER_HALF)
    elif a["x1"] > b["x2"]:
        need = (a["x1"] - PLAYER_HALF) - (b["x2"] + PLAYER_HALF)
    else:
        need = 0.0
    # 从单向平台向下穿过更宽松，冰面起跳水平速度视为满速
    if need <= RUN * t2 + 0.5:
        return t2
    return None


def _near_surfaces(surfaces, cx, cy, rx=38.0, ry=72.0):
    """返回与传送门出口/入口附近可站立表面 id。"""
    out = []
    for s in surfaces:
        if s["x1"] - rx <= cx <= s["x2"] + rx and abs((s["y"] - 16.0) - cy) <= ry:
            out.append(s["id"])
    return out


def compute_reachability(data: dict):
    surfaces = build_surfaces(data)
    n = len(surfaces)
    cells = data["cells"]
    px, py = cells["P"][0]
    gx, gy = cells["G"][0]
    start = None
    goal_ids = []
    for s in surfaces:
        if s["kind"] != "plat" and s["row"] == py + 1 and s["c0"] <= px <= s["c1"]:
            start = s["id"]
        if s["row"] == gy + 1 and s["kind"] not in ("plat", "gate"):
            if s["c0"] <= gx <= s["c1"]:
                goal_ids.append(s["id"])
    if start is None:
        return set(), surfaces, None, False

    adj = [[] for _ in range(n)]

    def link(i, j):
        if j not in adj[i]:
            adj[i].append(j)

    for i in range(n):
        a = surfaces[i]
        for j in range(n):
            if i == j:
                continue
            b = surfaces[j]
            if a["kind"] == "plat" and b["kind"] == "plat" and a["plat_group"] == b["plat_group"] and a["plat_side"] != b["plat_side"]:
                link(i, j)
                continue
            if jump_reach(a, b) is not None:
                link(i, j)
        if a["springs"]:
            for sx in a["springs"]:
                for j in range(n):
                    if i == j:
                        continue
                    b = surfaces[j]
                    rise = a["y"] - b["y"]
                    win = _t_window(SPRING_V, rise + 6.0 if rise > 0 else rise)
                    if win is None:
                        continue
                    _t1, t2 = win
                    if b["x1"] > sx:
                        need = (b["x1"] + PLAYER_HALF) - sx
                    elif b["x2"] < sx:
                        need = sx - (b["x2"] - PLAYER_HALF)
                    else:
                        need = 0.0
                    if need <= RUN * t2 + 0.5:
                        link(i, j)

    # 传送门：A <-> B，入口附近任意表面均可传送到出口附近任意表面
    for (ax, ay, bx, by) in data.get("portals", []):
        acx, acy = (ax + 0.5) * T, (ay + 1) * T - 16.0
        bcx, bcy = (bx + 0.5) * T, (by + 1) * T - 16.0
        for i in _near_surfaces(surfaces, acx, acy):
            for j in _near_surfaces(surfaces, bcx, bcy):
                link(i, j)
                link(j, i)

    seen = {start}
    q = deque([start])
    while q:
        i = q.popleft()
        for j in adj[i]:
            if j not in seen:
                seen.add(j)
                q.append(j)
    goal_ok = any(g in seen for g in goal_ids)
    return seen, surfaces, start, goal_ok


def _arc_hits_c(origin_x, ground_y, v, cx, cy, x1, x2):
    t_apex = v / GRAV
    steps = int(t_apex / 0.008) + 1
    for k in range(steps + 1):
        t = t_apex * k / max(1, steps)
        cy_player = ground_y - 16.0 - (v * t - 0.5 * GRAV * t * t)
        if abs(cy_player - cy) <= 25.0:
            lo = x1 - RUN * t - 25.0
            hi = x2 + RUN * t + 25.0
            if lo <= cx <= hi:
                return True
    return False


def collectible_reachable(cell_xy, reachable_ids, surfaces):
    cx = cell_xy[0] * T + T * 0.5
    cy = cell_xy[1] * T + T * 0.5
    for sid in reachable_ids:
        s = surfaces[sid]
        if abs((s["y"] - 16.0) - cy) <= 27.0 and s["x1"] - 25.0 <= cx <= s["x2"] + 25.0:
            return True
        if _arc_hits_c(0.0, s["y"], JUMP_V, cx, cy, s["x1"], s["x2"]):
            return True
        for sx in s["springs"]:
            if _arc_hits_c(sx, s["y"], SPRING_V, cx, cy, sx, sx):
                return True
    return False


def switch_reachable(data: dict, reachable_ids, surfaces) -> bool:
    """所有开关 E 必须在可达表面的跳跃弧线内，保证闸门可以打开。"""
    for (sx, sy) in data["cells"].get("E", []):
        cx, cy = (sx + 0.5) * T, (sy + 0.5) * T
        ok = False
        for sid in reachable_ids:
            s = surfaces[sid]
            if abs((s["y"] - 16.0) - cy) <= 28.0 and s["x1"] - 24.0 <= cx <= s["x2"] + 24.0:
                ok = True
                break
            if _arc_hits_c(0.0, s["y"], JUMP_V, cx, cy, s["x1"], s["x2"]):
                ok = True
                break
        if not ok:
            return False
    return True


def analyze(data: dict):
    seen, surfaces, start, goal_ok = compute_reachability(data)
    cols = data["cells"]["C"]
    c_ok = [collectible_reachable(c, seen, surfaces) for c in cols]
    sw_ok = switch_reachable(data, seen, surfaces)
    detail = {"goal_ok": goal_ok, "col_ok": c_ok, "switch_ok": sw_ok,
              "reachable": len(seen), "surfaces": len(surfaces)}
    return (goal_ok and all(c_ok) and sw_ok and start is not None), detail


def analyze_file(path: Path):
    data = parse_level_text(Path(path).read_text(encoding="utf-8"))
    errors = validate(data)
    if errors:
        return False, {"errors": errors}
    return analyze(data)
