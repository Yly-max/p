#!/usr/bin/env python3
"""v2 关卡构件库：每个构件自成一段「从实地到实地」的玩法，可任意组合成独特关卡。

所有构件签名 (c: Canvas, x: int, G: int, p: dict) -> int（返回下一段起始列）。
物理预算：普通跳升 ≤2 格、水平跨 ≤4 格；弹簧升 ≤5 格、跨 ≤7 格。
"""
from __future__ import annotations

from canvas import Canvas


# ---------------------------------------------------------------------------
# 基础地形
# ---------------------------------------------------------------------------
def s_flat(c: Canvas, x: int, G: int, p: dict) -> int:
    n = p.get("n", 5)
    c.ground(x, x + n - 1, G)
    return x + n


def s_gap(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 3)
    bank = p.get("bank", 2)
    c.ground(x, x + bank - 1, G)
    c.ground(x + bank + w, x + 2 * bank + w - 1, G)
    return x + 2 * bank + w


def s_double_gap(c: Canvas, x: int, G: int, p: dict) -> int:
    w1 = p.get("w1", 2)
    mid = p.get("mid", 3)
    w2 = p.get("w2", 3)
    span = 2 + w1 + mid + w2 + 2
    c.ground(x, x + 1, G)
    c.ground(x + 2 + w1, x + 2 + w1 + mid - 1, G)
    c.ground(x + 2 + w1 + mid + w2, x + span - 1, G)
    return x + span


def s_step_up(c: Canvas, x: int, G: int, p: dict) -> int:
    h = min(3, p.get("h", 2))
    w = p.get("w", 4)
    lead = p.get("lead", 3)
    c.ground(x, x + lead - 1, G)
    c.ground(x + lead, x + lead + w - 1, G - h)
    c.ground(x + lead + w, x + lead + w + 2, G)
    return x + lead + w + 3


def s_step_down(c: Canvas, x: int, G: int, p: dict) -> int:
    h = min(3, p.get("h", 2))
    w = p.get("w", 4)
    c.ground(x, x + 3, G)
    c.ground(x + 4, x + 4 + w - 1, G + h)
    c.ground(x + 4 + w, x + 4 + w + 2, G + h)
    return x + 4 + w + 3


def s_hill(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 5)
    peak = min(3, p.get("peak", 2))
    c.ground(x, x + 1, G)
    mid = w // 2
    for i in range(w):
        hh = min(peak, i + 1, w - i)
        c.ground(x + 2 + i, x + 2 + i, G - hh)
    c.ground(x + 2 + w, x + 3 + w, G)
    return x + 4 + w


def s_stairs(c: Canvas, x: int, G: int, p: dict) -> int:
    n = min(4, p.get("n", 3))
    w = p.get("w", 2)
    up = p.get("up", True)
    c.ground(x, x + 1, G)
    for i in range(n):
        h = (i + 1) if up else (n - i)
        c.ground(x + 2 + i * w, x + 2 + (i + 1) * w - 1, G - h)
    end_h = 0 if up else 0
    c.ground(x + 2 + n * w, x + 4 + n * w, G - end_h)
    return x + 5 + n * w


def s_islands(c: Canvas, x: int, G: int, p: dict) -> int:
    n = p.get("n", 3)
    iw = p.get("w", 3)
    gap = p.get("gap", 2)
    lift = p.get("lift", 0)
    c.ground(x, x + 2, G)
    cx = x + 3
    for i in range(n):
        row = G - (lift if i % 2 == 0 else 0)
        c.solid(cx, row, iw, 2)
        cx += iw + gap
    c.ground(cx, cx + 2, G)
    return cx + 3


def s_floating_steps(c: Canvas, x: int, G: int, p: dict) -> int:
    n = p.get("n", 3)
    w = p.get("w", 3)
    dx = p.get("dx", 4)
    rise = min(2, p.get("rise", 2))
    c.ground(x, x + 2, G)
    sx = x + 3
    for i in range(n):
        c.solid(sx, G - rise * (i + 1), w, 1)
        sx += dx
    c.ground(sx, sx + 3, G - rise * n if rise * n <= 3 else G)
    return sx + 4


