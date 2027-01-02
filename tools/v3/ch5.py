#!/usr/bin/env python3
"""第五章 · 折跃：传送门与开关闸门，把空间和因果一起变成谜题。"""
from common import L, auto_k


def gate(c, x):
    # 四格高闸门（160px），无法靠普通跳跃翻越，只能由开关开启
    for r in range(11, 15):
        c.set(x, r, "D")


def b1(c):
    # 门之彼端：单向传送门跨过整片尖刺深沟
    c.ground(0, 9); c.ground(18, 37)
    c.portal(8, 14, 19, 14)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(5, 12); c.add_c(22, 12); c.add_c(30, 12)
    auto_k(c)


def b2(c):
    # 上层密室：传送到高台，再从高台另一扇门回到主路前方
    c.ground(0, 9); c.ground(10, 17, 9); c.ground(18, 35)
    c.portal(7, 14, 12, 8)
    c.portal(15, 8, 21, 14)
    c.put(2, 14, "P"); c.put(31, 14, "G")
    c.add_c(5, 13); c.add_c(13, 7); c.add_c(24, 12)


def b3(c):
    # 折返：两对门把路线折成一道 Z，上上下下再越过最后 3 格缺口
    c.ground(0, 8); c.ground(9, 15, 10); c.ground(16, 24)
    c.ground(28, 33)
    c.portal(6, 14, 11, 9)
    c.portal(13, 9, 18, 14)
    c.put(2, 14, "P"); c.put(31, 14, "G")
    c.add_c(4, 13); c.add_c(12, 8); c.add_c(21, 12)


def b4(c):
    # 开关：两级单向台把开关送到手边，踩下后打开主路闸门
    c.ground(0, 36)
    c.hline(9, 13, 13, "="); c.hline(15, 19, 11, "=")
    c.put(17, 10, "E")
    gate(c, 27)
    c.put(2, 14, "P"); c.put(34, 14, "G")
    c.add_c(11, 11); c.add_c(17, 8); c.add_c(31, 12)


def b5(c):
    # 门后开关：传送进上层房间踩开关，再落回主路穿过闸门
    c.ground(0, 9); c.ground(10, 16, 9); c.ground(17, 36)
    c.portal(7, 14, 11, 8)
    c.put(14, 8, "E")
    gate(c, 22)
    c.put(2, 14, "P"); c.put(34, 14, "G")
    c.add_c(5, 13); c.add_c(13, 7); c.add_c(27, 12)


def b6(c):
    # 双闸一门：一枚开关同时打开两道四格高闸门
    c.ground(0, 37)
    c.put(8, 14, "E")
    gate(c, 16)
    gate(c, 26)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(11, 13); c.add_c(21, 13); c.add_c(31, 13)


def b7(c):
    # 跃迁碎桥：传送到 2 格宽落脚点，紧接着冲向 4 格碎裂桥与最后的长跳
    c.ground(0, 8); c.ground(10, 11)
    for x in range(12, 16):
        c.set(x, 15, "B")
    c.ground(16, 24); c.ground(28, 39)
    c.portal(6, 14, 10, 14)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(4, 12); c.add_c(19, 12); c.add_c(31, 12)
    auto_k(c)


def b8(c):
    # 冰与门：滑过冰面时顺手踩下开关，尽头闸门应声打开
    c.ground(0, 5); c.ground(6, 17, 15, "I")
    c.ground(18, 37)
    c.put(20, 14, "E")
    gate(c, 24)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(3, 13); c.add_c(13, 14); c.add_c(30, 14)
    auto_k(c)


def b9(c):
    # 回环：升降台 → 踩开关 → 传送门回到地面主路 → 穿过已开启的闸门
    c.ground(0, 7)
    c.platform(8, 14, 8, 10, 85)
    c.ground(10, 16, 10)
    c.put(13, 9, "E")
    c.portal(15, 9, 24, 14)
    c.ground(22, 37)
    gate(c, 30)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(8, 9); c.add_c(13, 7); c.add_c(26, 13)


