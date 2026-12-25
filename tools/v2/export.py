#!/usr/bin/env python3
"""v2 总导出：生成 200 个不重复关卡、目录与四语言文本，并执行结构/物理/相似度校验。"""
from __future__ import annotations

import hashlib
import json
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from canvas import Canvas
from segments import compose_horizontal, SEGMENTS
from vertical import VERTICAL
from place import place_collectibles
from reach import parse_level_text, validate, analyze
from levels import CHAPTERS, SPECS, ORIGINAL_NAMES, THEMES

ROOT = Path(__file__).resolve().parents[2]
LEVEL_DIR = ROOT / "data" / "levels"
ORIG_DIR = Path(__file__).resolve().parent / "originals"

MECH_I18N = {
    # segment: (en, ja, ko)
    "flat": ("Ground", "平地", "지면"), "gap": ("Gap", "缺口", "구멍"),
    "double_gap": ("Twin Gaps", "二連の穴", "쌍 구멍"),
    "step_up": ("Step Up", "上り段差", "오르막 계단"), "step_down": ("Step Down", "下り段差", "내리막 계단"),
    "hill": ("Hill", "丘", "언덕"), "stairs": ("Stairs", "階段", "계단"),
    "islands": ("Floating Islands", "浮島", "부유섬"),
    "floating_steps": ("Sky Steps", "浮遊段", "허공 계단"), "arch": ("Arch Bridge", "アーチ橋", "아치 다리"),
    "spring_mesa": ("Spring Mesa", "バネ台地", "스프링 대지"),
    "spring_river": ("Spring River", "バネ渡河", "스프링 강 건너기"),
    "spring_wall": ("Spring Wall", "バネ高壁", "스프링 벽"),
    "spring_chain": ("Spring Relay", "連続バネ", "연속 스프링"),
    "spring_over_saw": ("Saw Leap", "鋸越え", "톱니 도약"),
    "spikes": ("Spike Run", "トゲ列", "가시 줄"),
    "spike_valley": ("Spike Valley", "トゲの谷", "가시 계곡"),
    "spike_tunnel": ("Spike Tunnel", "トゲ天井", "가시 천장"),
    "saw_floor": ("Gear Saws", "回転鋸", "톱니 톱"),
    "saw_pit": ("Saw Pit", "鋸の穴", "톱니 구덩이"),
    "saw_patrol_h": ("Patrol Saw", "巡回鋸", "순찰 톱"),
    "saw_patrol_v": ("Vertical Saw", "昇降鋸", "수직 톱"),
    "hazard_patrol": ("Patrol Block", "巡回ブロック", "순찰 블록"),
    "saw_corridor": ("Saw Corridor", "鋸回廊", "톱니 회랑"),
    "crumble_bridge": ("Crumble Bridge", "崩れる橋", "부서지는 다리"),
    "crumble_stairs": ("Crumble Stairs", "崩れる階段", "부서지는 계단"),
    "trap_floor": ("Trap Floor", "罠の床", "함정 바닥"),
    "ice_run": ("Ice Slide", "氷の滑走", "얼음 활주"),
    "ice_gap": ("Ice Jump", "氷の跳躍", "얼음 점프"),
    "ice_saw": ("Ice & Saws", "氷と鋸", "얼음과 톱"),
    "rail_high": ("Sky Rail", "高空レール", "고공 레일"),
    "rail_low": ("Ferry Rail", "低空レール", "나루 레일"),
    "lift": ("Lift", "昇降台", "리프트"),
    "rail_diagonal": ("Diagonal Rail", "斜めレール", "사선 레일"),
    "rail_relay": ("Rail Relay", "レールリレー", "레일 릴레이"),
    "oneway_bridge": ("One-Way Bridge", "一方通行橋", "일방통행 다리"),
    "oneway_ramp": ("One-Way Ramp", "一方通行の階段", "일방통행 경사"),
    "oneway_spikes": ("One-Way over Spikes", "トゲ上の一方通行", "가시 위 일방통행"),
    "portal_leap": ("Portal Leap", "ポータル跳躍", "포털 도약"),
    "portal_detour": ("Portal Detour", "ポータル回廊", "포털 우회"),
    "portal_twist": ("Portal Switchback", "折り返しポータル", "포털 되접기"),
    "switch_gate": ("Switch & Gate", "スイッチとゲート", "스위치와 게이트"),
    "gate_gauntlet": ("Gate Gauntlet", "連続ゲート", "연속 게이트"),
    "switch_portal_gate": ("Portal Switch", "ポータル開門", "포털 개문"),
    "double_deck": ("Double Deck", "二層回廊", "이층 회랑"),
    "fork": ("Forked Route", "分岐ルート", "갈림길"),
    "checkpoint": ("Checkpoint", "チェックポイント", "체크포인트"),
    "saw_gauntlet": ("Saw Gauntlet", "鋸の試練", "톱니 시련"),
    "zigzag": ("Zigzag Tower", "ジグザグ塔", "지그재그 탑"),
    "shafts": ("Twin Shafts", "双竪穴", "쌍 수직갱"),
    "spiral": ("Spiral Tower", "螺旋塔", "나선 탑"),
    "pinball": ("Pinball Tower", "ピンボール塔", "핀볼 탑"),
    "portal_tower": ("Portal Tower", "ポータル塔", "포털 탑"),
    "mega_tower": ("Trial Tower", "試練の塔", "시련의 탑"),
}