def s_arch(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 7)
    h = p.get("h", 2)
    c.ground(x, x + 2, G)
    c.solid(x + 3, G - h, w, 1)
    c.ground(x + 3 + w, x + 5 + w, G)
    return x + 6 + w


# ---------------------------------------------------------------------------
# 弹簧系
# ---------------------------------------------------------------------------
def s_spring_mesa(c: Canvas, x: int, G: int, p: dict) -> int:
    h = min(5, p.get("h", 4))
    w = p.get("w", 5)
    c.ground(x, x + 4, G)
    c.put(x + 2, G - 1, "S")
    mesa_x = x + 7
    c.ground(mesa_x, mesa_x + w + 2, G - h)
    return mesa_x + w + 3


def s_spring_river(c: Canvas, x: int, G: int, p: dict) -> int:
    pit = min(5, p.get("pit", 5))
    rise = p.get("rise", 0)
    c.ground(x, x + 4, G)
    c.put(x + 2, G - 1, "S")
    bank = x + 5 + pit
    c.ground(bank, bank + 4, G - rise)
    return bank + 5


def s_spring_wall(c: Canvas, x: int, G: int, p: dict) -> int:
    h = min(5, p.get("h", 5))
    c.ground(x, x + 4, G)
    c.put(x + 2, G - 1, "S")
    wall_x = x + 6
    c.ground(wall_x, wall_x + 5, G - h)
    c.put(wall_x + 2, G - h - 1, "K")
    return wall_x + 6


def s_spring_chain(c: Canvas, x: int, G: int, p: dict) -> int:
    n = p.get("n", 2)
    gap = min(5, p.get("gap", 4))
    iw = p.get("w", 3)
    c.ground(x, x + 3, G)
    c.put(x + 2, G - 1, "S")
    cx = x + 4 + gap
    for i in range(n):
        c.ground(cx, cx + iw + 1, G - (i + 1) % 2)
        if i < n - 1:
            c.put(cx + 1, G - (i + 1) % 2 - 1, "S")
            cx += iw + 2 + gap
    c.ground(cx, cx + 3, G)
    return cx + 4


def s_spring_over_saw(c: Canvas, x: int, G: int, p: dict) -> int:
    pit = min(5, p.get("pit", 5))
    c.ground(x, x + 4, G)
    c.put(x + 2, G - 1, "S")
    for k in range(pit):
        c.set(x + 5 + k, G + 1, "X")
    bank = x + 5 + pit
    c.ground(bank, bank + 4, G)
    return bank + 5


# ---------------------------------------------------------------------------
# 危险 / 锯齿系
# ---------------------------------------------------------------------------
def s_spikes(c: Canvas, x: int, G: int, p: dict) -> int:
    n = p.get("n", 3)
    c.ground(x, x + 1, G)
    for k in range(n):
        c.set(x + 2 + k, G - 1, "^")
    c.ground(x + 2 + n, x + 4 + n, G)
    return x + 5 + n


def s_spike_valley(c: Canvas, x: int, G: int, p: dict) -> int:
    posts = p.get("posts", 3)
    c.ground(x, x + 2, G)
    cx = x + 3
    for i in range(posts):
        gw = p.get("gw", 3)
        pw = p.get("pw", 3)
        c.ground(cx, cx + gw - 1, G)
        for k in range(gw):
            c.set(cx + k, G - 1, "^")
        cx += gw
        c.ground(cx, cx + pw - 1, G - 2)
        cx += pw
    c.ground(cx, cx + 2, G)
    return cx + 3


def s_spike_tunnel(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 7)
    c.ground(x, x + 2 + w, G)
    c.solid(x + 2, G - 4, w, 1)
    for k in range(w):
        c.set(x + 2 + k, G - 3, "^" if k % 2 == 0 else ".")
    return x + 3 + w


