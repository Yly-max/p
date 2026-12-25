extends RefCounted
## 角色图鉴：所有角色共用橙色方块的矩形造型，只改变主体配色；颜色可自由自定义。

const DEFAULT_ID := "orange"

const CHARACTERS := [
	{"id": "orange", "color": Color("#FF8A1F"), "name_key": "char_orange_name", "tag_key": "char_orange_tag"},
	{"id": "sky", "color": Color("#3B8DFF"), "name_key": "char_sky_name", "tag_key": "char_sky_tag"},
	{"id": "cherry", "color": Color("#F0455A"), "name_key": "char_cherry_name", "tag_key": "char_cherry_tag"},
	{"id": "mint", "color": Color("#20C7A0"), "name_key": "char_mint_name", "tag_key": "char_mint_tag"},
	{"id": "violet", "color": Color("#8B6CF6"), "name_key": "char_violet_name", "tag_key": "char_violet_tag"},
	{"id": "lemon", "color": Color("#FFC53D"), "name_key": "char_lemon_name", "tag_key": "char_lemon_tag"},
	{"id": "sakura", "color": Color("#FF6FAE"), "name_key": "char_sakura_name", "tag_key": "char_sakura_tag"},
	{"id": "graphite", "color": Color("#5A6B82"), "name_key": "char_graphite_name", "tag_key": "char_graphite_tag"},
]

## 自定义颜色面板的推荐色（点击即可套用到当前角色）。
const SWATCHES := [
	Color("#FF8A1F"), Color("#FF5A3C"), Color("#F0455A"), Color("#FF6FAE"),
	Color("#C86BF2"), Color("#8B6CF6"), Color("#3B8DFF"), Color("#22B8E6"),
	Color("#20C7A0"), Color("#5FCB4A"), Color("#FFC53D"), Color("#B08A5A"),
	Color("#5A6B82"), Color("#2F3B4C"), Color("#E8E2D6"), Color("#FF2D7A"),
]


static func has_id(id: String) -> bool:
	for c in CHARACTERS:
		if str(c["id"]) == id:
			return true
	return false


static func get_character(id: String) -> Dictionary:
	for c in CHARACTERS:
		if str(c["id"]) == id:
			return c
	return CHARACTERS[0]


static func default_color(id: String) -> Color:
	return get_character(id)["color"]


static func index_of(id: String) -> int:
	for i in range(CHARACTERS.size()):
		if str(CHARACTERS[i]["id"]) == id:
			return i
	return 0
