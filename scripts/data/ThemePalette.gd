extends RefCounted
## 主题调色板：由主角颜色推导出整套界面与场景配色（描边、高光、按钮、背景等）。

const EYE := Color("#2A1A12")
const PAPER := Color("#FFF7EC")
const PAPER_WARM := Color("#FFFBF4")


## 由主角主体色生成完整调色板字典。
static func from_body(body: Color) -> Dictionary:
	var h := body.h
	var s := body.s
	var v := body.v
	var outline := Color.from_hsv(h, clampf(s * 0.92 + 0.06, 0.0, 1.0), maxf(v * 0.60, 0.16))
	var highlight := body.lerp(Color.WHITE, 0.42)
	var hover := body.lightened(0.12)
	var pressed := body.darkened(0.12)
	var dark := Color.from_hsv(h, clampf(s * 0.96, 0.0, 1.0), maxf(v * 0.50, 0.14))
	var light := body.lerp(Color.WHITE, 0.54)
	var pale := body.lerp(PAPER, 0.84)
	var pale2 := body.lerp(PAPER, 0.70)
	var bg := Color.WHITE.lerp(body, 0.10)
	var cream := PAPER_WARM.lerp(body, 0.035)
	var fg := EYE if body.get_luminance() > 0.42 else Color("#FFF7EC")
	return {
		"body": body, "outline": outline, "highlight": highlight,
		"hover": hover, "pressed": pressed, "dark": dark, "light": light,
		"pale": pale, "pale2": pale2, "bg": bg, "cream": cream, "fg": fg,
	}


## 关卡背景配色：以主角主题色为基准色相，按关卡主题名做小幅色相偏移与明度层次。
static func level_background(theme_name: String, accent: Color) -> Dictionary:
	# [色相偏移, 底色饱和, 远景饱和, 近景饱和, 装饰饱和, 底色明度, 远景明度, 近景明度]
	var presets := {
		"cream": [-0.012, 0.20, 0.30, 0.46, 0.10, 0.98, 0.94, 0.90],
		"sky": [-0.040, 0.24, 0.32, 0.46, 0.14, 0.975, 0.93, 0.88],
		"mint": [0.035, 0.24, 0.30, 0.46, 0.12, 0.975, 0.93, 0.88],
		"lavender": [0.075, 0.24, 0.30, 0.44, 0.13, 0.97, 0.92, 0.87],
		"peach": [0.018, 0.26, 0.34, 0.50, 0.10, 0.975, 0.93, 0.88],
		"sunset": [-0.028, 0.32, 0.42, 0.56, 0.12, 0.97, 0.91, 0.86],
	}
	var p: Array = presets.get(theme_name, presets["cream"])
	var h := fposmod(accent.h + float(p[0]), 1.0)
	var s := clampf(accent.s, 0.35, 1.0)
	return {
		"bg": Color.from_hsv(h, s * float(p[1]), float(p[5])),
		"far": Color.from_hsv(h, s * float(p[2]), float(p[6])),
		"near": Color.from_hsv(h, s * float(p[3]), float(p[7])),
		"accent": Color.from_hsv(h, s * float(p[4]), 1.0),
	}
