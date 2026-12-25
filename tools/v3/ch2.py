#!/usr/bin/env python3
"""第二章 · 弹力：弹簧与单向平台，把空间从「向前」拓展到「向上」。"""
from common import L


def b1(c):
    c.ground(0, 9); c.put(6, 14, "S")
    c.ground(14, 20); c.ground(24, 27, 14); c.ground(28, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(9, 8); c.add_c(25, 12); c.add_c(31, 13)


def b2(c):
    c.ground(0, 9); c.put(6, 14, "S")
    c.ground(12, 22, 11)
    c.ground(23, 26, 13); c.ground(27, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(9, 8); c.add_c(17, 9); c.add_c(24, 11)


def b3(c):
    c.ground(0, 8)
    c.hline(10, 14, 13, "="); c.hline(16, 20, 11, "=")
    c.ground(22, 28, 10); c.ground(29, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(12, 11); c.add_c(18, 9); c.add_c(25, 8)


def b4(c):
    c.ground(0, 8); c.put(6, 14, "S")
    c.ground(13, 16, 14); c.put(14, 13, "S")
    c.ground(21, 25, 13); c.ground(26, 32, 14); c.ground(33, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(10, 8); c.add_c(19, 9); c.add_c(28, 11)


def b5(c):
    c.ground(0, 7)
    c.hline(9, 12, 13, "="); c.hline(14, 17, 11, "="); c.hline(19, 22, 9, "=")
    c.solid(24, 8, 6, 2)
    c.ground(30, 34, 11); c.ground(35, 41)
    c.put(2, 14, "P"); c.put(39, 14, "G")
    c.add_c(10, 11); c.add_c(15, 9); c.add_c(26, 6)


def b6(c):
    c.ground(0, 8); c.put(6, 14, "S")
    c.hline(10, 13, 9, "=")
    c.hline(16, 20, 7, "=")
    c.ground(23, 28, 8); c.ground(29, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(9, 8); c.add_c(18, 5); c.add_c(25, 6)


def b7(c):
    c.ground(0, 6)
    c.hline(9, 12, 14, "="); c.hline(15, 18, 12, "="); c.hline(21, 24, 14, "=")
    c.ground(27, 31, 13); c.ground(32, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(10, 12); c.add_c(16, 10); c.add_c(28, 11)


def b8(c):
    c.ground(0, 8); c.put(6, 14, "S")
    c.ground(11, 17, 10); c.hline(19, 22, 9, "=")
    c.ground(24, 29, 11); c.ground(30, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(9, 8); c.add_c(20, 7); c.add_c(26, 9)


def b9(c):
    c.ground(0, 6); c.put(4, 14, "S")
    c.ground(11, 14, 12); c.put(12, 11, "S")
    c.ground(20, 23, 11); c.hline(26, 29, 10, "=")
    c.ground(31, 35, 12); c.ground(36, 41)
    c.put(2, 14, "P"); c.put(39, 14, "G")
    c.add_c(8, 8); c.add_c(17, 7); c.add_c(27, 8)


def b10(c):
    c.ground(0, 8); c.put(6, 14, "S")
    c.hline(10, 13, 10, "="); c.hline(16, 19, 8, "=")
    c.ground(21, 26, 8); c.put(24, 7, "S")
    c.hline(29, 32, 7, "=")
    c.ground(34, 41, 6)
    c.put(2, 14, "P"); c.put(39, 5, "G")
    c.add_c(9, 8); c.add_c(17, 6); c.add_c(30, 5)


CHAPTER2 = [
    L("第一次弹起", "一枚弹簧，跨过第一道宽河", "有些距离，只能借力抵达。", 14, "sky",
      "First Bounce", "Some distances are only crossed with a little help.",
      "最初の跳ね", "助けを借りてこそ越えられる距離がある。",
      "첫 탄력", "어떤 거리는 도움을 빌려야 건널 수 있다.", b1, 38),
    L("高台", "弹簧把你送上从未到过的高度", "站得更高，不是为了炫耀，是为了看见下一块踏板。", 16, "cream",
      "High Mesa", "Climbing higher isn't for show — it's to see the next step.",
      "高い台地", "高く登るのは見せびらかしではなく、次の足場を見つけるため。",
      "높은 대지", "높이 오르는 건 과시가 아니라 다음 발판을 보기 위해서다.", b2, 38),
    L("穿云", "从下方跳穿单向平台，一路向上", "看似挡路的东西，有时是特意留给你的台阶。", 18, "lavender",
      "Through Clouds", "What looks like a ceiling is often a step made for you.",
      "雲を抜けて", "障害に見えるものが、実は自分のための段だったりする。",
      "구름 뚫기", "막히는 것처럼 보이는 게 사실은 나를 위한 계단일 때가 있다.", b3, 38),
    L("连弹", "两枚弹簧接力，落点要准", "把一次借力交给下一次，路就自己延伸了。", 17, "mint",
      "Relay", "Pass the momentum on, and the path grows itself.",
      "連続のバネ", "勢いを次の瞬間に渡せば、道は勝手に伸びていく。",
      "연속 탄력", "흐름을 다음 순간에 건네면 길은 저절로 이어진다.", b4, 40),
    L("云梯", "三级单向平台搭成的空中阶梯", "一步一步，天花板也会变成楼梯。", 19, "sky",
      "Cloud Ladder", "Step by step, even the ceiling becomes a staircase.",
      "雲のはしご", "一歩ずつ、天井だって階段になる。",
      "구름 사다리", "한 걸음씩, 천장도 계단이 된다.", b5, 42),
    L("弹与穿", "弹到半空再穿过单向平台", "上升途中别停下，最好的落点还在上面。", 18, "peach",
      "Launch & Pass", "Don't stop mid-rise; your landing is still above you.",
      "弾けて抜ける", "上昇の途中で止まるな。着地点はまだ上にある。",
      "튀어 오르고 통과", "상승 중에 멈추지 마라. 착지점은 아직 위에 있다.", b6, 38),
    L("浮桥", "三块单向板横跨深坑", "不必一次跨过整条河，只要信任下一块板。", 18, "mint",
      "Floating Bridge", "You don't cross a river in one leap — just trust the next plank.",
      "浮かぶ橋", "一度に川を越える必要はない。次の板を信じればいい。",
      "떠 있는 다리", "한 번에 강을 건널 필요 없다. 다음 널빤지를 믿으면 된다.", b7, 40),
    L("高低回旋", "弹上、横穿、落回，再向前", "上去又下来，不是绕路，是看清整张地图。", 20, "lavender",
      "Round Trip", "Going up and coming down isn't a detour — it's how you read the map.",
      "高低の往復", "上がって下りるのは遠回りではなく、地図を読むことだ。",
      "높낮이 회전", "올랐다 내려오는 건 우회가 아니라 지도를 읽는 법이다.", b8, 40),
    L("弹珠节拍", "弹簧与单向平台交替的轻快节奏", "会弹的不只是方块，还有心情。", 20, "sunset",
      "Pinball Beat", "It isn't just the square that bounces — so does the mood.",
      "弾むリズム", "弾むのは四角だけじゃない。気分まで弾んでいく。",
      "핀볼 박자", "튀어 오르는 건 네모만이 아니다. 기분도 함께 튄다.", b9, 42),
    L("弹力毕业", "弹簧、云梯与高空终点的收束", "回头看，最初那道小河其实很短。", 22, "sunset",
      "Bounce Graduate", "Look back — that first little river was never wide at all.",
      "弾力の卒業", "振り返れば、最初の小さな川などたいした距離じゃなかった。",
      "탄력의 졸업", "돌아보면 첫 개울은 그리 넓지 않았다.", b10, 42),
]
