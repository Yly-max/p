#!/usr/bin/env python3
"""第六章 · 归途：全机关精炼收束，每一关都是一句关于「继续走」的话。"""
from common import L, auto_k


def b1(c):
    c.ground(0, 8); c.put(6, 14, "S")
    c.ground(12, 18, 10)
    c.hline(20, 23, 9, "=")
    for x in range(25, 29): c.set(x, 14, "^")
    c.ground(25, 29, 15); c.ground(30, 36)
    c.put(2, 14, "P"); c.put(34, 14, "G")
    c.add_c(9, 8); c.add_c(21, 7); c.add_c(27, 11)


def b2(c):
    c.ground(0, 6); c.put(5, 14, "S")
    c.ground(11, 20, 13)
    for x in range(11, 20): c.set(x, 13, "I")
    c.saw(13, 10, 18, 10, 90)
    c.ground(21, 26, 14); c.set(23, 13, "X")
    c.ground(27, 38)
    c.put(2, 14, "P"); c.put(36, 14, "G")
    c.add_c(9, 8); c.add_c(15, 9); c.add_c(32, 13)
    auto_k(c)


def b3(c):
    c.ground(0, 9)
    c.platform(11, 14, 18, 14, 95)
    c.ground(20, 27)
    c.portal(7, 14, 24, 14)
    c.ground(28, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(6, 13); c.add_c(23, 13); c.add_c(32, 13)
    auto_k(c)

def b4(c):
    c.ground(0, 8); c.put(6, 14, "S")
    for x in range(11, 17): c.set(x, 15, "B")
    c.ground(11, 16, 16)
    c.ground(17, 21, 13)
    c.hline(22, 25, 11, "=")
    c.ground(26, 31, 10); c.ground(32, 40)
    c.put(2, 14, "P"); c.put(38, 14, "G")
    c.add_c(9, 8); c.add_c(19, 11); c.add_c(28, 8)
    auto_k(c)

def b5(c):
    c.ground(0, 7)
    c.hline(9, 12, 13, "="); c.hline(14, 17, 11, "=")
    c.hline(19, 22, 9, "=")
    c.platform(22, 14, 22, 10, 85)
    c.ground(24, 29, 9); c.set(26, 8, "X")
    c.ground(30, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(10, 11); c.add_c(15, 9); c.add_c(27, 7)
    auto_k(c)

def b6(c):
    c.ground(0, 7)
    c.hline(9, 13, 13, "="); c.hline(15, 19, 11, "=")
    c.ground(21, 25, 11)
    for x in range(26, 31): c.set(x, 14, "^")
    c.ground(26, 30, 15)
    c.ground(31, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(11, 11); c.add_c(17, 9); c.add_c(28, 11)


def b7(c):
    c.ground(0, 7)
    c.platform(10, 14, 17, 14, 100)
    c.saw(11, 12, 18, 12, 100)
    c.ground(19, 25)
    c.put(21, 14, "E")
    c.set(30, 14, "D"); c.set(30, 13, "D")
    c.ground(26, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(11, 13); c.add_c(23, 13); c.add_c(33, 13)
    auto_k(c)


def b8(c):
    c.ground(0, 6); c.ground(7, 16, 15, "I")
    c.ground(17, 22, 14)
    c.ground(23, 26, 13)
    c.ground(27, 34)
    c.put(2, 14, "P"); c.put(32, 14, "G")
    c.add_c(11, 13); c.add_c(20, 12); c.add_c(25, 11)


def b9(c):
    c.ground(0, 8); c.put(6, 14, "S")
    c.ground(12, 17, 10)
    c.hline(19, 22, 9, "=")
    c.ground(24, 28, 10); c.set(26, 9, "X")
    c.ground(29, 33, 13)
    c.saw(30, 12, 35, 12, 90)
    c.ground(34, 41)
    c.put(2, 14, "P"); c.put(39, 14, "G")
    c.add_c(9, 8); c.add_c(20, 7); c.add_c(31, 11)
    auto_k(c)

def b10(c):
    c.ground(0, 7); c.ground(8, 10, 14)
    c.ground(14, 18)
    c.put(16, 14, "S")
    c.hline(22, 25, 10, "=")
    c.ground(27, 31, 10)
    c.portal(29, 9, 36, 14)
    c.ground(33, 41)
    c.put(2, 14, "P"); c.put(39, 14, "G")
    c.add_c(9, 12); c.add_c(23, 7); c.add_c(37, 13)
    auto_k(c)


CHAPTER6 = [
    L("回望", "弹簧、云板与一小段尖刺", "原来最初害怕的东西，后来都能轻轻跳过。", 19, "sky",
      "Looking Back", "What once frightened you becomes a light little hop.",
      "振り返れば", "かつて恐れたものが、今は軽い一跳ねになる。",
      "돌아보면", "한때 두려웠던 것이 이제는 가벼운 점프가 된다.", b1, 37),
    L("刃与冰", "在冰上滑过来回的齿轮锯", "顺势不是放任，是看清方向后的果断。", 19, "mint",
      "Blade & Ice", "Going with the flow isn't letting go — it's choosing with clear eyes.",
      "刃と氷", "流れに任せるとは、目を澄ませて選ぶことだ。",
      "칼날과 얼음", "흐름을 따른다는 건 눈을 또렷이 하고 고르는 것이다.", b2, 38),
    L("门与潮", "渡船与传送门共享同一段旅程", "两条看似无关的路，会在某个瞬间接上。", 18, "lavender",
      "Gate & Tide", "Two unrelated paths meet in one quiet moment.",
      "扉と潮", "無関係に見えた二つの道が、ある瞬間に繋がる。",
      "문과 물결", "무관해 보이던 두 길이 어느 순간 이어진다.", b3, 38),
    L("碎裂之翼", "弹簧起跳，碎裂桥随后消失", "来不及回头，正好不必回头。", 19, "peach",
      "Wings of Glass", "No time to look back — and no need to.",
      "砕ける翼", "振り返る間がない。振り返る必要もない。",
      "부서지는 날개", "돌아볼 틈이 없다. 돌아볼 필요도 없다.", b4, 40),
    L("垂直归途", "云梯与升降台在半空交接", "向上走的路，从来不只有一条。", 20, "sky",
      "Vertical Way Home", "There is never just one way up.",
      "垂直の帰り道", "上へ向かう道は、いつも一つではない。",
      "수직 귀로", "위로 오르는 길은 언제나 하나뿐이 아니다.", b5, 38),
    L("双线", "上层安稳、下层尖刺藏着更近的线", "安全与捷径之间，第一次由你自己选。", 19, "sunset",
      "Two Lanes", "For the first time, you choose between the safe road and the short one.",
      "二つの道", "安全な道と近道、初めて選ぶのはあなただ。",
      "두 갈래 길", "안전한 길과 지름길, 처음으로 네가 고른다.", b6, 40),
    L("时差", "渡船、巡逻锯与闸门同拍", "等对了那一拍，所有机关都会让开。", 21, "lavender",
      "Timing", "Wait for the right beat, and every mechanism steps aside.",
      "時差", "一拍を合わせれば、すべての仕掛けが道を譲る。",
      "박자차", "맞는 박자를 기다리면 모든 장치가 길을 비춘다.", b7, 38),
    L("静默", "一段几乎无声的冰面与三枚光点", "偶尔停下来，听听自己脚步的回声。", 16, "cream",
      "Silence", "Now and then, pause and listen to your own footsteps.",
      "静寂", "ときどき立ち止まり、足音の反響を聴いてみて。",
      "침묵", "가끔 멈춰 서서 네 발소리의 메아리를 들어라.", b8, 35),
    L("终章前夜", "弹簧、锯齿、巡逻刃的最后一次合奏", "把学会的都用上，你已经准备好了。", 22, "sunset",
      "Eve of the Finale", "Use everything you've learned. You are ready.",
      "終章の前夜", "学んだことをすべて使え。準備はできている。",
      "종장 전야", "배운 것을 모두 써라. 준비는 이미 끝났다.", b9, 42),
    L("抵达", "台阶、弹簧、云板与传送门，回到最初的形状", "抵达不是结束，是带着这些瞬间，去往下一扇门。", 24, "sunset",
      "Arrival", "Arriving isn't the end — it's carrying these moments to the next door.",
      "到達", "辿り着くのは終わりではない。この瞬間を次の扉へ運ぶことだ。",
      "도착", "도착은 끝이 아니다. 이 순간들을 다음 문으로 옮기는 것이다.", b10, 42),
]