def s_saw_floor(c: Canvas, x: int, G: int, p: dict) -> int:
    n = p.get("n", 3)
    step = p.get("step", 3)
    end = x + 2 + (n - 1) * step
    c.ground(x, end + 3, G)
    for k in range(n):
        c.set(x + 2 + k * step, G - 1, "X")
    return end + 4


def s_saw_pit(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 4)
    c.ground(x, x + 2, G)
    for k in range(w):
        c.set(x + 3 + k, G + 1, "X")
    c.ground(x + 3 + w, x + 5 + w, G)
    return x + 6 + w


def s_saw_patrol_h(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 7)
    sp = p.get("speed", 80)
    c.ground(x, x + w + 4, G)
    c.saw(x + 2, G - 2, x + w + 2, G - 2, sp)
    return x + w + 5


def s_saw_patrol_v(c: Canvas, x: int, G: int, p: dict) -> int:
    h = p.get("h", 5)
    sp = p.get("speed", 75)
    c.ground(x, x + 5, G)
    c.solid(x + 6, G - h - 2, 4, h + 2)
    c.saw(x + 2, G - 1, x + 2, G - h, sp)
    c.ground(x + 10, x + 14, G)
    return x + 15


def s_hazard_patrol(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 7)
    sp = p.get("speed", 90)
    c.ground(x, x + w + 4, G)
    c.hazard(x + 2, G - 2, x + w + 2, G - 2, sp)
    return x + w + 5


def s_saw_corridor(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 8)
    c.ground(x, x + w + 4, G)
    c.solid(x + 2, G - 5, w, 1)
    for k in range(0, w, 2):
        c.set(x + 2 + k, G - 4, "X")
    return x + w + 5


# ---------------------------------------------------------------------------
# 碎裂 / 冰面
# ---------------------------------------------------------------------------
def s_crumble_bridge(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 6)
    holes = p.get("holes", (2,))
    c.ground(x, x + 2, G)
    for k in range(w):
        if k not in holes:
            c.set(x + 3 + k, G, "B")
        else:
            c.set(x + 3 + k, G + 1, "X")
    c.ground(x + 3 + w, x + 5 + w, G)
    return x + 6 + w


def s_crumble_stairs(c: Canvas, x: int, G: int, p: dict) -> int:
    n = p.get("n", 3)
    c.ground(x, x + 2, G)
    cx = x + 3
    for i in range(n):
        c.fill(cx, G - i - 1, 2, 1, "B")
        cx += 3
    c.ground(cx, cx + 3, G - n if n <= 3 else G)
    return cx + 4


def s_trap_floor(c: Canvas, x: int, G: int, p: dict) -> int:
    pattern = p.get("pattern", "BB#BB")
    c.ground(x, x + 1, G)
    for k, ch in enumerate(pattern):
        if ch == "#":
            c.ground(x + 2 + k, x + 2 + k, G)
        else:
            c.set(x + 2 + k, G, "B")
    c.ground(x + 2 + len(pattern), x + 4 + len(pattern), G)
    return x + 5 + len(pattern)


def s_ice_run(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 7)
    c.ground(x, x + 1, G)
    c.ground(x + 2, x + 2 + w - 1, G, "I")
    c.ground(x + 2 + w, x + 4 + w, G)
    return x + 5 + w


def s_ice_gap(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 6)
    gap = p.get("gap", 4)
    c.ground(x, x + 1, G)
    c.ground(x + 2, x + 2 + w - 1, G, "I")
    c.ground(x + 2 + w + gap, x + 4 + w + gap, G)
    return x + 5 + w + gap


def s_ice_saw(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 8)
    c.ground(x, x + 1, G)
    c.ground(x + 2, x + 2 + w - 1, G, "I")
    for k in (3, w - 3):
        c.set(x + 2 + k, G - 2, "X")
    c.ground(x + 2 + w, x + 4 + w, G)
    return x + 5 + w


