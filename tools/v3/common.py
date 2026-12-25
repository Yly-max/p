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
