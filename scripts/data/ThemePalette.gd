extends RefCounted
## 主题调色板 v3.0「Porcelain」：冷瓷白底 + 墨蓝文字 + 角色主题色点缀；关卡背景按主题采用清爽的冷/暖色相。

const EYE := Color("#0B1220")
const PAPER := Color("#EEF2F8")
const PAPER_WARM := Color("#FFFFFF")


## 由主角主体色生成完整调色板字典（主体色本身保持不变，只重设中性面与底纹）。
static func from_body(body: Color) -> Dictionary:
	var h := body.h
	var s := body.s
	var v := body.v
	var outline := Color.from_hsv(h, clampf(s * 0.90 + 0.04, 0.0, 1.0), maxf(v * 0.58, 0.16))
	var highlight := body.lerp(Color.WHITE, 0.45)
	var hover := body.lightened(0.10)
	var pressed := body.darkened(0.10)
	var dark := Color.from_hsv(h, clampf(s * 0.95, 0.0, 1.0), maxf(v * 0.50, 0.14))
	var light := body.lerp(Color.WHITE, 0.56)
	var pale := PAPER.lerp(body, 0.07)
	var pale2 := Color("#E2E8F2").lerp(body, 0.12)
	var bg := Color("#EEF3FC").lerp(body, 0.018)
	var cream := Color("#FFFFFF").lerp(body, 0.008)
	var fg := EYE if body.get_luminance() > 0.42 else Color("#F8FAFC")
	return {
		"body": body, "outline": outline, "highlight": highlight,
		"hover": hover, "pressed": pressed, "dark": dark, "light": light,
		"pale": pale, "pale2": pale2, "bg": bg, "cream": cream, "fg": fg,
	}


## 关卡背景配色：每个主题有明确的色相归属（天蓝/薄荷/薰衣草/蜜桃/落日），只保留 28% 角色主题色相。
static func level_background(theme_name: String, accent: Color) -> Dictionary:
	var targets := {
		"cream": [0.090, 0.075, 0.12, 0.20],
		"sky": [0.580, 0.080, 0.13, 0.22],
		"mint": [0.440, 0.085, 0.13, 0.22],
		"lavender": [0.755, 0.085, 0.13, 0.21],
		"peach": [0.040, 0.090, 0.14, 0.24],
		"sunset": [0.975, 0.100, 0.15, 0.26],
	}
	var p: Array = targets.get(theme_name, targets["cream"])
	var th: float = float(p[0])
	var bh := accent.h
	var dh := fposmod(th - bh + 0.5, 1.0) - 0.5
	var h := fposmod(bh + dh * 0.74, 1.0)
	var s := clampf(accent.s, 0.35, 1.0)
	return {
		"bg": Color.from_hsv(h, s * float(p[1]) * 0.72, 0.975),
		"far": Color.from_hsv(h, s * float(p[2]) * 0.78, 0.930),
		"near": Color.from_hsv(h, s * float(p[3]) * 0.82, 0.870),
		"accent": Color.from_hsv(h, s * 0.20, 1.0),
	}