# ---------------------------------------------------------------------------
# 移动平台
# ---------------------------------------------------------------------------
def s_rail_high(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 6)
    sp = p.get("speed", 80)
    c.ground(x, x + 2, G)
    c.platform(x + 4, G - 2, x + 4 + w, G - 2, sp)
    c.ground(x + 5 + w, x + 7 + w, G - 1)
    return x + 8 + w


def s_rail_low(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 6)
    sp = p.get("speed", 85)
    c.ground(x, x + 2, G)
    c.platform(x + 4, G - 1, x + 4 + w, G - 1, sp)
    c.ground(x + 5 + w, x + 7 + w, G)
    return x + 8 + w


def s_lift(c: Canvas, x: int, G: int, p: dict) -> int:
    rise = min(6, p.get("rise", 4))
    sp = p.get("speed", 85)
    c.ground(x, x + 3, G)
    c.platform(x + 2, G - 1, x + 2, G - rise - 1, sp)
    c.ground(x + 4, x + 8, G - rise)
    return x + 9


def s_rail_diagonal(c: Canvas, x: int, G: int, p: dict) -> int:
    dx = p.get("dx", 5)
    rise = min(4, p.get("rise", 3))
    sp = p.get("speed", 80)
    c.ground(x, x + 2, G)
    c.platform(x + 3, G - 1, x + 3 + dx, G - rise - 1, sp)
    c.ground(x + 4 + dx, x + 7 + dx, G - rise)
    return x + 8 + dx


def s_rail_relay(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 5)
    sp = p.get("speed", 90)
    c.ground(x, x + 2, G)
    c.platform(x + 4, G - 2, x + 4 + w, G - 2, sp)
    mid = x + 6 + w
    c.ground(mid, mid + 2, G - 1)
    c.platform(mid + 4, G - 2, mid + 4 + w, G - 2, sp + 10)
    c.ground(mid + 6 + w, mid + 8 + w, G - 1)
    return mid + 9 + w


# ---------------------------------------------------------------------------
# 单向平台
# ---------------------------------------------------------------------------
def s_oneway_bridge(c: Canvas, x: int, G: int, p: dict) -> int:
    items = p.get("items", ((1, 0, 3), (5, 0, 3), (9, 0, 3)))
    span = max(o + w for (o, _drop, w) in items)
    c.ground(x, x + 1, G)
    for o, drop, w in items:
        c.hline(x + 2 + o, x + 2 + o + w - 1, G - drop, "=")
    c.ground(x + 2 + span, x + 4 + span, G)
    return x + 5 + span


def s_oneway_ramp(c: Canvas, x: int, G: int, p: dict) -> int:
    steps = p.get("steps", 3)
    c.ground(x, x + 2, G)
    cx = x + 3
    for i in range(steps):
        c.hline(cx + i * 3, cx + i * 3 + 2, G - 2 * (i + 1), "=")
    top = G - 2 * steps
    c.ground(cx + steps * 3, cx + steps * 3 + 4, min(top, G - 2))
    return cx + steps * 3 + 5


def s_oneway_spikes(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 10)
    c.ground(x, x + 1, G)
    for k in range(w):
        c.set(x + 2 + k, G - 1, "^")
    c.hline(x + 3, x + 5, G - 2, "=")
    c.hline(x + 7, x + 9, G - 2, "=")
    c.ground(x + 2 + w, x + 4 + w, G)
    return x + 5 + w


# ---------------------------------------------------------------------------
# 传送门系
# ---------------------------------------------------------------------------
def s_portal_leap(c: Canvas, x: int, G: int, p: dict) -> int:
    """本段左侧 portal 送到同段右侧高台；跨过的深坑中放锯齿。"""
    pit = p.get("pit", 8)
    dh = p.get("dh", 0)
    c.ground(x, x + 4, G)
    ax, ay = x + 3, G - 1
    bx, by = x + 5 + pit, G - dh - 1
    c.portal(ax, ay, bx, by)
    for k in range(pit):
        c.set(x + 5 + k, G + 1, "X")
    c.ground(bx - 1, bx + 4, G - dh)
    return bx + 5


