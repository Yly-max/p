#!/usr/bin/env python3
"""第二章 · 弹力：弹簧与单向平台，把空间从「向前」拓展到「向上」。"""
from common import L


def b1(c):
    # 第一次弹起：弹簧落点前留 3 格助跑，落台宽 7 格
    c.ground(0, 6); c.put(5, 14, "S")
    c.ground(11, 17, 12); c.ground(21, 27); c.ground(31, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(8, 8); c.add_c(14, 9); c.add_c(25, 12)


def b2(c):
    # 高台：弹上 4 格高台，再抬 1 格，最后长落差回到地面
    c.ground(0, 6); c.put(5, 14, "S")
    c.ground(10, 15, 11); c.ground(18, 23, 10)
    c.ground(27, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(8, 8); c.add_c(20, 8); c.add_c(30, 12)


def b3(c):
    # 穿云：在单向平台间连续向上穿行，再逐级落回
    c.ground(0, 6); c.put(4, 14, "S")
    c.hline(8, 11, 12, "="); c.hline(12, 15, 10, "=")
    c.ground(18, 23, 9); c.hline(25, 28, 11, "=")
    c.ground(31, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(8, 8); c.add_c(13, 7); c.add_c(26, 9)


def b4(c):
    # 连弹：第一枚弹簧落在 4 格宽落台左侧，留出 2 格助跑踩第二枚弹簧
    c.ground(0, 5); c.put(4, 14, "S")
    c.ground(9, 14, 12); c.put(13, 11, "S")
    c.ground(18, 23, 10); c.ground(27, 39)
    c.put(2, 14, "P"); c.put(36, 14, "G")
    c.add_c(7, 8); c.add_c(15, 7); c.add_c(22, 8)


def b5(c):
    # 云梯：弹簧起步，三级单向平台逐级向上，最后落到右侧高台与地面
    c.ground(0, 6); c.put(5, 14, "S")
    c.hline(9, 12, 12, "="); c.hline(13, 16, 10, "="); c.hline(17, 20, 8, "=")
    c.ground(23, 28, 8); c.ground(32, 41)
    c.put(2, 14, "P"); c.put(39, 14, "G")
    c.add_c(8, 8); c.add_c(14, 7); c.add_c(19, 5)


def b6(c):
    # 弹与穿：踩弹簧穿过头顶的单向平台，再落回中段高台
    c.ground(0, 6); c.put(5, 14, "S")
    c.hline(9, 13, 9, "="); c.hline(15, 18, 9, "=")
    c.ground(20, 25, 12); c.ground(29, 37)
    c.put(2, 14, "P"); c.put(35, 14, "G")
    c.add_c(8, 8); c.add_c(16, 7); c.add_c(22, 10)


def b7(c):
    # 浮桥：三块单向板逐级抬升横跨深坑
    c.ground(0, 5)
    c.hline(8, 11, 14, "="); c.hline(13, 16, 13, "="); c.hline(18, 21, 12, "=")
    c.ground(24, 30); c.ground(34, 39)
    c.put(2, 14, "P"); c.put(37, 14, "G")
    c.add_c(9, 13); c.add_c(14, 11); c.add_c(19, 10)


def b8(c):
    # 高低回旋：弹上高台，沿单向板再上一层，落回中台后第二枚弹簧送你上终点高台
    c.ground(0, 6); c.put(4, 14, "S")
    c.ground(9, 13, 12); c.hline(15, 18, 10, "=")
    c.ground(21, 25, 12); c.put(24, 11, "S")
    c.ground(29, 33, 11); c.ground(36, 39)
    c.put(2, 14, "P"); c.put(38, 14, "G")
    c.add_c(7, 8); c.add_c(16, 7); c.add_c(25, 6)


def b9(c):
    # 2-9 弹珠节拍（修复版）：弹簧落点与下一段全部留出 ≥3 格助跑，两枚弹簧各留 5 格横向余量
    c.ground(0, 6); c.put(4, 14, "S")
    c.ground(9, 13, 12); c.put(12, 11, "S")
    c.ground(17, 21, 11)
    c.hline(24, 27, 10, "=")
    c.ground(30, 34, 12)
    c.ground(37, 41)
    c.put(2, 14, "P"); c.put(39, 14, "G")
    c.add_c(7, 8); c.add_c(19, 10); c.add_c(26, 8)


def b10(c):
    # 弹力毕业：弹簧 → 高台 → 两级单向云梯 → 顶层终点
    c.ground(0, 6); c.put(5, 14, "S")
    c.ground(10, 14, 11)
    c.hline(16, 19, 9, "="); c.hline(21, 24, 7, "=")
    c.ground(27, 33, 6)
    c.put(2, 14, "P"); c.put(31, 5, "G")
    c.add_c(8, 8); c.add_c(17, 7); c.add_c(22, 5)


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
