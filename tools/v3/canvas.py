#!/usr/bin/env python3
"""关卡画布：字符网格 + 机关指令 + 收集品计数，供 v2 关卡生成器使用。"""
from __future__ import annotations

import random
from pathlib import Path

T = 40
ALLOWED = set(".#=PGC^SBKXEDI")
THEMES = ["cream", "sky", "mint", "lavender", "peach", "sunset"]


class Canvas:
    def __init__(self, w: int, h: int, theme: str = "cream", name: str = "",
                 seed: int = 1, base: int | None = None):
        self.w = w
        self.h = h
        self.theme = theme
        self.name = name
        self.seed = seed
        self.rng = random.Random(seed * 2654435761)
        self.grid = [["."] * w for _ in range(h)]
        self.directives: list[str] = []
        self.base = base if base is not None else h - 3
        self.spawn = None
        self.goal = None
        self.cells: list[tuple[int, int]] = []

    def get(self, x: int, y: int) -> str:
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.grid[y][x]
        return "."

    def set(self, x: int, y: int, ch: str) -> None:
        assert ch in ALLOWED, ch
        if 0 <= x < self.w and 0 <= y < self.h:
            self.grid[y][x] = ch

    def fill(self, x: int, y: int, w: int, h: int, ch: str) -> None:
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                self.set(xx, yy, ch)

    def hline(self, x1: int, x2: int, y: int, ch: str) -> None:
        for xx in range(x1, x2 + 1):
            self.set(xx, y, ch)

    def ground(self, x1: int, x2: int, row: int | None = None, ch: str = "#") -> None:
        r = self.base if row is None else row
        for xx in range(x1, x2 + 1):
            for yy in range(r, self.h):
                self.set(xx, yy, ch)

    def solid(self, x: int, y_top: int, w: int, h: int = 1, ch: str = "#") -> None:
        self.fill(x, y_top, w, h, ch)

    def put(self, x: int, y: int, ch: str) -> None:
        """放置 P/G/C/K/S/E/D/X/^/B/=，不覆盖实心地形。"""
        if self.get(x, y) in ("#", "I", "B", "D", "X", "^", "S", "K", "E", "P", "G", "C"):
            return
        self.set(x, y, ch)
        if ch == "P":
            self.spawn = (x, y)
        elif ch == "G":
            self.goal = (x, y)
        elif ch == "C":
            self.cells.append((x, y))

    def add_c(self, x: int, y: int) -> None:
        assert len(self.cells) < 3, f"too many C: {self.name}"
        self.put(x, y, "C")

    def directive(self, line: str) -> None:
        self.directives.append(line)

    def platform(self, x1: int, y1: int, x2: int, y2: int, speed: float) -> None:
        self.directive(f"platform={x1},{y1},{x2},{y2},{speed}")

    def hazard(self, x1: int, y1: int, x2: int, y2: int, speed: float) -> None:
        self.directive(f"hazard={x1},{y1},{x2},{y2},{speed}")

    def saw(self, x1: int, y1: int, x2: int, y2: int, speed: float) -> None:
        self.directive(f"saw={x1},{y1},{x2},{y2},{speed}")

    def portal(self, x1: int, y1: int, x2: int, y2: int) -> None:
        self.directive(f"portal={x1},{y1},{x2},{y2}")

    def render(self) -> str:
        lines = [f"name={self.name}", f"theme={self.theme}"]
        lines.extend(self.directives)
        lines.append("---")
        for row in self.grid:
            lines.append("".join(row))
        return "\n".join(lines) + "\n"

    def write(self, path: Path) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(self.render(), encoding="utf-8")

    def occupied_cells(self) -> set[tuple[int, int]]:
        return {(x, y) for y in range(self.h) for x in range(self.w)
                if self.grid[y][x] != "."}
