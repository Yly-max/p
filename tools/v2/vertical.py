#!/usr/bin/env python3
"""v2 立体关卡构造器：竖塔、双竖井、螺旋、弹珠塔、传送塔、锯齿塔。"""
from __future__ import annotations

from canvas import Canvas


def v_zigzag(name: str, theme: str, seed: int, steps: int = 12,
             cols=(3, 9, 15), seq=(0, 1, 2, 1), saw_every: int = 0,
             gate_step: int = -1) -> Canvas:
    """之字云梯：四拍循环单向平台逐层上升 2 行，顶端实心台 + 终点。"""
    W = 21
    H = 2 * steps + 9
    c = Canvas(W, H, theme, name, seed, H - 3)
    G = c.base
    c.ground(0, W - 1, G)
    c.put(2, G - 1, "P")
    if gate_step >= 0:
        c.put(4, G - 1, "E")
    for i in range(steps):
        row = G - 2 * (i + 1)
        col = cols[seq[i % len(seq)]]
        c.hline(col, col + 2, row, "=")
        if gate_step == i:
            c.set(col + 1, row, "D")
        if saw_every and i > 0 and i % saw_every == 0:
            c.set(col + 1, row - 1, "X")
    top_row = G - 2 * steps - 2
    c.solid(8, top_row, 5, 1)
    c.put(10, top_row - 1, "G")
    return c


def v_shaft_pair(name: str, theme: str, seed: int, n_up: int = 10,
                 n_down: int = 8, saws: int = 0, portals: bool = False) -> Canvas:
    """双竖井：左侧弹簧/云梯上升，顶部横桥，右侧逐层下降。"""
    W = 23
    H = 2 * (n_up + 2) + 9
    c = Canvas(W, H, theme, name, seed, H - 3)
    G = c.base
    c.ground(0, W - 1, G)
    c.put(2, G - 1, "P")
    c.put(3, G - 1, "S")
    # 左井：单向平台交错
    for i in range(n_up):
        row = G - 2 * (i + 1)
        col = 2 if i % 2 == 0 else 7
        c.hline(col, col + 2, row, "=")
        if saws and i == n_up // 2:
            c.set(col + 1, row - 1, "X")
    top = G - 2 * (n_up + 1)
    c.solid(3, top, 15, 2)
    c.put(9, top - 1, "K")
    # 右井：实心交错台阶向下
    for i in range(n_down):
        row = top + 2 + 2 * i
        if row >= G - 2:
            break
        col = 16 if i % 2 == 0 else 12
        c.solid(col, row, 3, 1)
    if portals:
        c.portal(17, top - 1, 20, G - 1)
    c.put(19, G - 1, "G")
    return c


def v_spiral(name: str, theme: str, seed: int, turns: int = 6,
             saws: int = 0) -> Canvas:
    """螺旋塔：每 4 级沿四个方位绕塔盘旋上升，间距 2 格可跳。"""
    W = 23
    n = turns * 4
    H = 2 * n + 9
    c = Canvas(W, H, theme, name, seed, H - 3)
    G = c.base
    c.ground(0, W - 1, G)
    c.put(2, G - 1, "P")
    spots = [(2, 3), (7, 3), (12, 3), (17, 3)]
    seq = [0, 1, 2, 3, 2, 1]
    for i in range(n):
        row = G - 2 * (i + 1)
        col, w = spots[seq[i % len(seq)]]
        c.hline(col, col + w - 1, row, "=")
        if saws and i > 1 and i % (saws + 2) == 0:
            c.set(col + 1, row - 1, "X")
    top = G - 2 * n - 2
    c.solid(3, top, 17, 1)
    c.put(19, top - 1, "G")
    return c


def v_pinball(name: str, theme: str, seed: int, levels: int = 5,
              saws: int = 0) -> Canvas:
    """弹珠塔：左右交替的实心挡板 + 弹簧，逐级弹向高处。"""
    W = 21
    H = 4 * levels + 12
    c = Canvas(W, H, theme, name, seed, H - 3)
    G = c.base
    c.ground(0, W - 1, G)
    c.put(1, G - 1, "P")
    for i in range(levels):
        row = G - 4 * i - 2
        if i % 2 == 0:
            c.solid(3, row, 6, 1)
            c.put(7, row - 1, "S")
        else:
            c.solid(12, row, 6, 1)
            c.put(13, row - 1, "S")
        if saws and i > 0:
            c.set(10 if i % 2 == 0 else 9, row - 2, "X")
    top = G - 4 * levels - 2
    c.solid(7, top, 7, 1)
    c.put(10, top - 1, "G")
    return c


def v_portal_tower(name: str, theme: str, seed: int, rooms: int = 4,
                   gate: bool = False) -> Canvas:
    """传送塔：左右交替的跃迁平台，每级由传送门向上送 5 行。"""
    W = 21
    H = 5 * rooms + 11
    c = Canvas(W, H, theme, name, seed, H - 3)
    G = c.base
    c.ground(0, W - 1, G)
    c.put(1, G - 1, "P")
    slabs = []
    for i in range(rooms + 1):
        row = G - 5 * i - 1
        col = 2 if i % 2 == 0 else 13
        c.solid(col, row, 5, 1)
        slabs.append((col, row))
    for i in range(rooms):
        c0, r0 = slabs[i]
        c1, r1 = slabs[i + 1]
        # 同一块板上「入口在 +1、出口在 +4」，避免两对传送门共格
        c.portal(c0 + 4, r0 - 1, c1 + 1, r1 - 1)
        if gate and i == rooms // 2:
            c.put(c0 + 2, r0 - 1, "E")
            c.set(c1 + 3, r1 - 1, "D")
    last_col, last_row = slabs[-1]
    c.put(last_col + 2, last_row - 1, "G")
    return c


def v_mega_tower(name: str, theme: str, seed: int, units: int = 4,
                 saw_units=(), gate_units=(), portal_shortcut: bool = False) -> Canvas:
    """终焉通天塔：每层「左→中→中→右」四步上升 8 行，带尖刺平台与闸门。"""
    W = 25
    fr = 8 * units + 10
    H = fr + 3
    c = Canvas(W, H, theme, name, seed, H - 3)
    G = c.base
    c.ground(0, W - 1, G)
    c.put(2, G - 1, "P")
    row = G - 2
    for u in range(units):
        c.hline(4, 6, row, "=")
        row -= 2
        c.hline(9, 11, row, "=")
        row -= 2
        c.solid(14, row, 5, 2)
        if u in saw_units:
            c.set(16, row - 1, "X")
        if u in gate_units:
            c.set(16, row - 1, "D")
            c.put(4, row + 3, "E")
        if u == units // 2:
            c.put(15, row - 1, "K")
        row -= 2
        c.hline(9, 11, row, "=")
        row -= 2
    if portal_shortcut:
        c.portal(3, G - 2, 16, row)
    c.solid(10, row + 2, 5, 2)
    c.put(12, row + 1, "G")
    return c


VERTICAL = {
    "zigzag": v_zigzag,
    "shafts": v_shaft_pair,
    "spiral": v_spiral,
    "pinball": v_pinball,
    "portal_tower": v_portal_tower,
    "mega_tower": v_mega_tower,
}
