#!/usr/bin/env python3
"""v3 精品关卡公共定义：短小画布、手工原语、逐关校验。"""
from __future__ import annotations

from canvas import Canvas
from place import place_collectibles
from reach import parse_level_text, validate, analyze


def L(name: str, tag: str, whisper: str, par: float, theme: str,
      en_name: str, en_whisper: str,
      ja_name: str, ja_whisper: str,
      ko_name: str, ko_whisper: str,
      build, w: int = 42, h: int = 18, base: int = 15):
    return {
        "name": name, "tag": tag, "whisper": whisper, "par": par, "theme": theme,
        "en_name": en_name, "en_whisper": en_whisper,
        "ja_name": ja_name, "ja_whisper": ja_whisper,
        "ko_name": ko_name, "ko_whisper": ko_whisper,
        "build": build, "w": w, "h": h, "base": base,
    }


def materialize(spec: dict, seed: int = 1, auto_c: bool = False) -> Canvas:
    c = Canvas(spec["w"], spec["h"], spec["theme"], spec["name"], seed, spec["base"])
    spec["build"](c)
    if c.spawn is None:
        c.put(2, c.base - 1, "P")
    if c.goal is None:
        c.put(c.w - 3, c.base - 1, "G")
    if auto_c or len(c.cells) != 3:
        if not place_collectibles(c):
            raise ValueError(f"{spec['name']}: 无法放置 3 枚可达收集品")
    d = parse_level_text(c.render())
    errs = validate(d)
    if errs:
        raise ValueError(f"{spec['name']}: 结构错误 {errs[:3]}\n{c.render()}")
    ok, detail = analyze(d)
    if not ok:
        raise ValueError(f"{spec['name']}: 不可达 {detail}\n{c.render()}")
    return c



def auto_k(c) -> None:
    """自动在安全实心地面放置中途检查点 K：避开危险、移动轨道、开关门、弹簧与传送门。"""
    import math
    forbid_rects = []  # 圆形/矩形近似排除区 (cx, cy, radius_cells)
    for (x1, y1, x2, y2, _sp) in c.hazards_list if hasattr(c, "hazards_list") else []:
        pass
    # 从 directives 解析动态轨道
    tracks = []
    portals_xy = []
    for dline in c.directives:
        k, v = dline.split("=", 1)
        nums = [float(z) for z in v.split(",")]
        if k in ("saw", "hazard", "platform"):
            tracks.append((k, nums))
        elif k == "portal":
            portals_xy.append((nums[0], nums[1]))
            portals_xy.append((nums[2], nums[3]))

    best = None
    best_score = -1e9
    target_x = c.w * 0.58
    for y in range(3, c.h - 1):
        for x in range(4, c.w - 4):
            if c.get(x, y) != ".":
                continue
            below = c.get(x, y + 1)
            if below not in ("#", "I"):
                continue
            # 头顶两格净空且非尖刺/门/弹簧
            if c.get(x, y - 1) not in (".", "C") or c.get(x, y - 2) not in (".",):
                continue
            # 静态危险符号水平距离约束
            ok = True
            for yy in range(max(0, y - 3), min(c.h, y + 4)):
                for xx in range(max(0, x - 4), min(c.w, x + 5)):
                    ch = c.get(xx, yy)
                    dx, dy = abs(xx - x), abs(yy - y)
                    if ch in ("^", "X") and dx <= 3 and dy <= 2:
                        ok = False; break
                    if ch in ("E", "D", "S", "B") and dx <= 3 and dy <= 1:
                        ok = False; break
            if not ok:
                continue
            # 距离 P/G 不太近
            if c.spawn and abs(x - c.spawn[0]) < 5:
                continue
            if c.goal and abs(x - c.goal[0]) < 5:
                continue
            # 避开传送门端点与动态轨道
            track_pen = 0.0
            for (px, py) in portals_xy:
                if math.hypot(px - x, py - y) < 4.0:
                    ok = False; break
            if not ok:
                continue
            for (kind, (x1, y1, x2, y2, _sp)) in tracks:
                for st in range(11):
                    t = st / 10.0
                    cx, cy = x1 + (x2 - x1) * t, y1 + (y2 - y1) * t
                    dist = math.hypot(cx - x, cy - y)
                    if kind in ("saw", "hazard"):
                        if dist < 2.6:
                            ok = False; break
                        if dist < 4.5:
                            track_pen += 2.0
                    else:
                        # 移动平台扫掠矩形硬禁区（120x16 外扩 16px，覆盖玩家站立盒）
                        px_w = cx * 40.0 + 20.0
                        py_w = cy * 40.0 + 20.0
                        p_top = py_w - 8.0
                        p_bot = py_w + 8.0
                        pl = px_w - 60.0 - 26.0
                        pr = px_w + 60.0 + 26.0
                        # 玩家站在 K 上时的身体盒 [x*40+4, (y+1)*40-32, x*40+36, (y+1)*40]
                        bx1, by1, bx2, by2 = x*40+4, (y+1)*40-36, x*40+36, (y+1)*40+4
                        if pl < bx2 and pr > bx1 and p_top < by2 and p_bot > by1:
                            ok = False; break
                if not ok:
                    break
            if not ok:
                continue
            # 避免紧贴宝石正下方/上方重叠视觉
            c_pen = 1.5 if c.get(x, y - 1) == "C" else 0.0
            score = -abs(x - target_x) - abs(y - (c.base - 1)) * 2.0 - track_pen - c_pen
            if score > best_score:
                best_score = score
                best = (x, y)
    if best is not None:
        c.put(best[0], best[1], "K")
    else:
        raise ValueError(f"{c.name}: 未找到安全的中途检查点位置")