def s_portal_detour(c: Canvas, x: int, G: int, p: dict) -> int:
    """先经传送门到上层密室取路线，再由第二对门送到前方。"""
    w = p.get("w", 6)
    c.ground(x, x + 3, G)
    a1 = (x + 2, G - 1)
    b1 = (x + 2, G - 7)
    # 上层密室薄板（不占满下方通道）
    for xx in range(max(0, x - 1), x + 5):
        c.set(xx, G - 6, "#")
    c.portal(a1[0], a1[1], b1[0], b1[1])
    a2 = (x + 4, G - 7)
    b2 = (x + 5 + w, G - 1)
    c.portal(a2[0], a2[1], b2[0], b2[1])
    for k in range(w):
        c.set(x + 5 + k, G + 1, "X")
    c.ground(x + 4 + w, x + 7 + w, G)
    return x + 8 + w


def s_portal_twist(c: Canvas, x: int, G: int, p: dict) -> int:
    """一扇门通向上方平台，上方平台经另一扇门折返到主路。"""
    w = p.get("w", 7)
    c.ground(x, x + 3, G)
    c.portal(x + 2, G - 1, x + 2, G - 8)
    for xx in range(x + 1, x + 5):
        c.set(xx, G - 7, "#")
    c.portal(x + 4, G - 8, x + 5 + w, G - 1)
    for k in range(w):
        c.set(x + 5 + k, G + 1, "^")
    c.ground(x + 4 + w, x + 7 + w, G)
    return x + 8 + w


# ---------------------------------------------------------------------------
# 开关 / 闸门
# ---------------------------------------------------------------------------
def s_switch_gate(c: Canvas, x: int, G: int, p: dict) -> int:
    """主路有闸门，上方支路有开关。"""
    w = p.get("w", 8)
    c.ground(x, x + w + 4, G)
    gx = x + 4 + w
    c.set(gx, G - 1, "D")
    c.set(gx, G - 2, "D")
    # 上方开关小平台
    sx = x + 3
    c.hline(sx, sx + 3, G - 4, "=")
    c.hline(sx + 5, sx + 7, G - 4, "=")
    c.put(sx + 6, G - 5, "E")
    return x + w + 5


def s_gate_gauntlet(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 10)
    c.ground(x, x + w + 5, G)
    c.put(x + 2, G - 1, "E")
    for k in (5, 8):
        c.set(x + k, G - 1, "D")
        c.set(x + k, G - 2, "D")
    return x + w + 6


def s_switch_portal_gate(c: Canvas, x: int, G: int, p: dict) -> int:
    """开关藏在传送门后的高台，打开主路闸门。"""
    w = p.get("w", 9)
    c.ground(x, x + 3, G)
    c.portal(x + 2, G - 1, x + 2, G - 8)
    for xx in range(x + 1, x + 5):
        c.set(xx, G - 7, "#")
    c.put(x + 3, G - 8, "E")
    c.ground(x + 5, x + w + 4, G)
    c.set(x + 6, G - 1, "D")
    c.set(x + 6, G - 2, "D")
    return x + w + 5


# ---------------------------------------------------------------------------
# 综合 / 休息
# ---------------------------------------------------------------------------
def s_double_deck(c: Canvas, x: int, G: int, p: dict) -> int:
    """上下双层：下层尖刺，上层单向平台桥。"""
    w = p.get("w", 10)
    c.ground(x, x + w + 4, G)
    for k in range(2, w + 2):
        c.set(x + k, G - 1, "^" if k % 3 != 0 else "X")
    c.hline(x + 2, x + 3 + w, G - 2, "=")
    return x + w + 5