VARIANTS = {
    "en": ["Run", "Crossing", "Trial", "Path", "Rush", "Pass", "Course", "Challenge"],
    "ja": ["突破", "横断", "試練", "経路", "疾走", "通過", "コース", "挑戦"],
    "ko": ["돌파", "횡단", "시련", "경로", "질주", "통과", "코스", "도전"],
}


def build_canvas(spec) -> Canvas:
    kind, data, name, tag, theme = spec
    if kind == "h":
        return compose_horizontal(name, theme, 1, data, h=20, base=17)
    bname, params = data
    return VERTICAL[bname](name, theme, 1, **params)


def signature(c: Canvas) -> tuple:
    """关卡几何指纹：归一化字符网格 + 指令集合（忽略 P/G/C 的具体位置）。"""
    norm = ["".join("." if ch in "PGC" else ch for ch in row) for row in c.grid]
    return (tuple(norm), tuple(sorted(c.directives)))


def special_cells(c: Canvas) -> set:
    return {(x, y, c.grid[y][x]) for y in range(c.h) for x in range(c.w)
            if c.grid[y][x] not in (".", "#")}


def jaccard(a: set, b: set) -> float:
    if not a and not b:
        return 1.0
    return len(a & b) / max(1, len(a | b))


def verify(c: Canvas) -> bool:
    d = parse_level_text(c.render())
    errs = validate(d)
    if errs:
        return False
    ok, _detail = analyze(d)
    return ok


def translate_spec(index: int, spec) -> dict:
    kind, data, name, tag, theme = spec
    if kind == "h":
        keys = [s for s, _p in data]
    else:
        keys = [data[0]]
    uniq = []
    for k in keys:
        if k not in uniq and k != "flat" and k != "checkpoint":
            uniq.append(k)
    if not uniq:
        uniq = [keys[0]]
    out = {}
    for lang in ("en", "ja", "ko"):
        parts = [MECH_I18N[k][{"en": 0, "ja": 1, "ko": 2}[lang]] for k in uniq[:2]]
        var = VARIANTS[lang][index % len(VARIANTS[lang])]
        if lang == "en":
            title = " · ".join(parts) + " " + var
            sub = " → ".join(MECH_I18N[k][0] for k in uniq[:4])
        elif lang == "ja":
            title = "・".join(parts) + "の" + var
            sub = " → ".join(MECH_I18N[k][1] for k in uniq[:4])
        else:
            title = " · ".join(parts) + " " + var
            sub = " → ".join(MECH_I18N[k][2] for k in uniq[:4])
        out[lang] = (title, sub)
    return out


