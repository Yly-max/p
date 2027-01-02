#!/usr/bin/env python3
"""第四章 · 流转：冰面、碎裂块与移动平台，学会借势与等时机。"""
from common import L, auto_k


def b1(c):
    # 薄冰：8 格长冰面后接 6 格实心缓冲地，再面对 3 格缺口
    c.ground(0, 4); c.ground(5, 12, 15, "I")
    c.ground(13, 18); c.ground(22, 28); c.ground(31, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(8, 13); c.add_c(16, 13); c.add_c(25, 12)


def b2(c):
    # 脆桥：5 格碎裂桥横跨深坑，桥两端都是实心缓冲
    c.ground(0, 7)
    for x in range(8, 13):
        c.set(x, 15, "B")
    c.ground(13, 20); c.ground(24, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(4, 13); c.add_c(17, 13); c.add_c(22, 11)


def b3(c):
    # 冰面急停：滑过 10 格冰面，在尽头 2 格尖刺前提前起跳
    c.ground(0, 4); c.ground(5, 14, 15, "I")
    c.ground(15, 16); c.set(15, 14, "^"); c.set(16, 14, "^")
    c.ground(17, 24); c.ground(27, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(9, 13); c.add_c(13, 12); c.add_c(21, 12)


def b4(c):
    # 渡船：水平往返平台跨过 9 格深谷，两端 1 格以内即可登船
    c.ground(0, 7)
    c.platform(10, 14, 19, 14, 95)
    c.ground(21, 28); c.ground(32, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(12, 12); c.add_c(24, 13); c.add_c(30, 11)
    auto_k(c)


def b5(c):
    # 升降：垂直升降台把主角送上 5 格高的平台
    c.ground(0, 8)
    c.platform(7, 14, 7, 10, 85)
    c.ground(9, 16, 10); c.hline(18, 21, 9, "=")
    c.ground(24, 30, 9); c.ground(31, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(7, 9); c.add_c(12, 8); c.add_c(26, 7)
    auto_k(c)


def b6(c):
    # 碎冰节拍：冰面顺势冲上碎裂桥，再接一段冰面，最后实心地面刹停
    c.ground(0, 4); c.ground(5, 10, 15, "I")
    for x in range(11, 15):
        c.set(x, 15, "B")
    c.ground(15, 20, 15, "I"); c.ground(21, 27)
    c.ground(31, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(3, 13); c.add_c(17, 13); c.add_c(24, 13)


def b7(c):
    # 斜行：斜向升降平台边升边移，落点直接对齐高台
    c.ground(0, 6)
    c.platform(8, 14, 14, 9, 80)
    c.ground(16, 21, 9); c.hline(23, 26, 10, "=")
    c.ground(28, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(11, 11); c.add_c(18, 7); c.add_c(24, 8)
    auto_k(c)


def b8(c):
    # 冰上弹射：弹簧直接把你送上一段 10 格长冰面，顺势滑下两级台地
    c.ground(0, 6); c.put(5, 14, "S")
    c.ground(10, 19, 12, "I")
    c.ground(23, 29, 14); c.ground(32, 38)
    c.put(2, 14, "P"); c.put(36, 14, "G")
    c.add_c(8, 8); c.add_c(14, 10); c.add_c(26, 12)


def b9(c):
    # 双轨换乘：两艘渡船与中间安全岛，换乘也是前进
    c.ground(0, 6)
    c.platform(9, 14, 15, 14, 105)
    c.ground(17, 21)
    c.platform(24, 14, 30, 14, 105)
    c.ground(32, 40)
    c.put(2, 14, "P"); c.put(38, 14, "G")
    c.add_c(12, 12); c.add_c(19, 13); c.add_c(27, 12)
    auto_k(c)


def b10(c):
    # 流转毕业：冰面 → 碎裂桥 → 升降台 → 单向云板 → 地面终点
    c.ground(0, 4); c.ground(5, 10, 15, "I")
    for x in range(11, 15):
        c.set(x, 15, "B")
    c.ground(15, 19)
    c.platform(18, 14, 18, 10, 85)
    c.ground(20, 26, 10)
    c.hline(29, 32, 11, "=")
    c.ground(35, 41)
    c.put(2, 14, "P"); c.put(39, 14, "G")
    c.add_c(7, 13); c.add_c(17, 13); c.add_c(23, 8)
    auto_k(c)


CHAPTER4 = [
    L("薄冰", "第一段冰面与紧随其后的缺口", "滑起来才明白，停也是一种技术。", 15, "sky",
      "Thin Ice", "Once you start sliding, you learn stopping is a skill too.",
      "薄い氷", "滑り出してこそ、止まることも技術だとわかる。",
      "얇은 얼음", "미끄러져 보면 멈추는 것도 기술이라는 걸 안다.", b1, 38),
    L("脆桥", "四格碎裂桥，不能回头", "不必留恋脚下，它本就只为经过而存在。", 15, "peach",
      "Fragile Bridge", "Don't cling to the ground beneath you — it was only made to cross.",
      "脆い橋", "足元に執着するな。そこは通り過ぎるためにある。",
      "부서지는 다리", "발밑에 매달리지 마라. 지나가기 위해 있는 것이다.", b2, 40),
    L("冰面急停", "冰面尽头是尖刺，起跳要提前", "真正控制速度的，是开始之前的那一步。", 17, "mint",
      "Early Jump", "True control begins one step before the edge.",
      "早期のジャンプ", "本当の制御は、端に着く一歩前から始まる。",
      "먼저 뛰기", "진짜 제어는 끝자락에 닿기 한 걸음 전부터 시작된다.", b3, 38),
    L("渡船", "踏上水平往返的平台过深谷", "它总会回来，你只需要有耐心。", 16, "lavender",
      "The Ferry", "It always comes back. All you need is patience.",
      "渡し船", "船は必ず戻ってくる。必要なのは待つ心だけ。",
      "나루선", "나루는 반드시 돌아온다. 필요한 건 기다릴 마음뿐.", b4, 38),
    L("升降", "乘垂直升降台登上高台", "有时向前的方式，是先向上。", 17, "sunset",
      "The Lift", "Sometimes the way forward is up first.",
      "昇降台", "前へ進むために、まず上へ行くことがある。",
      "리프트", "앞으로 가기 위해 먼저 위로 오를 때가 있다.", b5, 38),
    L("碎冰节拍", "冰面与碎裂块交替，节奏忽然换挡", "滑与踏之间，只有一个呼吸的间隙。", 18, "sky",
      "Ice & Crumble", "Between sliding and stepping lies a single breath.",
      "氷と崩壊", "滑ることと踏むことの間に、ひと呼吸がある。",
      "얼음과 붕괴", "미끄러짐과 디딤 사이에 한 숨결이 있다.", b6, 38),
    L("斜行", "斜向移动平台边升边移", "最稳的路，有时是斜着向上走的。", 18, "peach",
      "Diagonal", "The steadiest path sometimes climbs at an angle.",
      "斜めの軌道", "いちばん確かな道は、斜めに上ることもある。",
      "사선 이동", "가장 단단한 길은 비스듬히 오를 때도 있다.", b7, 40),
    L("冰上弹射", "弹簧跃起，再落到长冰面", "飞得高，是为了让接下来的滑行更从容。", 18, "mint",
      "Launch onto Ice", "Flying high makes the slide that follows unhurried.",
      "氷への弾射", "高く飛ぶのは、続く滑走を悠然とするため。",
      "얼음으로 도약", "높이 뛰는 건 이어질 활주를 여유 있게 하기 위해서다.", b8, 39),
    L("双轨换乘", "两艘渡船与中间的安全岛", "不是每段路都要一口气走完，换乘也是前进。", 19, "lavender",
      "Two Ferries", "Not every journey is one continuous leap; changing rides is progress too.",
      "二度の乗り換え", "すべてを一気に越える必要はない。乗り換えも前進だ。",
      "두 번의 환승", "한 번에 다 건널 필요 없다. 환승도 전진이다.", b9, 41),
    L("流转毕业", "冰、碎裂与升降收束成一段短途", "世界开始流动，而你终于学会了顺势而为。", 20, "sunset",
      "Flow Graduate", "The world moves now, and you've learned to move with it.",
      "流転の卒業", "世界が動き出し、あなたもその流れに乗り方を覚えた。",
      "흐름의 졸업", "세상이 움직이기 시작했고, 너는 그 흐름을 타는 법을 배웠다.", b10, 42),
]
