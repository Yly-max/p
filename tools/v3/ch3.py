#!/usr/bin/env python3
"""第三章 · 锋芒：尖刺与齿轮锯齿，把动作收窄到「刚好」二字。"""
from common import L, auto_k


def b1(c):
    # 红色警戒：三枚等距单尖刺，起跳前都有 4 格以上助跑
    c.ground(0, 37)
    for x in (9, 15, 21):
        c.set(x, 14, "^")
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(9, 11); c.add_c(15, 11); c.add_c(21, 11)


def b2(c):
    # 锯齿初见：一枚静齿轮 + 一座 2 格高台
    c.ground(0, 38)
    c.set(14, 14, "X")
    c.ground(22, 27, 13)
    c.put(2, 14, "P"); c.put(36, 14, "G")
    c.add_c(14, 11); c.add_c(24, 10); c.add_c(31, 13)


def b3(c):
    # 尖刺谷：两道浅沟夹着一座 1 格高安全岛，落点始终可见
    c.ground(0, 7); c.ground(8, 10)
    for x in (8, 9, 10):
        c.set(x, 14, "^")
    c.ground(11, 14, 14)
    c.ground(15, 16)
    for x in (15, 16):
        c.set(x, 14, "^")
    c.ground(17, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(9, 11); c.add_c(12, 12); c.add_c(15, 11)


def b4(c):
    # 巡逻刃：一枚横向往返的齿轮在中段巡逻，站定看准节拍跳过
    c.ground(0, 36)
    c.saw(10, 14, 24, 14, 85)
    c.put(2, 14, "P"); c.put(34, 14, "G")
    c.add_c(6, 12); c.add_c(18, 11); c.add_c(28, 12)
    auto_k(c)


def b5(c):
    # 双齿：两枚静齿轮相隔 9 格，各自给足起跳与落地空间
    c.ground(0, 37)
    c.set(12, 14, "X"); c.set(21, 14, "X")
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(12, 11); c.add_c(21, 11); c.add_c(28, 13)


def b6(c):
    # 低顶：压到 2 格净空的走廊里，三枚地锯只能用短跳越过
    c.ground(0, 36)
    c.solid(8, 11, 21, 1)
    for x in (12, 18, 24):
        c.set(x, 14, "X")
    c.put(2, 14, "P"); c.put(34, 14, "G")
    c.add_c(15, 13); c.add_c(21, 13); c.add_c(27, 13)


def b7(c):
    # 弹越锯河：弹簧越过一排尖刺河床，落在 6 格宽高台上
    c.ground(0, 9); c.put(4, 14, "S")
    for x in range(5, 10):
        c.set(x, 14, "^")
    c.ground(10, 15, 12)
    c.ground(19, 37)
    c.set(26, 14, "X")
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(8, 8); c.add_c(12, 10); c.add_c(22, 13)
    auto_k(c)


def b8(c):
    # 垂直刃：爬两层台阶，在一枚上下往返的齿轮前等它升起，再落回右端
    c.ground(0, 8)
    c.ground(11, 15, 13); c.ground(16, 20, 11)
    c.ground(24, 39)
    c.saw(22, 6, 22, 12, 90)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(9, 12); c.add_c(14, 10); c.add_c(28, 13)
    auto_k(c)


def b9(c):
    # 刺上云桥：五块单向板在尖刺池上方连成一条 1 格间隔的桥
    c.ground(0, 5); c.ground(6, 32, 16)
    for x in range(6, 33):
        c.set(x, 15, "^")
    c.hline(8, 11, 13, "="); c.hline(13, 16, 12, "="); c.hline(18, 21, 13, "=")
    c.hline(23, 26, 12, "="); c.hline(28, 31, 13, "=")
    c.ground(33, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(9, 11); c.add_c(19, 11); c.add_c(29, 11)


def b10(c):
    # 锋芒毕业：尖刺、静锯、高台与走廊地锯的精炼收束
    c.ground(0, 41)
    c.set(7, 14, "^"); c.set(8, 14, "^")
    c.set(13, 14, "X")
    c.ground(16, 21, 13); c.set(19, 12, "^")
    c.set(28, 14, "X")
    c.set(32, 14, "^"); c.set(33, 14, "^")
    c.put(2, 14, "P"); c.put(39, 14, "G")
    c.add_c(8, 11); c.add_c(13, 11); c.add_c(19, 9)
    auto_k(c)


CHAPTER3 = [
    L("红色警戒", "三枚静态尖刺，找到轻跳的间距", "危险不需要躲得很远，跳过它就好。", 14, "mint",
      "Red Alert", "Danger doesn't need distance — just one clean jump.",
      "赤い警戒", "危険から遠ざかる必要はない。きれいに跳べばいい。",
      "붉은 경계", "위험에서 멀리할 필요 없다. 깔끔하게 뛰어넘으면 된다.", b1, 38),
    L("锯齿初见", "一枚静静旋转的齿轮，外加一座高台", "它一直在转，怕的不是它，是犹豫。", 15, "peach",
      "First Saw", "It never stops turning. What hesitates is you.",
      "初めての鋸", "歯車は止まらない。迷っているのは自分だ。",
      "첫 톱니", "톱은 멈추지 않는다. 망설이는 건 너뿐이다.", b2, 39),
    L("尖刺谷", "两道尖刺浅沟夹着高台", "高一点的地方，往往是给脚步留的余地。", 16, "sunset",
      "Spike Valley", "Higher ground leaves room for your next step.",
      "トゲの谷", "少し高い場所が、次の一歩の余白になる。",
      "가시 계곡", "조금 높은 곳이 다음 발걸음의 여백이 된다.", b3, 40),
    L("巡逻刃", "横向来回的齿轮锯，观察它的节拍", "等一拍，比抢一拍更快。", 16, "lavender",
      "Patrolling Blade", "Waiting one beat is often faster than forcing it.",
      "巡回する刃", "一拍待つほうが、急ぐより早いことがある。",
      "순찰 칼날", "한 박자 기다리는 게 서두르는 것보다 빠를 때가 있다.", b4, 37),
    L("双齿", "两枚静置齿轮，连续两记干净短跳", "不必连成一阵风，两口气就够。", 15, "peach",
      "Twin Teeth", "No need for a whirlwind — two clean breaths are enough.",
      "二つの歯車", "嵐になる必要はない。きれいな二呼吸でいい。",
      "쌍 톱니", "폭풍이 될 필요 없다. 깨끗한 두 숨결이면 충분하다.", b5, 38),
    L("低顶", "天花爬满尖刺，只能贴着地面小跳", "空间变窄时，动作反而要更轻。", 16, "mint",
      "Low Ceiling", "When the space narrows, your movements grow gentler.",
      "低い天井", "場所が狭くなるほど、動きは軽くなる。",
      "낮은 천장", "공간이 좁아질수록 움직임은 더 가벼워진다.", b6, 37),
    L("弹越锯河", "借弹簧越过满是锯齿的河床", "底下越锋利，起跳时越要相信弹簧。", 17, "sky",
      "Saw River", "The sharper the ground below, the more you trust the launch.",
      "鋸の川を越えて", "下が鋭いほど、バネを信じて飛び出せ。",
      "톱니 강 건너기", "아래가 날카로울수록 스프링을 믿고 뛰어라.", b7, 38),
    L("垂直刃", "沿墙上下往返的锯，守着登高的路", "它替你数着节拍，上去的时机自己挑。", 18, "sunset",
      "Vertical Blade", "It keeps the beat; you choose the moment to rise.",
      "昇降する刃", "刃が拍を刻む。上がる瞬間は自分で選べ。",
      "수직 칼날", "칼날이 박자를 세고, 오를 순간은 네가 고른다.", b8, 40),
    L("刺上云桥", "单向薄板连成一线，脚下全是尖刺", "别往下看，只看下一块板。", 19, "lavender",
      "Bridge of Planks", "Don't look down. Look at the next plank.",
      "トゲ上の橋", "下を見るな。次の板だけを見ろ。",
      "가시 위 널빤지", "아래를 보지 마라. 다음 널빤지만 보아라.", b9, 40),
    L("锋芒毕业", "静锯、尖刺与巡逻刃的一次精炼收束", "锋利教会你的不是谨慎，是果断。", 20, "sunset",
      "Edge Graduate", "Sharp edges teach decisiveness, not fear.",
      "鋭さの卒業", "鋭さが教えてくれたのは慎重さではなく、決断だ。",
      "날카로움의 졸업", "날카로움이 가르친 건 조심이 아니라 결단이다.", b10, 42),
]
