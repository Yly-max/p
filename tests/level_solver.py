#!/usr/bin/env python3
"""离线关卡可达性检查（仅标准库）。

复用 tools/v2/reach.py 的物理模型（跑速 300、跳跃 680、弹簧 1000、重力 1900、网格 40px），
对全部 data/levels/level_*.txt 做结构校验与可达性求解：
  1. 出生点能否到达终点；2. 三枚收集品是否都能在可达路线上拾取。
运行：python tests/level_solver.py
"""
from __future__ import annotations

import importlib.util
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEVEL_DIR = ROOT / "data" / "levels"


def _load_reach():
    spec = importlib.util.spec_from_file_location("reach", ROOT / "tools" / "v3" / "reach.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def main() -> int:
    reach = _load_reach()
    files = sorted(LEVEL_DIR.glob("level_*.txt"))
    if not files:
        print("未找到关卡文件", file=sys.stderr)
        return 1
    results = []
    for path in files:
        data = reach.parse_level_text(path.read_text(encoding="utf-8"))
        errs = reach.validate(data)
        if errs:
            print(f"{path.name}: 结构错误 {errs[:2]}")
            results.append(False)
            continue
        ok, detail = reach.analyze(data)
        results.append(ok)
        if not ok:
            print(f"{path.name}: 可达性失败 {detail}")
    ok_cnt = sum(1 for r in results if r)
    print(f"{ok_cnt}/{len(files)} 关卡通过结构校验与可达性检查")
    print("ALL OK" if all(results) else "SOME FAILED")
    return 0 if all(results) else 1


if __name__ == "__main__":
    raise SystemExit(main())