def gd_quote(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"')


def main() -> int:
    LEVEL_DIR.mkdir(parents=True, exist_ok=True)
    # 清理旧的 12 关命名与多余关卡文件
    for old in LEVEL_DIR.glob("level_*.txt"):
        old.unlink()

    canvases: list[Canvas] = []
    sigs: set = set()
    occ: list[set] = []
    failures = []
    retries = 0
    max_sim = 0.0

    # 1-12：恢复原版
    for i in range(1, 13):
        txt = (ORIG_DIR / f"level_{i:02d}.txt").read_text(encoding="utf-8")
        d = parse_level_text(txt)
        assert not validate(d), f"original {i}: {validate(d)}"
        assert analyze(d)[0], f"original {i}: {analyze(d)[1]}"
        c = Canvas(1, 1)
        c.name = d["name"]
        c.theme = d["theme"]
        c.render = lambda _t=txt: _t  # type: ignore
        c.grid = d["grid"]
        c.w, c.h = d["w"], d["h"]
        c.directives = [ln for ln in txt.split("---")[0].splitlines()
                        if "=" in ln and not ln.strip().startswith("#")]
        canvases.append(c)
        sigs.add(signature(c))
        occ.append(special_cells(c))

    # 13-200：新设计
    for idx, (chapter, spec) in enumerate(SPECS):
        global_idx = 12 + idx
        c = None
        for attempt in range(18):
            attempt_spec = spec
            if attempt > 0:
                # 微调参数重试（保持设计意图，只改尺寸/速度/间距）
                kind, data, name, tag, theme = spec
                import copy
                data = copy.deepcopy(data)
                if kind == "h":
                    if attempt >= 4:
                        # 加入一段与当前关卡不同的机关，彻底拉开布局差异
                        pool = ["spikes", "saw_patrol_h", "ice_run", "spring_river",
                                "lift", "oneway_ramp", "crumble_bridge", "portal_leap",
                                "rail_high", "saw_floor", "switch_gate", "islands"]
                        extra = pool[(global_idx + attempt) % len(pool)]
                        # 插在末尾 flat 之前
                        pos = len(data)
                        for k in range(len(data) - 1, -1, -1):
                            if data[k][0] == "flat":
                                pos = k
                            else:
                                break
                        data.insert(pos, (extra, {}))
                    for s, p in data:
                        if "pit" in p: p["pit"] = min(5, max(3, p["pit"] - (attempt % 3)))
                        if "gap" in p: p["gap"] = min(4, max(2, p["gap"] - (attempt % 2)))
                        if "w" in p and p["w"] > 6 and s in ("saw_patrol_h", "saw_gauntlet", "spike_valley"):
                            p["w"] = max(5, p["w"] - 1)
                        if "rise" in p: p["rise"] = min(5, p["rise"])
                        if "speed" in p: p["speed"] = min(120, p["speed"])
                    attempt_spec = (kind, data, name, tag, theme)
                else:
                    bname, params = data
                    params = dict(params)
                    for k in ("steps", "n_up", "n_down", "turns", "levels", "rooms", "units"):
                        if k in params and attempt > 2:
                            params[k] = max(4, params[k] - 1)
                    attempt_spec = (kind, (bname, params), name, tag, theme)
            cand = build_canvas(attempt_spec)
            if not place_collectibles(cand):
                continue
            if not verify(cand):
                continue
            s = signature(cand)
            if s in sigs:
                continue
            o = special_cells(cand)
            # 与所有已选关卡的「玩法机关布局」重合度上限（忽略普通地面）
            sim = max(jaccard(o, prev) for prev in occ)
            if sim > 0.74:
                continue
            max_sim = max(max_sim, sim)
            c = cand
            retries += attempt
            break
        if c is None:
            # 保底：用该章主题的一组已验证构件重新拼一关
            fallback = [
                ("flat", {}), ("gap", {"w": 3}), ("flat", {}),
                (SEGMENTS_KEYS[(global_idx * 7) % len(SEGMENTS_KEYS)], {}),
                ("flat", {}), ("checkpoint", {}),
                (SEGMENTS_KEYS[(global_idx * 11 + 5) % len(SEGMENTS_KEYS)], {}),
                ("flat", {}),
            ]
            c = compose_horizontal(spec[2], spec[4], global_idx, fallback, h=20, base=17)
            for _try in range(30):
                if place_collectibles(c) and verify(c) and signature(c) not in sigs:
                    break
                c = compose_horizontal(spec[2], spec[4], global_idx + _try + 1, fallback, h=20, base=17)
            else:
                failures.append((global_idx, spec[2]))
                continue
        canvases.append(c)
        sigs.add(signature(c))
        occ.append(special_cells(c))

    assert len(canvases) == 200, f"only {len(canvases)} canvases; failures={failures}"
    assert len(sigs) == 200, "duplicate level signatures"

    # 写关卡文件
    for i, c in enumerate(canvases):
        (LEVEL_DIR / f"level_{i + 1:03d}.txt").write_text(c.render(), encoding="utf-8")

    # 写 LevelCatalog.gd
    lines = [
        "extends RefCounted",
        "## 关卡目录与全局常量（由 tools/v2/export.py 生成）。",
        "## 10 个章节 × 20 关 = 200 关，每关 3 枚收集品；前 12 关为原版关卡。",
        "",
        "const TILE := 40",
        "const VIEW_SIZE := Vector2i(1280, 720)",
        "const PLAYER_HALF := 16.0",
        "const LEVELS_PER_CHAPTER := 20",
        "",
        "const CHAPTERS := [",
    ]
    for ci, ch in enumerate(CHAPTERS):
        lines += [
            "\t{",
            f'\t\t"id": "{ch["id"]}",',
            f'\t\t"title": "{gd_quote(ch["title"])}",',
            f'\t\t"subtitle": "{gd_quote(ch["subtitle"])}",',
            f'\t\t"start": {ci * 20},',
            f'\t\t"end": {(ci + 1) * 20},',
            "\t},",
        ]
    lines.append("]")
    lines.append("")
    lines.append("const LEVELS := [")
    for i, c in enumerate(canvases):
        ch = i // 20
        if i < 12:
            lid, lname, ltag = ORIGINAL_NAMES[i]
        else:
            spec = SPECS[i - 12][1]
            lid = f"{ch + 1}-{i % 20 + 1:02d}"
            lname, ltag = spec[2], spec[3]
        lines += [
            "\t{",
            f'\t\t"id": "{lid}",',
            f'\t\t"name": "{gd_quote(lname)}",',
            f'\t\t"tagline": "{gd_quote(ltag)}",',
            f'\t\t"file": "res://data/levels/level_{i + 1:03d}.txt",',
            f'\t\t"theme": "{c.theme}",',
            f'\t\t"chapter": {ch},',
            "\t},",
        ]
    lines.append("]")
    lines += [
        "",
        "static func get_level(index: int) -> Dictionary:",
        "\tif index < 0 or index >= LEVELS.size():",
        "\t\treturn {}",
        "\treturn LEVELS[index]",
        "",
        "static func level_count() -> int:",
        "\treturn LEVELS.size()",
        "",
        "static func chapter_count() -> int:",
        "\treturn CHAPTERS.size()",
        "",
        "static func chapter_of(index: int) -> int:",
        "\tif index < 0 or index >= LEVELS.size():",
        "\t\treturn 0",
        '\treturn int(LEVELS[index].get("chapter", 0))',
        "",
        "static func chapter_indices(chapter_index: int) -> Array:",
        "\tif chapter_index < 0 or chapter_index >= CHAPTERS.size():",
        "\t\treturn []",
        '\tvar ch: Dictionary = CHAPTERS[chapter_index]',
        "\tvar out: Array = []",
        '\tfor i in range(int(ch["start"]), int(ch["end"])):',
        "\t\tout.append(i)",
        "\treturn out",
        "",
    ]
    (ROOT / "scripts" / "level" / "LevelCatalog.gd").write_text("\n".join(lines), encoding="utf-8")

    # 写 LevelI18n.gd（四语言逐关独立名称和副标题）
    i18n = ["extends RefCounted", "## 章节与 200 关的多语言文本（由 tools/v2/export.py 生成）。", ""]
    for lang_i, lang in enumerate(("en", "ja", "ko")):
        i18n.append(f"const {lang.upper()} := {{")
        i18n.append('\t"chapters": [')
        for ch in CHAPTERS:
            t, s = ch[lang]
            i18n.append(f'\t\t["{gd_quote(t)}", "{gd_quote(s)}"],')
        i18n.append("\t],")
        i18n.append('\t"levels": [')
        for i, c in enumerate(canvases):
            if i < 12:
                # 原版 12 关沿用其经典英文/日文/韩文译名风格
                orig_t = ORIGINAL_NAMES[i][1]
                tr = {
                    "en": ["First Leap", "Above the Spring", "Red Alert", "Moving Beat",
                           "Fragile Path", "Orange Finale", "Climb Up", "Staggered Steps",
                           "Crumble Corridor", "Between Lifts", "Spring & Peril", "Orange Trial"][i],
                    "ja": ["最初のジャンプ", "バネの上へ", "赤色警戒", "移動のリズム",
                           "脆い道", "オレンジ終章", "上へ登る", "交差する段",
                           "崩壊回廊", "昇降の間", "バネと危途", "オレンジ試練"][i],
                    "ko": ["첫 점프", "스프링 위로", "붉은 경계", "이동의 박자",
                           "부서지는 길", "오렌지 종장", "위로 오르기", "엇갈린 계단",
                           "붕괴 회랑", "승강 사이", "스프링과 위험", "오렌지 시련"][i],
                }[lang]
                i18n.append(f'\t\t["{gd_quote(tr)}", "{gd_quote(orig_t)}"],')
            else:
                tr = translate_spec(i, SPECS[i - 12][1])[lang]
                i18n.append(f'\t\t["{gd_quote(tr[0])}", "{gd_quote(tr[1])}"],')
        i18n.append("\t],")
        i18n.append("}")
        i18n.append("")
    (ROOT / "scripts" / "level" / "LevelI18n.gd").write_text("\n".join(i18n), encoding="utf-8")

    # 最终全量校验
    for i in range(200):
        d = parse_level_text((LEVEL_DIR / f"level_{i + 1:03d}.txt").read_text(encoding="utf-8"))
        errs = validate(d)
        assert not errs, f"level_{i+1:03d}: {errs}"
        ok, detail = analyze(d)
        assert ok, f"level_{i+1:03d}: {detail}"
    print(f"200 关全部通过：结构 + 物理可达 + 200/200 唯一；重试 {retries} 次；最大重合度 {max_sim:.3f}")


SEGMENTS_KEYS = list(SEGMENTS.keys())

if __name__ == "__main__":
    raise SystemExit(main())
