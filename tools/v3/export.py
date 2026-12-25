#!/usr/bin/env python3
"""v3 精品 60 关总导出：关卡文件、目录、四语言逐关寄语与章节尾语。"""
from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import materialize
from reach import parse_level_text, validate, analyze
from ch1 import CHAPTER1
from ch2 import CHAPTER2
from ch3 import CHAPTER3
from ch4 import CHAPTER4
from ch5 import CHAPTER5
from ch6 import CHAPTER6

ROOT = Path(__file__).resolve().parents[2]
LEVEL_DIR = ROOT / "data" / "levels"
CHAPTERS_DATA = [CHAPTER1, CHAPTER2, CHAPTER3, CHAPTER4, CHAPTER5, CHAPTER6]

CHAPTER_META = [
    {"title": "第一章 · 起跳", "subtitle": "跑、跳、落点与收集的第一支短曲",
     "en": ("Chapter 1 · First Leap", "Running, landing and the rhythm of a jump"),
     "ja": ("第1章 · 最初の跳躍", "走る・着地する・集める最初の短い曲"),
     "ko": ("1장 · 첫 도약", "달리기, 착지, 수집의 첫 짧은 선율"),
     "note": "你已经学会了离开地面。接下来，世界会开始回应你。",
     "note_en": "You have learned to leave the ground. Now the world begins to answer.",
     "note_ja": "地面を離れることを覚えた。次は、世界があなたに応えはじめる。",
     "note_ko": "땅을 떠나는 법을 배웠다. 이제 세상이 너에게 응답하기 시작한다."},
    {"title": "第二章 · 弹力", "subtitle": "弹簧与单向平台，让路向上延伸",
     "en": ("Chapter 2 · Bounce", "Springs and one-way platforms open the sky"),
     "ja": ("第2章 · 弾力", "バネと一方通行で空へ道が伸びる"),
     "ko": ("2장 · 탄력", "스프링과 일방통행으로 길이 하늘로 뻗는다"),
     "note": "向上的路一旦打开，就再也回不到只看前方的视角。",
     "note_en": "Once a way upward opens, you never see the world as flat again.",
     "note_ja": "上へ伸びる道が開いた以上、もう正面しか見ない視点には戻れない。",
     "note_ko": "위로 향하는 길이 열리면, 앞만 보던 시선으로는 돌아갈 수 없다."},
    {"title": "第三章 · 锋芒", "subtitle": "尖刺与齿轮锯齿，把动作收窄到刚好",
     "en": ("Chapter 3 · Sharp Edge", "Spikes and gear saws sharpen every decision"),
     "ja": ("第3章 · 鋭い刃", "トゲと回転鋸が一歩を研ぎ澄ます"),
     "ko": ("3장 · 날카로움", "가시와 톱니가 한 걸음을 날카롭게 벼린다"),
     "note": "锋利没有让你变慢，它只是让每一次决定更清楚。",
     "note_en": "Sharpness didn't slow you down — it made every choice clearer.",
     "note_ja": "鋭さはあなたを遅くしたのではない。決断を鮮明にしただけだ。",
     "note_ko": "날카로움이 너를 늦추진 않았다. 선택을 더 선명하게 했을 뿐이다."},
    {"title": "第四章 · 流转", "subtitle": "冰面、碎裂与移动平台，学会借势",
     "en": ("Chapter 4 · Flow", "Ice, crumbling tiles and moving platforms"),
     "ja": ("第4章 · 流転", "氷・崩壊・動く足場と勢いを読む"),
     "ko": ("4장 · 흐름", "얼음, 부서지는 발판, 움직이는平台와 흐름 읽기"),
     "note": "你开始顺着力走，而不是和它较劲。",
     "note_en": "You have started moving with the momentum instead of fighting it.",
     "note_ja": "力と争うのではなく、その流れに乗り始めた。",
     "note_ko": "힘과 맞서지 않고, 그 흐름을 타기 시작했다."},
    {"title": "第五章 · 折跃", "subtitle": "传送门与开关闸门，把空间折成谜题",
     "en": ("Chapter 5 · Fold", "Portals, switches and gates fold space into puzzles"),
     "ja": ("第5章 · 折り躍", "ポータルとスイッチが空間を謎に折りたたむ"),
     "ko": ("5장 · 접힘", "포털과 스위치가 공간을 퍼즐로 접는다"),
     "note": "空间不再是边界，而是一句可以从任意处接上的话。",
     "note_en": "Space is no longer a boundary, but a sentence you can pick up anywhere.",
     "note_ja": "空間は境界ではなく、どこからでも続けられる一文になった。",
     "note_ko": "공간은 경계가 아니라 어디서든 이어 쓸 수 한 문장이 되었다."},
    {"title": "第六章 · 归途", "subtitle": "全机关精炼综合，六十步的收束",
     "en": ("Chapter 6 · Way Home", "Every mechanic, refined — the final sixty steps"),
     "ja": ("第6章 · 帰り道", "すべての仕掛けを凝縮した六十歩の締めくくり"),
     "ko": ("6장 · 귀로", "모든 장치를 정제한 예순 걸음의 마무리"),
     "note": "六十步之后，你仍是最初那个方块——只是现在，你知道自己能去哪里。",
     "note_en": "Sixty steps later you are still the same square — only now you know where you can go.",
     "note_ja": "六十歩のあとも、あなたは最初の四角のまま。ただ今は、どこへ行けるかを知っている。",
     "note_ko": "예순 걸음 뒤에도 너는 처음 그 네모다. 다만 이제 어디로 갈 수 있는지 안다."},
]