def b10(c):
    # 折跃毕业：传送进上层、跳过静锯踩开关，再落回主路过闸门
    c.ground(0, 8); c.ground(9, 15, 9); c.ground(16, 36)
    c.portal(6, 14, 10, 8)
    c.set(13, 8, "X")
    c.put(15, 8, "E")
    gate(c, 22)
    c.set(28, 14, "X")
    c.put(2, 14, "P"); c.put(34, 14, "G")
    c.add_c(5, 13); c.add_c(11, 7); c.add_c(25, 13)


CHAPTER5 = [
    L("门之彼端", "一对传送门，跨过锯齿深沟", "最远的距离，有时只是两步之间。", 15, "mint",
      "Other Side", "The greatest distance is sometimes just two steps apart.",
      "門の向こう", "いちばん遠い距離は、二歩の間にあることがある。",
      "문 너머", "가장 먼 거리는 때로 두 걸음 사이에 있다.", b1, 38),
    L("上层密室", "传送到上层，再传回前方主路", "绕了一下，却比直走更近。", 17, "lavender",
      "Upper Room", "A detour can still be the shortest way.",
      "上の密室", "遠回りがいちばん近道になることもある。",
      "위쪽 방", "돌아간 길이 가장 짧을 때도 있다.", b2, 36),
    L("折返", "两对门把路线折成一道 Z", "方向会骗人，出口不会。", 17, "sky",
      "Switchback", "Direction can deceive; an exit cannot.",
      "折り返し", "向きは騙しても、出口は騙さない。",
      "되접기", "방향은 속여도 출구는 속이지 않는다.", b3, 34),
    L("开关", "沿单向平台找到开关，打开主路闸门", "先为路开门的人，最后也会抵达。", 19, "peach",
      "The Switch", "Opening the way for yourself starts by reaching up first.",
      "スイッチ", "自分の道を開くには、まず上へ手を伸ばす。",
      "스위치", "내 길을 여려면 먼저 위로 손을 뻗어야 한다.", b4, 37),
    L("门后开关", "传送进密室踩下开关，解除前方闸门", "答案不在路上，在路的另一层。", 19, "mint",
      "Behind the Door", "The answer isn't on the road — it's on another floor of it.",
      "扉の向こうの解答", "答えは道上ではなく、別の階にある。",
      "문 뒤의 답", "답은 길 위가 아니라, 그 다른 층에 있다.", b5, 37),
    L("双闸一门", "一枚开关同时打开两道闸门", "一个小小的决定，可以打开两扇门。", 18, "sunset",
      "One Switch, Two Gates", "One small decision can open more than one door.",
      "一つのスイッチ、二つの扉", "小さな一つの選択が、二つの扉を開く。",
      "스위치 하나, 문 두 개", "작은 선택 하나가 두 문을 열 수 있다.", b6, 38),
    L("跃迁碎桥", "传送落点紧接一段碎裂桥", "刚落地就别停，下一瞬桥会消失。", 18, "lavender",
      "Warp & Crumble", "Don't settle after landing — the bridge won't wait.",
      "跳躍と崩壊", "着いた瞬間に止まるな。橋は待ってくれない。",
      "순간이동과 붕괴", "착지하자마자 멈추지 마라. 다리는 기다리지 않는다.", b7, 40),
    L("冰与门", "冰面上的开关，与尽头的闸门", "滑过去的时候顺手按一下，刚好。", 19, "sky",
      "Ice & Gate", "On your way across the ice, flip the switch in stride.",
      "氷とゲート", "氷を滑る勢いのまま、スイッチを押せばいい。",
      "얼음과 게이트", "얼음을 지나는 흐름 그대로 스위치를 눌러라.", b8, 38),
    L("回环", "升降、密室开关与传送门串成一环", "你不是在绕圈，是在把线索逐个收齐。", 21, "peach",
      "The Loop", "You aren't going in circles — you're gathering the pieces.",
      "めぐる環", "ぐるぐる回っているのではない。手がかりを集めているのだ。",
      "고리", "돌고 있는 게 아니라, 단서를 하나씩 모으는 중이다.", b9, 38),
    L("折跃毕业", "密室开关、锯齿与闸门一并收束", "门从来不是终点，它只是下一段邀请。", 22, "sunset",
      "Warp Graduate", "A door is never the end — it's an invitation to what comes next.",
      "折躍の卒業", "扉は終点ではない。次への招待状だ。",
      "折躍의 졸업", "문은 결코 끝이 아니다. 다음으로의 초대장이다.", b10, 37),
]
