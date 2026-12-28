#!/usr/bin/env python3
"""第三章 · 锋芒：尖刺与齿轮锯齿，把操作收窄到「刚好」二字。"""
from common import L, auto_k


def b1(c):
    c.ground(0, 8)
    for x in (10, 14, 18): c.set(x, 14, "^")
    c.ground(9, 22); c.ground(23, 27, 14); c.ground(28, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(12, 11); c.add_c(16, 11); c.add_c(25, 12)


def b2(c):
    c.ground(0, 38)
    c.set(14, 14, "X")
    c.ground(24, 28, 13)
    c.put(2, 14, "P"); c.put(36, 14, "G")
    c.add_c(14, 11); c.add_c(26, 11); c.add_c(32, 13)


def b3(c):
    c.ground(0, 7)
    c.ground(8, 11, 13)
    c.ground(12, 16); c.set(13, 14, "^"); c.set(14, 14, "^"); c.set(15, 14, "^")
    c.ground(17, 20, 13)
    c.ground(21, 25); c.set(22, 14, "^"); c.set(23, 14, "^"); c.set(24, 14, "^")
    c.ground(26, 29, 13); c.ground(30, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(9, 11); c.add_c(18, 11); c.add_c(27, 11)


def b4(c):
    c.ground(0, 36)
    c.saw(10, 12, 24, 12, 80)
    c.put(2, 14, "P"); c.put(34, 14, "G")
    c.add_c(6, 12); c.add_c(17, 11); c.add_c(26, 12)
    auto_k(c)


def b5(c):
    c.ground(0, 6)
    c.set(9, 14, "X"); c.set(14, 14, "X")
    c.ground(7, 18); c.ground(22, 26, 14); c.ground(27, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(9, 11); c.add_c(14, 11); c.add_c(24, 12)


def b6(c):
    c.ground(0, 36)
    c.solid(8, 9, 18, 1)
    for x in (10, 12, 14, 16, 18, 20, 22, 24):
        c.set(x, 10, "^")
    c.put(2, 14, "P"); c.put(34, 14, "G")
    c.add_c(11, 12); c.add_c(17, 12); c.add_c(23, 12)


def b7(c):
    c.ground(0, 12); c.put(11, 14, "S")
    for x in range(13, 19): c.set(x, 16, "X")
    c.ground(13, 18, 17)
    c.ground(19, 26); c.ground(27, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(13, 10); c.add_c(23, 13); c.add_c(30, 13)
    auto_k(c)

def b8(c):
    c.ground(0, 10); c.ground(11, 14, 13)
    c.saw(9, 11, 9, 4, 75)
    c.ground(15, 24, 12); c.ground(25, 29, 14); c.ground(30, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(12, 11); c.add_c(19, 10); c.add_c(27, 12)
    auto_k(c)

def b9(c):
    c.ground(0, 6)
    for x in range(7, 31): c.set(x, 14, "^")
    c.ground(7, 30, 15)
    c.hline(9, 12, 13, "="); c.hline(15, 18, 12, "=")
    c.hline(21, 24, 13, "="); c.hline(27, 30, 12, "=")
    c.ground(31, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(10, 11); c.add_c(16, 10); c.add_c(28, 10)


def b10(c):
    c.ground(0, 7)
    c.set(10, 14, "X"); c.set(15, 14, "^"); c.set(16, 14, "^")
    c.ground(8, 20)
    c.saw(23, 12, 31, 12, 95)
    c.ground(21, 34); c.ground(35, 41, 14)
    c.put(2, 14, "P"); c.put(39, 13, "G")
    c.add_c(10, 11); c.add_c(16, 11); c.add_c(27, 11)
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