def s_fork(c: Canvas, x: int, G: int, p: dict) -> int:
    """上下分岔：上层单向平台 + 锯齿，下层尖刺 + 弹簧。"""
    w = p.get("w", 10)
    c.ground(x, x + w + 4, G)
    for k in range(3, w + 2):
        c.set(x + k, G - 1, "^")
    for k in range(0, w, 3):
        c.hline(x + 2 + k, x + 4 + k, G - 2, "=")
    c.set(x + 3 + w, G - 1, "S")
    return x + w + 5


def s_checkpoint(c: Canvas, x: int, G: int, p: dict) -> int:
    n = p.get("n", 5)
    c.ground(x, x + n - 1, G)
    c.put(x + n // 2, G - 1, "K")
    return x + n


def s_saw_gauntlet(c: Canvas, x: int, G: int, p: dict) -> int:
    w = p.get("w", 9)
    c.ground(x, x + w + 4, G)
    c.saw(x + 2, G - 2, x + 2 + w, G - 2, p.get("speed", 95))
    for k in (4, 8):
        if k < w + 2:
            c.set(x + k, G - 5, "X")
    return x + w + 5


SEGMENTS = {
    "flat": s_flat, "gap": s_gap, "double_gap": s_double_gap,
    "step_up": s_step_up, "step_down": s_step_down, "hill": s_hill,
    "stairs": s_stairs, "islands": s_islands, "floating_steps": s_floating_steps,
    "arch": s_arch,
    "spring_mesa": s_spring_mesa, "spring_river": s_spring_river,
    "spring_wall": s_spring_wall, "spring_chain": s_spring_chain,
    "spring_over_saw": s_spring_over_saw,
    "spikes": s_spikes, "spike_valley": s_spike_valley, "spike_tunnel": s_spike_tunnel,
    "saw_floor": s_saw_floor, "saw_pit": s_saw_pit, "saw_patrol_h": s_saw_patrol_h,
    "saw_patrol_v": s_saw_patrol_v, "hazard_patrol": s_hazard_patrol,
    "saw_corridor": s_saw_corridor,
    "crumble_bridge": s_crumble_bridge, "crumble_stairs": s_crumble_stairs,
    "trap_floor": s_trap_floor,
    "ice_run": s_ice_run, "ice_gap": s_ice_gap, "ice_saw": s_ice_saw,
    "rail_high": s_rail_high, "rail_low": s_rail_low, "lift": s_lift,
    "rail_diagonal": s_rail_diagonal, "rail_relay": s_rail_relay,
    "oneway_bridge": s_oneway_bridge, "oneway_ramp": s_oneway_ramp,
    "oneway_spikes": s_oneway_spikes,
    "portal_leap": s_portal_leap, "portal_detour": s_portal_detour,
    "portal_twist": s_portal_twist,
    "switch_gate": s_switch_gate, "gate_gauntlet": s_gate_gauntlet,
    "switch_portal_gate": s_switch_portal_gate,
    "double_deck": s_double_deck, "fork": s_fork, "checkpoint": s_checkpoint,
    "saw_gauntlet": s_saw_gauntlet,
}


def compose_horizontal(name: str, theme: str, seed: int,
                       chain: list[tuple[str, dict]], h: int = 20,
                       base: int | None = None) -> Canvas:
    """按顺序拼接构件，估算总宽并生成 Canvas。"""
    G = base if base is not None else h - 3
    probe = Canvas(4000, h, theme, name, seed, G)
    px = 2
    for seg, params in chain:
        px = SEGMENTS[seg](probe, px, G, params)
    width = px + 8
    c = Canvas(width, h, theme, name, seed, G)
    x = 2
    for seg, params in chain:
        x = SEGMENTS[seg](c, x, G, params)
    c.ground(x, c.w - 1, G)
    c.put(2, G - 1, "P")
    c.put(c.w - 3, G - 1, "G")
    return c
