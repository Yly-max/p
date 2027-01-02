#!/usr/bin/env python3
"""第六章 · 归途：全机关精炼收束，每一关都是一句关于「继续走」的话。"""
from common import L, auto_k


def gate(c, x):
    for r in range(11, 15):
        c.set(x, r, "D")


def b1(c):
    # 回望：弹簧、云板、一小段尖刺与最后一跳
    c.ground(0, 6); c.put(5, 14, "S")
    c.ground(10, 15, 12); c.hline(17, 20, 10, "=")
    c.ground(24, 29); c.set(26, 14, "^"); c.set(27, 14, "^")
    c.ground(33, 36)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(8, 8); c.add_c(18, 8); c.add_c(26, 11)
    auto_k(c)


def b2(c):
    # 刃与冰：弹簧落上冰面，在头顶巡逻锯下贴地滑过，再落地跳过终点前齿轮
    c.ground(0, 6); c.put(5, 14, "S")
    c.ground(10, 17, 12, "I")
    c.saw(12, 10, 16, 10, 90)
    c.ground(20, 25, 14); c.ground(29, 37)
    c.set(32, 14, "X")
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(8, 8); c.add_c(14, 11); c.add_c(23, 13)
    auto_k(c)


def b3(c):
    # 门与潮：渡船接传送门，一条水平线走完水与门
    c.ground(0, 8)
    c.platform(11, 14, 17, 14, 95)
    c.ground(19, 24); c.ground(28, 37)
    c.portal(23, 14, 30, 14)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(14, 12); c.add_c(21, 13); c.add_c(32, 13)
    auto_k(c)


def b4(c):
    # 碎裂之翼：弹簧落上 4 格宽高台，冲过 5 格碎裂桥，再借云板落到终点
    c.ground(0, 6); c.put(5, 14, "S")
    c.ground(10, 13, 12)
    for x in range(14, 19):
        c.set(x, 12, "B")
    c.ground(19, 26, 12); c.hline(29, 32, 11, "=")
    c.ground(35, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(8, 8); c.add_c(21, 10); c.add_c(30, 9)
    auto_k(c)


def b5(c):
    # 垂直归途：升降台、两级云梯与顶层终点
    c.ground(0, 7)
    c.platform(8, 14, 8, 10, 85)
    c.ground(10, 14, 10); c.hline(16, 19, 8, "="); c.hline(21, 24, 6, "=")
    c.ground(26, 33, 6)
    c.put(2, 14, "P"); c.put(30, 5, "G")
    c.add_c(8, 9); c.add_c(12, 8); c.add_c(22, 4)
    auto_k(c)


def b6(c):
    # 双线：上层云板安稳，下层尖刺是更短的考验，最后两级下行台阶
    c.ground(0, 6); c.ground(8, 13)
    for x in range(8, 14):
        c.set(x, 14, "^")
    c.hline(8, 12, 13, "="); c.hline(14, 17, 12, "=")
    c.ground(19, 24, 12); c.ground(28, 34, 14); c.ground(37, 39)
    c.put(2, 14, "P"); c.put(38, 14, "G")
    c.add_c(10, 10); c.add_c(15, 10); c.add_c(30, 12)
    auto_k(c)


def b7(c):
    # 时差：渡船上方有巡逻锯掠过（贴地站立安全、起跳会撞上），踩下开关打开终点前闸门
    c.ground(0, 7)
    c.platform(10, 14, 15, 14, 100)
    c.saw(11, 12, 14, 12, 90)
    c.ground(17, 22); c.put(20, 14, "E")
    c.ground(23, 37)
    gate(c, 29)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(8, 12); c.add_c(20, 12); c.add_c(33, 12)


def b8(c):
    # 静默：长冰面、一块云板与三枚光点，没有危险，只听滑行声
    c.ground(0, 5); c.ground(6, 15, 15, "I")
    c.ground(16, 22); c.hline(24, 27, 13, "=")
    c.ground(29, 34)
    c.put(2, 14, "P"); c.put(32, 14, "G")
    c.add_c(9, 13); c.add_c(19, 13); c.add_c(25, 11)


def b9(c):
    # 终章前夜：弹簧、两枚静锯、巡逻锯与云板合奏
    c.ground(0, 6); c.put(5, 14, "S")
    c.ground(10, 14, 12); c.set(12, 11, "X")
    c.hline(16, 19, 10, "=")
    c.ground(22, 27, 11); c.set(24, 10, "X")
    c.ground(31, 41)
    c.put(2, 14, "P"); c.put(39, 14, "G")
    c.add_c(8, 8); c.add_c(13, 9); c.add_c(25, 8)
    auto_k(c)


def b10(c):
    # 抵达：台阶、弹簧、云板与一扇门，回到最初的形状
    c.ground(0, 6); c.put(5, 14, "S")
    c.ground(10, 14, 12); c.hline(16, 19, 10, "="); c.hline(21, 24, 8, "=")
    c.ground(26, 30, 8)
    c.portal(29, 7, 34, 14)
    c.ground(32, 41)
    c.put(2, 14, "P"); c.put(39, 14, "G")
    c.add_c(8, 8); c.add_c(17, 8); c.add_c(22, 6)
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
