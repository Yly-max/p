#!/usr/bin/env python3
"""收集品智能放置与关卡校验（放置在实际可达表面上方，并避开机关端点）。"""
from __future__ import annotations

from canvas import Canvas
from reach import parse_level_text, validate, analyze, compute_reachability


def _directive_cells(c: Canvas) -> set[tuple[int, int]]:
    out = set()
    for line in c.directives:
        vals = line.split("=", 1)[1].split(",")
        nums = [int(round(float(v))) for v in vals]
        if len(nums) == 4:
            out.add((nums[0], nums[1]))
            out.add((nums[2], nums[3]))
        elif len(nums) == 5:
            out.add((nums[0], nums[1]))
            out.add((nums[2], nums[3]))
    return out


def place_collectibles(c: Canvas) -> bool:
    """在可达表面上方放置恰好 3 枚收集品，尽量覆盖关卡左/中/右三段。"""
    c.cells.clear()
    for y in range(c.h):
        for x in range(c.w):
            if c.grid[y][x] == "C":
                c.grid[y][x] = "."
    d0 = parse_level_text(c.render())
    seen, surfaces, start, goal_ok = compute_reachability(d0)
    if start is None or not goal_ok:
        return False
    forbidden = _directive_cells(c)
    xs = [x for x, y in c.cells] if False else []
    candidates = []
    for sid in seen:
        s = surfaces[sid]
        if s["kind"] == "gate":
            continue
        for x in range(max(1, s["c0"]), min(c.w - 2, s["c1"]) + 1):
            for r in (1, 2, 3):
                y = s["row"] - r
                if y < 1 or y >= c.h:
                    continue
                if c.get(x, y) != "." or (x, y) in forbidden:
                    continue
                if c.get(x, y + 1) in ("^", "X", "B"):
                    continue
                # 避免收集品紧贴出生点/终点
                if c.spawn and abs(x - c.spawn[0]) <= 1 and abs(y - c.spawn[1]) <= 2:
                    continue
                if c.goal and abs(x - c.goal[0]) <= 1 and abs(y - c.goal[1]) <= 2:
                    continue
                candidates.append((x, y, r))
    if len(candidates) < 3:
        return False
    lo = min(x for x, _y, _r in candidates)
    hi = max(x for x, _y, _r in candidates)
    span = max(1, hi - lo)
    thirds = [lo, lo + span / 3.0, lo + 2 * span / 3.0]
    chosen = []
    used = set()
    for target in thirds:
        best = None
        best_score = 1e9
        for (x, y, r) in candidates:
            if (x, y) in used:
                continue
            score = abs(x - target) + (0.6 if r == 1 else 0.0)
            # 与已选点保持水平间距
            for cx, cy in chosen:
                score += 220.0 / (abs(x - cx) + 4.0)
            if score < best_score:
                best_score = score
                best = (x, y)
        if best is None:
            return False
        chosen.append(best)
        used.add(best)
    for x, y in chosen:
        c.add_c(x, y)
    d = parse_level_text(c.render())
    errs = validate(d)
    if errs:
        return False
    ok, _detail = analyze(d)
    return ok
