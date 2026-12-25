#!/usr/bin/env python3
"""第一章 · 起跳：只用最基础的元素，把跑、可变跳、落点与收集节奏教扎实。"""
from common import L


def b1(c):
    c.ground(0, 7); c.ground(8, 10, 14); c.ground(11, 13)
    c.ground(18, 23); c.ground(24, 27, 13); c.ground(28, 33)
    c.put(2, 14, "P"); c.put(31, 14, "G")
    c.add_c(9, 12); c.add_c(16, 11); c.add_c(25, 11)


def b2(c):
    c.ground(0, 6); c.ground(7, 10, 14); c.ground(11, 14, 13)
    c.ground(15, 20, 13); c.ground(21, 24, 14); c.ground(25, 35)
    c.put(2, 14, "P"); c.put(33, 14, "G")
    c.add_c(9, 12); c.add_c(17, 11); c.add_c(23, 12)


def b3(c):
    c.ground(0, 6); c.ground(9, 13); c.ground(16, 20); c.ground(23, 28); c.ground(31, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(7, 11); c.add_c(14, 11); c.add_c(29, 11)


def b4(c):
    c.ground(0, 6)
    c.solid(9, 14, 3, 2); c.solid(15, 13, 3, 3); c.solid(21, 14, 3, 2)
    c.ground(27, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(10, 12); c.add_c(16, 11); c.add_c(22, 12)


def b5(c):
    c.ground(0, 5)
    c.ground(6, 7, 14); c.ground(8, 9, 13); c.ground(10, 13, 12)
    c.ground(14, 15, 13); c.ground(16, 17, 14)
    c.ground(18, 24); c.ground(25, 28, 14); c.ground(29, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(11, 10); c.add_c(20, 13); c.add_c(26, 12)


def b6(c):
    c.ground(0, 6)
    for i in range(4):
        c.ground(7 + i * 3, 9 + i * 3, 14 - i)
    c.ground(19, 25, 11); c.ground(28, 31, 14); c.ground(32, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(12, 9); c.add_c(22, 9); c.add_c(29, 12)


def b7(c):
    c.ground(0, 6)
    c.hline(9, 12, 14, "="); c.hline(14, 17, 12, "="); c.hline(19, 22, 10, "=")
    c.solid(24, 9, 5, 2)
    c.ground(29, 33, 13); c.ground(34, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(10, 12); c.add_c(15, 10); c.add_c(26, 7)


def b8(c):
    c.ground(0, 6); c.ground(10, 13, 14); c.ground(17, 22); c.ground(26, 29, 14); c.ground(33, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(8, 11); c.add_c(19, 13); c.add_c(31, 11)


def b9(c):
    c.ground(0, 5); c.ground(6, 9, 14); c.ground(10, 13, 13)
    c.ground(17, 20, 13); c.solid(23, 14, 3, 2); c.ground(27, 30, 14); c.ground(31, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(11, 11); c.add_c(18, 11); c.add_c(28, 12)


def b10(c):
    c.ground(0, 5); c.ground(9, 12, 14)
    c.solid(16, 12, 4, 4); c.ground(20, 23, 13)
    c.hline(26, 29, 11, "=")
    c.ground(31, 34, 14); c.ground(35, 41)
    c.put(2, 14, "P"); c.put(39, 14, "G")
    c.add_c(10, 12); c.add_c(17, 10); c.add_c(27, 9)


CHAPTER1 = [
    L("第一步", "小台阶、第一道缺口与一次高落", "起跳不必有理由，落地自会给出答案。", 12, "cream",
      "First Step", "You need no reason to jump; the landing gives the answer.",
      "最初の一歩", "跳ぶ理由はいらない。着地点が答えてくれる。",
      "첫걸음", "뛸 이유는 필요 없다. 착지가 답해 준다.", b1, 34),
    L("高低之间", "两级抬升与回落，学会提前松键", "上去靠勇气，下来靠克制。", 14, "cream",
      "High & Low", "Courage takes you up; restraint brings you down.",
      "高低の間", "上がるには勇気、下りるには抑制。",
      "높고 낮게", "올라가려면 용기, 내려오려면 절제.", b2, 36),
    L("三拍", "三道等距缺口，找到自己的节奏", "节奏不是快，是每一次都刚好。", 15, "peach",
      "Three Beats", "Rhythm isn't speed — it's arriving just in time.",
      "三拍子", "リズムは速さではなく、ちょうどよさ。",
      "세 박자", "리듬은 속도가 아니라, 알맞춤이다.", b3, 38),
    L("浮岛", "三座高低错落的孤岛", "悬空的地方，反而最踏实。", 16, "sky",
      "Islands", "Nothing feels steadier than a leap of faith.",
      "浮島", "宙に浮く場所ほど、確かに踏みしめることができる。",
      "부유섬", "공중에 떠 있는 곳이 오히려 가장 단단하다.", b4, 38),
    L("拱桥", "沿拱形台地翻过，再从另一端滑落", "上坡时别急，下坡时别怕。", 17, "peach",
      "Arch", "Don't hurry uphill; don't fear the way down.",
      "アーチ橋", "登りに急がず、下りを恐れず。",
      "아치 다리", "오를 때 서두르지 말고, 내릴 때 두려워하지 마라.", b5, 40),
    L("阶梯与落差", "四级上行台阶，随后一次长落差", "一步一步垒起的高度，值得一次纵身。", 18, "mint",
      "Stairway", "Height built one step at a time deserves one bold leap.",
      "階段と落差", "一歩ずつ積んだ高さは、一度の飛躍に値する。",
      "계단과 낙차", "한 걸음씩 쌓은 높이는 한 번의 도약에 값한다.", b6, 40),
    L("云下石阶", "从下方跳穿薄板，一路向上", "天花板也可以是一条路。", 19, "lavender",
      "Cloud Steps", "Even a ceiling can become a staircase.",
      "雲の下の石段", "天井だって道になり得る。",
      "구름 아래 계단", "천장도 길이 될 수 있다.", b7, 40),
    L("双子缺口", "短跳接长跳，中间只有一块落脚石", "停得下，才跳得远。", 18, "sky",
      "Twin Gaps", "Only by landing can you leap again.",
      "双子の缺口", "踏みとどまれるから、次へ跳べる。",
      "쌍둥이 구멍", "멈출 수 있어야 더 멀리 뛸 수 있다.", b8, 40),
    L("起伏", "上坡、深谷与浮岛连成一条波形", "路会起伏，脚步不必跟着慌张。", 20, "cream",
      "Undulation", "The road rises and falls; your heart need not.",
      "起伏", "道は揺れても、心までは揺らさなくていい。",
      "굴곡", "길은 오르내려도 마음까지 흔들릴 필요는 없다.", b9, 42),
    L("起跳毕业", "把台阶、缺口、薄板串成一支短曲", "你已经会跳了，接下来只是学会怎么选。", 22, "sunset",
      "Leap Graduate", "You already know how to jump. Now learn where to.",
      "跳躍の卒業", "跳び方はもう知っている。次は選び方だ。",
      "도약의 졸업", "뛰는 법은 이미 안다. 이제는 어디로 뛸지다.", b10, 42),
]