def q(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"')


def main() -> int:
    LEVEL_DIR.mkdir(parents=True, exist_ok=True)
    for old in LEVEL_DIR.glob("level_*.txt"):
        old.unlink()

    canvases = []
    specs = []
    for ci, chapter in enumerate(CHAPTERS_DATA, 1):
        for li, sp in enumerate(chapter, 1):
            c = materialize(sp, ci * 100 + li)
            d = parse_level_text(c.render())
            assert not validate(d) and analyze(d)[0]
            canvases.append(c)
            specs.append((ci, li, sp))
    assert len(canvases) == 60
    for i, c in enumerate(canvases, 1):
        (LEVEL_DIR / f"level_{i:03d}.txt").write_text(c.render(), encoding="utf-8")

    # LevelCatalog.gd
    out = [
        "extends RefCounted",
        "## 关卡目录与全局常量（由 tools/v3/export.py 生成）。",
        "## 6 个章节 × 10 关 = 60 关，逐关手工设计；每关 3 枚收集品与一句通关寄语。",
        "",
        "const TILE := 40",
        "const VIEW_SIZE := Vector2i(1280, 720)",
        "const PLAYER_HALF := 16.0",
        "const LEVELS_PER_CHAPTER := 10",
        "",
        "const CHAPTERS := [",
    ]
    for ci, ch in enumerate(CHAPTER_META):
        out += [
            "\t{",
            f'\t\t"id": "chapter_{ci + 1}",',
            f'\t\t"title": "{q(ch["title"])}",',
            f'\t\t"subtitle": "{q(ch["subtitle"])}",',
            f'\t\t"note": "{q(ch["note"])}",',
            f'\t\t"start": {ci * 10},',
            f'\t\t"end": {(ci + 1) * 10},',
            "\t},",
        ]
    out.append("]")
    out.append("")
    out.append("const LEVELS := [")
    for i, (ci, li, sp) in enumerate(specs):
        out += [
            "\t{",
            f'\t\t"id": "{ci}-{li:02d}",',
            f'\t\t"name": "{q(sp["name"])}",',
            f'\t\t"tagline": "{q(sp["tag"])}",',
            f'\t\t"whisper": "{q(sp["whisper"])}",',
            f'\t\t"par": {float(sp["par"])},',
            f'\t\t"file": "res://data/levels/level_{i + 1:03d}.txt",',
            f'\t\t"theme": "{sp["theme"]}",',
            f'\t\t"chapter": {ci - 1},',
            "\t},",
        ]
    out.append("]")
    out += [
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
    (ROOT / "scripts" / "level" / "LevelCatalog.gd").write_text("\n".join(out), encoding="utf-8")

    # LevelI18n.gd：逐关四语言名称、玩法副标题与通关寄语
    i18n = ["extends RefCounted", "## 章节与 60 关的多语言文本（由 tools/v3/export.py 生成）。", ""]
    for lang in ("en", "ja", "ko"):
        i18n.append(f"const {lang.upper()} := {{")
        i18n.append('\t"chapters": [')
        for ch in CHAPTER_META:
            t, s = ch[lang]
            i18n.append(f'\t\t["{q(t)}", "{q(s)}"],')
        i18n.append("\t],")
        i18n.append('\t"notes": [')
        for ch in CHAPTER_META:
            i18n.append(f'\t\t"{q(ch["note_" + lang])}",')
        i18n.append("\t],")
        i18n.append('\t"levels": [')
        for _ci, _li, sp in specs:
            nm = sp[lang + "_name"]
            wh = sp[lang + "_whisper"]
            tg = sp["tag"] if lang == "zh_CN" else sp["tag"]
            i18n.append(f'\t\t["{q(nm)}", "{q(wh)}", "{q(wh)}"],')
        i18n.append("\t],")
        i18n.append("}")
        i18n.append("")
    (ROOT / "scripts" / "level" / "LevelI18n.gd").write_text("\n".join(i18n), encoding="utf-8")

    print("60 关导出完成：结构 + 物理可达 + 3 收集品 + 60 句寄语全部通过")


if __name__ == "__main__":
    raise SystemExit(main())
