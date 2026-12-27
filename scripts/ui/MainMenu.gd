extends Control
## 主菜单 v2.2：中央舞台 + 四张居中功能卡 + 底部主操作 Dock。
## 解决 v2.1 左侧按钮柱臃肿、过偏的问题：所有核心功能都在视野中心区域对称分布，
## 签到拥有「功能卡 + 舞台旋转徽章 + 公告胶囊快捷入口」三重醒目入口，但不堆左边缘、不藏角落、不挡中央舞台。

const UiKit = preload("res://scripts/ui/UiKit.gd")
const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const Daily = preload("res://scripts/data/DailyChallenge.gd")
const Characters = preload("res://scripts/data/CharacterCatalog.gd")
const LucianProgressBar = preload("res://scripts/ui/LucianProgressBar.gd")

const MenuAnim = preload("res://scripts/ui/MenuAnim.gd")
const HeroBackdrop = preload("res://scripts/ui/LucianHeroBackdrop.gd")
const ParticleWord = preload("res://scripts/ui/LucianParticleWord.gd")
const RippleLogo = preload("res://scripts/ui/LucianRippleLogo.gd")
const ScrambleLine = preload("res://scripts/ui/LucianScrambleLine.gd")
const WordCube = preload("res://scripts/ui/LucianWordCube.gd")
const SpinBadge = preload("res://scripts/ui/LucianSpinBadge.gd")
const ShinePill = preload("res://scripts/ui/LucianShinePill.gd")
const InkButton = preload("res://scripts/ui/LucianInkButton.gd")
const RollingButton = preload("res://scripts/ui/LucianRollingButton.gd")
const FeatureCard = preload("res://scripts/ui/LucianFeatureCard.gd")
const HeroEntrance = preload("res://scripts/ui/LucianHeroEntrance.gd")
const MenuHeroShow = preload("res://scripts/ui/MenuHeroShow.gd")
const LucianConfetti = preload("res://scripts/ui/LucianConfetti.gd")
const LucianToast = preload("res://scripts/ui/LucianToast.gd")

## Lucian UX/UI Prompt #378 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#378
## Lucian UX/UI Prompt #226 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#226
## Lucian UX/UI Prompt #205 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#205
## Lucian UX/UI Prompt #245 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#245
## Lucian UX/UI Prompt #338 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#338
## Lucian UX/UI Prompt #348 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#348
## Lucian UX/UI Prompt #270 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#270
## Lucian UX/UI Prompt #252 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#252
## Lucian UX/UI Prompt #006 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#006
## Lucian UX/UI Prompt #009 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#009
## Lucian UX/UI Prompt #228 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#228
## Lucian UX/UI Prompt #216 · MIT License (c) 2026 Seokwoooo · https://lucianlabs.dev/uxui-prompt/#216

# 保留原有成员名以兼容自动化测试与外部调用
var _start_button: Button
var _continue_button: Button
var _daily_button: Button
var _checkin_button: Button
var _journal_button: Button
var _char_button: Button
var _help_button: Button
var _quit_button: Button
var _daily_hint: Label
var _star_bar
var _progress_label: Label

var _help_overlay: Control
var _help_close_button: Button
var _rebind_panel: Control
var _device_label: Label
var _touch_state_label: Label
var _touch_buttons: Dictionary = {}

# 新版舞台与动效节点
var _stage: Control
var _backdrop226
var _particle378
var _ripple205
var _scramble245
var _cube338
var _badge348
var _pill252
var _replay_btn: Button
var _cards: Array = []
var _card_holders: Array = []
var _card_base_positions: Array = []
var _parallax_chips: Array = []     # {node, base_pos, z, period, delay, amp}
var _logo_holder: Control
var _scramble_holder: Control
var _dock_buttons: Array = []
var _entrance
var _time := 0.0
var _muted := false
var has_forced_mouse := false
var forced_mouse_pos := Vector2.ZERO
var _confetti: Control
var _mute_btn: Button
var _lang_buttons: Dictionary = {}


func _ready() -> void:
	theme = UiKit.make_theme()
	_build_background_decor()
	_build_header()
	_build_stage()
	_build_scramble_strip()
	_build_feature_cards()
	_build_dock()
	_build_bottom_strip()
	_confetti = LucianConfetti.new()
	_confetti.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_confetti)
	_confetti.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_help_overlay()
	_build_rebind_panel()
	_refresh_progress()
	_refresh_cards()

	_entrance = HeroEntrance.new()
	_setup_entrance_entries()
	_entrance.play()
	_ripple205.send_wave()
	_continue_button.call_deferred("grab_focus")


func _build_background_decor() -> void:
	# 页面自身在 _draw 绘制奶油主题底色，此处不加全屏拦截控件
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	# #270 Cursor-parallax：根据光标在屏幕中的归一化位置，按 data-z 深度偏移；离开窗口回中
	if has_forced_mouse:
		_particle378.has_override_ptr = true
		_particle378.override_ptr = (forced_mouse_pos - _particle378.global_position) if _particle378.get_global_rect().has_point(forced_mouse_pos) else Vector2(-999, -999)
		_backdrop226.has_override_ptr = true
		_backdrop226.override_ptr = forced_mouse_pos if _stage.get_global_rect().has_point(forced_mouse_pos) else Vector2(-200, -200)
		# 同步触发 hover 态（#009 滚字等读取 mouse_entered 信号，由 Input.parse_input_event 或手动发通知）
	var mp := forced_mouse_pos if has_forced_mouse else get_global_mouse_position()
	var inside := Rect2(Vector2.ZERO, Vector2(1280, 720)).has_point(mp)
	var nx := (mp.x / 1280.0 - 0.5) if inside else 0.0
	var ny := (mp.y / 720.0 - 0.5) if inside else 0.0

	# 四张功能卡共享光标与光强（#228 光跨卡照亮邻卡边缘）
	var row_rect := Rect2(Vector2(100, 446), Vector2(1080, 140))
	var glow_on := 1.0 if row_rect.has_point(mp) else 0.0
	for i in range(_cards.size()):
		var card = _cards[i]
		card.pointer_global = mp
		card.glow_target = glow_on
		if i < _card_holders.size() and is_instance_valid(_card_holders[i]):
			var holder: Control = _card_holders[i]
			var z: float = [0.45, 0.7, 1.0, 1.25][i]
			# u270-f 上下浮动 7px 正弦近似 + 光标反向视差 (-nx*16*z, -ny*12*z)
			var bob := sin(_time * TAU / (4.6 + i * 0.4) + i * 1.3) * 2.5
			var target_off := Vector2(-nx * 14.0 * z, -ny * 10.0 * z + bob)
			var base: Vector2 = _card_base_positions[i]
			# 过渡 .5s cubic-bezier(.2,.8,.3,1)：指数趋近近似平滑过渡
			var k := 1.0 - exp(-delta * 7.0)
			holder.position = holder.position.lerp(base + target_off, k)

	# 舞台内浮游小卡片深度视差（z = 0.9 / 1.4 / 1.6，更明显的漂浮层次）
	for chip in _parallax_chips:
		var node: Control = chip["node"]
		if not is_instance_valid(node):
			continue
		var z := float(chip["z"])
		var ph := fmod(maxf(0.0, _time - float(chip["delay"])), float(chip["period"])) / float(chip["period"])
		# ease-in-out infinite alternate 上下 -7px
		var cycle := 0.5 - 0.5 * cos(ph * TAU)
		var bob_y := -7.0 * cycle
		var tx := -nx * 16.0 * z
		var ty := -ny * 12.0 * z + bob_y
		var cur: Vector2 = node.position
		var target: Vector2 = Vector2(chip["base_pos"]) + Vector2(tx, ty)
		node.position = cur.lerp(target, 1.0 - exp(-delta * 9.0))

	queue_redraw()


func _draw() -> void:
	var w := 1280.0
	var h := 720.0
	draw_rect(Rect2(0, 0, w, h), UiKit.C_BG)
	# 背景两侧浅色调几何装饰块（克制、低饱和，衬托中央深色舞台）
	draw_rect(Rect2(0, 0, 64, h), Color(UiKit.C_ACCENT_PALE.r, UiKit.C_ACCENT_PALE.g, UiKit.C_ACCENT_PALE.b, 0.45))
	draw_rect(Rect2(w - 64, 0, 64, h), Color(UiKit.C_ACCENT_PALE.r, UiKit.C_ACCENT_PALE.g, UiKit.C_ACCENT_PALE.b, 0.45))
	for item in [[18, 116, 18], [26, 510, 24], [1234, 148, 20], [1224, 476, 26], [1016, 62, 10], [232, 62, 12]]:
		draw_rect(Rect2(item[0], item[1], item[2], item[2]), Color(UiKit.C_ACCENT_PALE_2.r, UiKit.C_ACCENT_PALE_2.g, UiKit.C_ACCENT_PALE_2.b, 0.8))
	# 顶部细主题色条与底部地面细条
	draw_rect(Rect2(0, 0, w, 4), UiKit.C_ORANGE)
	draw_rect(Rect2(0, h - 12, w, 12), UiKit.C_SLATE)
	draw_rect(Rect2(0, h - 14, w, 2), UiKit.C_SLATE_LIGHT)


# ---------------------------------------------------------------------------
# 顶部栏：波纹字母标志 + 音效开关 + 四语言直接切换胶囊（不再藏下拉框）
# ---------------------------------------------------------------------------

func _build_header() -> void:
	_logo_holder = Control.new()
	_logo_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_logo_holder)
	_logo_holder.position = Vector2(56, 24)
	_logo_holder.size = Vector2(264, 38)

	_ripple205 = RippleLogo.new()
	_ripple205.text = "ORANGE ROLL"
	_ripple205.font_size = 23
	_ripple205.amp = 22.0
	_ripple205.sig = 28.0
	_ripple205.ink_color = UiKit.C_SLATE
	_logo_holder.add_child(_ripple205)
	_ripple205.position = Vector2.ZERO
	_ripple205.size = Vector2(264, 38)

	# 让 Logo 可点击发送波浪
	_ripple205.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_ripple205.send_wave()
			_particle378.replay_assemble()
	)

	var ver := UiKit.make_label("v2.2.0", 13, UiKit.C_ORANGE_DARK, true)
	_logo_holder.add_child(ver)
	ver.position = Vector2(272, 12)
	ver.size = Vector2(80, 24)

	# 顶部右侧：音效开关 + 四语言分段胶囊（键盘与鼠标均可点）
	_mute_btn = UiKit.make_button("♪", false, 46.0, 34.0, 16)
	_mute_btn.tooltip_text = "Music / Sound"
	_mute_btn.pressed.connect(_on_mute_pressed)
	add_child(_mute_btn)
	_mute_btn.position = Vector2(882, 26)

	var codes := ["zh_CN", "en", "ja", "ko"]
	var labels := ["中文", "EN", "日", "한"]
	var lx := 936.0
	for i in range(codes.size()):
		var b := UiKit.make_button(labels[i], false, 72.0 if i == 0 else 62.0, 34.0, 14)
		add_child(b)
		var w := 72.0 if i == 0 else 62.0
		b.position = Vector2(lx, 26)
		lx += w + 8.0
		_lang_buttons[codes[i]] = b
		b.pressed.connect(_on_lang_pill.bind(codes[i]))
	_style_lang_buttons()


func _style_lang_buttons() -> void:
	for code in _lang_buttons.keys():
		var b: Button = _lang_buttons[code]
		var active: bool = str(code) == GameManager.language
		b.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_SLATE if active else UiKit.C_CREAM, UiKit.C_SLATE if active else Color("#D6C6B2"), 2, 10.0, 4.0))
		b.add_theme_stylebox_override("hover", UiKit.make_style_box(Color("#3A4C63") if active else Color("#FFF0DD"), UiKit.C_ORANGE, 2, 10.0, 4.0))
		b.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_ORANGE, 2, 10.0, 4.0))
		for st in ["font_color", "font_focus_color"]:
			b.add_theme_color_override(st, UiKit.C_TEXT_LIGHT if active else UiKit.C_SLATE)
		b.add_theme_color_override("font_hover_color", UiKit.C_TEXT_LIGHT if active else UiKit.C_SLATE)


func _show_menu_toast(msg: String) -> void:
	# #435 Toast 复用：放在顶部栏下方中央，不遮挡 Dock 与功能卡
	for ch in get_children():
		if ch.get_script() == LucianToast:
			ch.queue_free()
	var t: PanelContainer = LucianToast.new()
	t.message = msg
	t.duration = 2.0
	add_child(t)
	t.set_deferred("offset_top", -650.0)
	t.set_deferred("offset_bottom", -610.0)
	t.set_deferred("offset_left", -150.0)
	t.set_deferred("offset_right", 150.0)


func _on_lang_pill(code: String) -> void:
	if code == GameManager.language:
		return
	GameManager.set_language(code)
	if AudioManager != null:
		AudioManager.play_sfx("click")
	get_tree().call_deferred("reload_current_scene")


func _on_mute_pressed() -> void:
	_muted = not _muted
	AudioServer.set_bus_mute(0, _muted)
	_mute_btn.text = "✕" if _muted else "♪"
	_show_menu_toast("已静音" if _muted else "声音已开启")


# ---------------------------------------------------------------------------
# 中央深色主题舞台
# ---------------------------------------------------------------------------

func _build_stage() -> void:
	_stage = Control.new()
	_stage.mouse_filter = Control.MOUSE_FILTER_PASS
	_stage.position = Vector2(56, 84)
	_stage.size = Vector2(1168, 334)
	add_child(_stage)

	# #226 网格光束背景
	_backdrop226 = HeroBackdrop.new()
	_stage.add_child(_backdrop226)
	_backdrop226.position = Vector2.ZERO
	_backdrop226.size = _stage.size

	# #378 粒子聚字（点击切换词、鼠标拨开粒子）
	_particle378 = ParticleWord.new()
	_particle378.words = ["ORANGE ROLL", "JUMP HIGH", "ROLL ON"]
	_particle378.font_size = 86.0
	_stage.add_child(_particle378)
	_particle378.position = Vector2(96, 40)
	_particle378.size = Vector2(976, 202)

	# #270 浮游视差小卡（舞台内部两侧，深度不同，增加空间层次）
	_make_stage_chip(Vector2(26, 58), Vector2(150, 54), "★ %d/%d" % [GameManager.get_total_stars(), Catalog.LEVELS.size() * 3], I18n.t("mh_total_stars"), 1.35, 4.2, 0.0, true)
	_make_stage_chip(Vector2(32, 198), Vector2(136, 48), "%d  ×  6" % Catalog.LEVELS.size(), I18n.t("mh_levels_label"), 0.85, 5.4, 0.6, false)

	# #338 滚动词块（居中舞台下带）
	_cube338 = WordCube.new()
	_stage.add_child(_cube338)
	_cube338.position = Vector2((_stage.size.x - 560.0) * 0.5, 268)
	_cube338.size = Vector2(560, 52)
	_refresh_cube_words()

	# 底部舞台跑酷演出条（自绘代码动画，位于舞台下沿，不占词块位置：放在舞台底部整宽 46px 条带右侧? 与词块分行）
	# 将跑酷演出放在舞台左侧空白区（x=24..280, y=254..322），与中央词块互不遮挡
	var show := MenuHeroShow.new()
	show.custom_minimum_size = Vector2(252, 62)
	_stage.add_child(show)
	show.position = Vector2(24, 254)
	show.size = Vector2(252, 64)

	# #348 旋转环形签到徽章（舞台右下内侧，显眼且不占正中央）
	_badge348 = SpinBadge.new()
	_badge348.ring_text = ("DAILY CHECK IN · " + I18n.t("mh_ci_tag") + " · ")
	_badge348.show_dot = GameManager.can_checkin_today()
	_badge348.tooltip_text = I18n.t("menu_checkin")
	_stage.add_child(_badge348)
	_badge348.position = Vector2(_stage.size.x - 150.0, 188.0)
	_badge348.size = Vector2(108, 108)
	_badge348.pressed.connect(_on_checkin_pressed)

	# #216 Replay 按钮（右下角胶囊，重播整个开场编排）
	_replay_btn = UiKit.make_button("↻ " + I18n.t("mh_replay"), false, 124.0, 26.0, 11)
	_replay_btn.add_theme_stylebox_override("normal", UiKit.make_style_box(Color("#1C2A3E"), Color("#3B506E"), 1, 13.0, 6.0))
	_replay_btn.add_theme_stylebox_override("hover", UiKit.make_style_box(Color("#2A3D58"), UiKit.C_ORANGE, 1, 13.0, 6.0))
	_replay_btn.add_theme_color_override("font_color", Color("#E6EEF8"))
	_replay_btn.add_theme_color_override("font_hover_color", Color("#FFD166"))
	_stage.add_child(_replay_btn)
	_replay_btn.position = Vector2(_stage.size.x - 138.0, _stage.size.y - 36.0)
	_replay_btn.pressed.connect(_replay_intro)

	# 粒子提示微文案（右上角装饰说明，非功能入口）
	var ph := UiKit.make_label(I18n.t("mh_particle_hint"), 11, Color("#6E849F"))
	ph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(ph)
	ph.position = Vector2(_stage.size.x - 250.0, 20)
	ph.size = Vector2(220, 20)
	ph.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	# #252 扫光公告胶囊（最后添加，展开面板覆盖在粒子上层）
	_pill252 = ShinePill.new()
	_stage.add_child(_pill252)
	_pill252.position = Vector2((_stage.size.x - 440.0) * 0.5, 10.0)
	_pill252.size = Vector2(440, 32)
	_pill252.checkin_requested.connect(_on_checkin_pressed)
	_pill252.daily_requested.connect(_on_daily_pressed)
	_pill252.open_changed.connect(_on_pill_open_changed)
	_particle378.word_switched.connect(func(_w: String) -> void:
		if _confetti != null and not _confetti.reduced_motion:
			_confetti.burst(Vector2(640, 250))
	)
	_refresh_pill_data()


func _make_stage_chip(pos: Vector2, sz: Vector2, big_text: String, small_text: String, z: float, period: float, delay_s: float, clickable_stars: bool) -> void:
	var holder := PanelContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := UiKit.make_style_box(Color(0.10, 0.15, 0.23, 0.90), Color(1, 1, 1, 0.12), 1, 12.0, 8.0)
	holder.add_theme_stylebox_override("panel", sb)
	_stage.add_child(holder)
	holder.position = pos
	holder.size = sz
	holder.custom_minimum_size = sz

	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 0)
	holder.add_child(vb)
	var l1 := UiKit.make_label(big_text, 16, Color("#FFE1A8") if clickable_stars else Color("#FFFFFF"), true)
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(l1)
	var l2 := UiKit.make_label(small_text, 10, Color("#8FA4BF"))
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(l2)

	_parallax_chips.append({"node": holder, "base_pos": pos, "z": z, "period": period, "delay": delay_s})


func _refresh_cube_words() -> void:
	if _cube338 == null:
		return
	var w_arr := [I18n.t("mh_w0"), I18n.t("mh_w1"), I18n.t("mh_w2"), I18n.t("mh_w3")]
	var d_arr := [I18n.t("mh_d0"), I18n.t("mh_d1"), I18n.t("mh_d2"), I18n.t("mh_d3")]
	_cube338.configure(w_arr, d_arr)


func _refresh_pill_data() -> void:
	if _pill252 == null:
		return
	var msgs := [I18n.t("mh_pill_m0"), I18n.t("mh_pill_m1"), I18n.t("mh_pill_m2")]
	var items: Array = [
		{"tag": I18n.t("mh_ci_tag"), "title": "%s %d" % [I18n.t("mh_streak_short"), GameManager.checkin_current_streak()], "sub": I18n.t("mh_sub_ci")},
		{"tag": I18n.t("mh_daily_short"), "title": I18n.t("menu_daily"), "sub": I18n.t("mh_sub_daily")},
		{"tag": I18n.t("mh_char_tag"), "title": I18n.t("ci_reward_title"), "sub": I18n.t("mh_sub_char")},
	]
	_pill252.refresh_content(I18n.t("mh_pill_tag"), msgs, items)


func _on_pill_open_changed(is_open: bool) -> void:
	# 原 .u252.is-open .u252-hr { opacity: .25 }：展开时中央粒子字弱化到 0.25
	var tw := create_tween()
	tw.tween_property(_particle378, "modulate:a", 0.25 if is_open else 1.0, 0.3)


# ---------------------------------------------------------------------------
# 乱码解码寄语行（#245）
# ---------------------------------------------------------------------------

func _build_scramble_strip() -> void:
	_scramble_holder = Control.new()
	_scramble_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_scramble_holder)
	_scramble_holder.position = Vector2(140, 424)
	_scramble_holder.size = Vector2(1000, 30)

	_scramble245 = ScrambleLine.new()
	_scramble245.font_size = 15
	_scramble245.text_color = UiKit.C_SLATE
	_scramble245.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_scramble245.tooltip_text = I18n.t("mh_particle_hint")
	_scramble_holder.add_child(_scramble245)
	_scramble245.position = Vector2.ZERO
	_scramble245.size = Vector2(1000, 30)
	_scramble245.set_lines(_pick_whisper_lines(), true)


func _pick_whisper_lines() -> Array:
	var pool: Array = []
	var start := (int(Time.get_unix_time_from_system()) % 50)
	for i in range(3):
		pool.append(I18n.level_whisper((start + i * 7) % Catalog.LEVELS.size()))
	return pool


# ---------------------------------------------------------------------------
# 四张居中功能卡（签到 / 每日一关 / 角色 / 寄语册）——#228 辉光 + #270 视差
# ---------------------------------------------------------------------------

func _build_feature_cards() -> void:
	var cw := 248.0
	var ch := 108.0
	var gap := 18.0
	var total := 4.0 * cw + 3.0 * gap
	var start_x := (1280.0 - total) * 0.5
	var y := 460.0

	var kinds := ["ci", "daily", "char", "journal"]
	for i in range(4):
		var holder := Control.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(holder)
		var pos := Vector2(start_x + float(i) * (cw + gap), y)
		holder.position = pos
		holder.size = Vector2(cw, ch)
		_card_holders.append(holder)
		_card_base_positions.append(pos)

		var card: Button = FeatureCard.new()
		card.kind = i
		card.custom_minimum_size = Vector2(cw, ch)
		holder.add_child(card)
		card.position = Vector2.ZERO
		card.size = Vector2(cw, ch)

		match kinds[i]:
			"ci":
				card.accent_override = UiKit.C_ORANGE
				card.pressed.connect(_on_checkin_pressed)
				_checkin_button = card
			"daily":
				card.pressed.connect(_on_daily_pressed)
				_daily_button = card
			"char":
				card.pressed.connect(_on_char_pressed)
				_char_button = card
			"journal":
				card.pressed.connect(_on_journal_pressed)
				_journal_button = card
		_cards.append(card)


func _refresh_cards() -> void:
	if _cards.size() < 4:
		return
	# 0. 签到卡
	var can_ci: bool = GameManager.can_checkin_today()
	_cards[0].title_text = I18n.t("menu_checkin")
	_cards[0].status_active = can_ci
	_cards[0].status_text = I18n.t("mh_can_ci") if can_ci else I18n.t("mh_ci_done")
	_cards[0].value_text = "%s %d" % [I18n.t("mh_streak_short"), GameManager.checkin_current_streak()]
	_cards[0].sub_text = I18n.t("ci_cards") % GameManager.makeup_cards
	if _badge348 != null:
		_badge348.show_dot = can_ci

	# 1. 每日一关卡
	var key := Daily.today_key()
	var rec: Dictionary = GameManager.daily_record
	var best_str := str(rec.get("time", 0.0))
	_cards[1].title_text = I18n.t("menu_daily")
	_cards[1].status_text = I18n.t("mh_today_mirror") if Daily.is_mirror(key) else I18n.t("mh_today_classic")
	if str(rec.get("date", "")) == key and float(rec.get("time", 0.0)) > 0.0:
		_cards[1].value_text = I18n.t("mh_daily_best") % GameManager.format_time(float(rec["time"]))
	else:
		_cards[1].value_text = I18n.t("mh_not_yet")
	_cards[1].sub_text = I18n.t("mh_daily_sub")
	if _daily_hint != null:
		_daily_hint.text = _cards[1].value_text

	# 2. 角色卡
	var cinfo: Dictionary = Characters.get_character(GameManager.character_id)
	_cards[2].title_text = I18n.t("menu_char")
	_cards[2].status_text = I18n.t("mh_char_sub")
	_cards[2].value_text = I18n.t(str(cinfo.get("name_key", "char_orange_name")))
	_cards[2].body_color = Characters.default_color(GameManager.character_id)
	if GameManager.is_custom_color():
		_cards[2].body_color = GameManager.custom_color
	_cards[2].sub_text = I18n.t("char_roster")

	# 3. 寄语册卡
	var cleared := 0
	for i in range(Catalog.LEVELS.size()):
		if GameManager.is_whisper_unlocked(i):
			cleared += 1
	_cards[3].title_text = I18n.t("menu_journal")
	_cards[3].status_text = I18n.t("mh_journal_sub")
	_cards[3].value_text = "%d / %d" % [cleared, Catalog.LEVELS.size()]
	_cards[3].show_progress = true
	_cards[3].progress_ratio = float(cleared) / float(Catalog.LEVELS.size())
	_cards[3].sub_text = "★ %d / %d · %s" % [GameManager.get_total_stars(), Catalog.LEVELS.size() * 3, I18n.t("menu_journal")]


# ---------------------------------------------------------------------------
# 底部主操作 Dock：继续游戏（墨水涟漪） + 选关 / 说明（滚字按钮） + 退出
# ---------------------------------------------------------------------------

func _build_dock() -> void:
	_continue_button = InkButton.new()
	_continue_button.text = I18n.t("menu_continue")
	_continue_button.font_size = 21
	_continue_button.custom_minimum_size = Vector2(464, 64)
	add_child(_continue_button)
	_continue_button.position = Vector2(124, 584)
	_continue_button.size = Vector2(464, 64)
	_continue_button.pressed.connect(_on_continue_pressed)
	_dock_buttons.append(_continue_button)

	_start_button = RollingButton.new()
	_start_button.text = I18n.t("menu_start")
	_start_button.font_size = 20
	_start_button.dark_mode = true
	_start_button.custom_minimum_size = Vector2(236, 64)
	add_child(_start_button)
	_start_button.position = Vector2(604, 584)
	_start_button.size = Vector2(236, 64)
	_start_button.pressed.connect(_on_start_pressed)
	_dock_buttons.append(_start_button)

	_help_button = RollingButton.new()
	_help_button.text = I18n.t("menu_help")
	_help_button.font_size = 19
	_help_button.dark_mode = true
	_help_button.custom_minimum_size = Vector2(172, 64)
	add_child(_help_button)
	_help_button.position = Vector2(856, 584)
	_help_button.size = Vector2(172, 64)
	_help_button.pressed.connect(_on_help_pressed)
	_dock_buttons.append(_help_button)

	_quit_button = RollingButton.new()
	_quit_button.text = I18n.t("menu_quit")
	_quit_button.font_size = 18
	_quit_button.show_orb = false
	_quit_button.dark_mode = true
	_quit_button.custom_minimum_size = Vector2(112, 64)
	add_child(_quit_button)
	_quit_button.position = Vector2(1044, 584)
	_quit_button.size = Vector2(112, 64)
	_quit_button.pressed.connect(_on_quit_pressed)
	_dock_buttons.append(_quit_button)


func _build_bottom_strip() -> void:
	_progress_label = UiKit.make_label("", 12, UiKit.C_MUTED, true)
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_progress_label)
	_progress_label.position = Vector2(280, 660)
	_progress_label.size = Vector2(720, 20)

	_star_bar = LucianProgressBar.new()
	_star_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_star_bar)
	_star_bar.position = Vector2(500, 685)
	_star_bar.size = Vector2(280, 10)
	_star_bar.configure(UiKit.C_ACCENT_PALE_2, UiKit.C_ORANGE, 6.0)

	_daily_hint = UiKit.make_label("", 11, UiKit.C_ORANGE_DARK, true)
	_daily_hint.visible = false
	add_child(_daily_hint)


# ---------------------------------------------------------------------------
# #216 交错入场编排与重播
# ---------------------------------------------------------------------------

func _setup_entrance_entries() -> void:
	_entrance.register(_logo_holder, 0.0, -12.0, false)
	_entrance.register(_pill252, 180.0, 14.0, false)
	_entrance.register(_cube338, 300.0, 14.0, false)
	_entrance.register(_badge348, 420.0, 16.0, false)
	_entrance.register(_replay_btn, 520.0, 10.0, false)
	# 词组按 300 + i*70ms 入场
	_entrance.register(_scramble_holder, 620.0, 14.0, false)
	for i in range(_cards.size()):
		_entrance.register(_cards[i], 700.0 + float(i) * 80.0, 18.0, false)
	# 舞台本身按 .u216-sc 节奏（delay 140ms、1.1s 立起归位）
	_entrance.register(_stage, 120.0, 40.0, true)
	for i in range(_dock_buttons.size()):
		_entrance.register(_dock_buttons[i], 760.0 + float(i) * 70.0, 14.0, false)


func _replay_intro() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	_entrance.play()
	_particle378.replay_assemble()
	_ripple205.send_wave()
	if _confetti != null:
		_confetti.clear()
		_confetti.burst(Vector2(640, 320))


# ---------------------------------------------------------------------------
# 进度摘要
# ---------------------------------------------------------------------------

func _refresh_progress() -> void:
	var cleared := 0
	for i in range(Catalog.LEVELS.size()):
		if GameManager.get_best_time(i) >= 0.0:
			cleared += 1
	_progress_label.text = I18n.t("menu_progress") % [cleared, Catalog.LEVELS.size(), GameManager.get_total_stars(), Catalog.LEVELS.size() * 3, GameManager.best_streak]
	if _star_bar != null:
		_star_bar.call_deferred("set_ratio", float(GameManager.get_total_stars()) / float(Catalog.LEVELS.size() * 3), true, true)
	var next_idx := GameManager.next_unplayed_index()
	var info: Dictionary = Catalog.LEVELS[next_idx]
	if _continue_button != null and _continue_button.has_method("set_label"):
		_continue_button.set_label("%s · %s" % [I18n.t("menu_continue"), str(info["id"])])
	elif _continue_button != null:
		_continue_button.text = I18n.t("menu_continue")
	_cards_refresh_safe()


func _cards_refresh_safe() -> void:
	if not _cards.is_empty():
		_refresh_cards()


# ---------------------------------------------------------------------------
# 操作说明与改键弹窗（完整保留原有结构与行为）
# ---------------------------------------------------------------------------

func _build_language_selector() -> void:
	# 新版直接使用顶部四语言胶囊，此接口保留为空操作以兼容旧调用
	pass


func _on_language_selected(_index: int, option: OptionButton) -> void:
	if option.selected < 0 or option.selected >= I18n.LANGUAGES.size():
		return
	_on_lang_pill(str(I18n.LANGUAGES[option.selected]["code"]))


func _build_help_overlay() -> void:
	_help_overlay = Control.new()
	_help_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_help_overlay.visible = false
	add_child(_help_overlay)
	_help_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var dim := ColorRect.new()
	dim.color = Color(0.07, 0.10, 0.14, 0.66)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_help_overlay.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_help_overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel := UiKit.make_panel(UiKit.C_CREAM, UiKit.C_SLATE, 3, 30.0)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 9)
	box.custom_minimum_size.x = 820.0
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(box)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 16)
	title_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(title_row)
	title_row.add_child(UiKit.make_label(I18n.t("menu_help"), 34, UiKit.C_SLATE, true))
	var title_spacer := UiKit.make_spacer(Vector2(0, 0))
	title_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title_spacer)
	_device_label = UiKit.make_label("", 15, UiKit.C_MUTED)
	_device_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_row.add_child(_device_label)

	var divider := UiKit.make_rect(UiKit.C_ORANGE, Vector2(64, 4))
	divider.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_child(divider)
	box.add_child(UiKit.make_spacer(Vector2(0, 2)))

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 7)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(grid)

	var headers := [I18n.t("help_operation"), I18n.t("help_keyboard"), I18n.t("help_touch")]
	for i in range(headers.size()):
		var h := UiKit.make_label(headers[i], 14, UiKit.C_ORANGE_DARK if i > 0 else UiKit.C_MUTED, true)
		if i == 0:
			h.custom_minimum_size.x = 56.0
		elif i == 1:
			h.custom_minimum_size.x = 340.0
		else:
			h.custom_minimum_size.x = 344.0
		grid.add_child(h)

	var rows := [
		[I18n.t("help_move"), I18n.t("help_move_key"), I18n.t("help_move_touch")],
		[I18n.t("help_jump"), I18n.t("help_jump_key"), I18n.t("help_jump_touch")],
		[I18n.t("help_pause"), I18n.t("help_pause_key"), I18n.t("help_pause_touch")],
		[I18n.t("help_restart"), I18n.t("help_restart_key"), I18n.t("help_restart_touch")],
		[I18n.t("help_confirm"), I18n.t("help_confirm_key"), I18n.t("help_confirm_touch")],
	]
	for row in rows:
		grid.add_child(UiKit.make_label(row[0], 17, UiKit.C_MUTED, true))
		grid.add_child(UiKit.make_label(row[1], 17, UiKit.C_TEXT))
		grid.add_child(UiKit.make_label(row[2], 17, UiKit.C_TEXT))

	box.add_child(UiKit.make_spacer(Vector2(0, 2)))

	var touch_panel := UiKit.make_panel(Color("#F3E7D6"), Color("#E0CFB8"), 2, 12.0)
	box.add_child(touch_panel)
	var touch_row := HBoxContainer.new()
	touch_row.add_theme_constant_override("separation", 8)
	touch_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_panel.add_child(touch_row)
	touch_row.add_child(UiKit.make_label(I18n.t("help_touch_label"), 18, UiKit.C_SLATE, true))
	touch_row.add_child(UiKit.make_spacer(Vector2(10, 0)))
	_touch_state_label = UiKit.make_label("", 15, UiKit.C_MUTED)
	_touch_state_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_touch_state_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	touch_row.add_child(_touch_state_label)
	var modes := [["auto", I18n.t("help_touch_auto")], ["on", I18n.t("help_touch_on")], ["off", I18n.t("help_touch_off")]]
	for item in modes:
		var btn := Button.new()
		btn.text = item[1]
		btn.custom_minimum_size = Vector2(76, 36)
		btn.focus_mode = Control.FOCUS_ALL
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_override("font", UiKit.bold_font())
		btn.add_theme_font_size_override("font_size", 16)
		btn.pressed.connect(_on_touch_mode_pressed.bind(item[0]))
		touch_row.add_child(btn)
		_touch_buttons[item[0]] = btn

	var note := UiKit.make_label(I18n.t("help_note"), 15, UiKit.C_MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size.x = 820.0
	box.add_child(note)

	var gamepad_note := UiKit.make_label(I18n.t("help_gamepad"), 15, UiKit.C_MUTED)
	gamepad_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gamepad_note.custom_minimum_size.x = 820.0
	box.add_child(gamepad_note)
	box.add_child(UiKit.make_spacer(Vector2(0, 4)))

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 14)
	action_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(action_row)
	var rebind_button := UiKit.make_button(I18n.t("rebind_open"), false, 220.0, 50.0, 20)
	rebind_button.pressed.connect(_show_rebind)
	action_row.add_child(rebind_button)
	_help_close_button = UiKit.make_button(I18n.t("help_close"), true, 240.0, 50.0, 20)
	_help_close_button.pressed.connect(_hide_help)
	action_row.add_child(_help_close_button)
	_refresh_help_state()


func _build_rebind_panel() -> void:
	var panel: Control = load("res://scripts/ui/RebindPanel.gd").new()
	panel.name = "RebindPanel"
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rebind_panel = panel


func _show_rebind() -> void:
	if _rebind_panel != null:
		_rebind_panel.call("open")


func _hide_rebind() -> void:
	if _rebind_panel != null:
		_rebind_panel.call("close")


func _refresh_help_state() -> void:
	_device_label.text = I18n.t("device_label") % GameManager.get_device_label()
	var mode := GameManager.touch_mode
	if mode == "auto":
		_touch_state_label.text = I18n.t("help_touch_auto_show") if GameManager.is_mobile_device() else I18n.t("help_touch_auto_hide")
	elif mode == "on":
		_touch_state_label.text = I18n.t("help_touch_on_desc")
	else:
		_touch_state_label.text = I18n.t("help_touch_off_desc")
	for key in _touch_buttons.keys():
		_apply_touch_button_style(_touch_buttons[key], key == mode)


func _apply_touch_button_style(button: Button, selected: bool) -> void:
	if selected:
		button.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_ORANGE, UiKit.C_ORANGE_DARK, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("hover", UiKit.make_style_box(UiKit.C_ORANGE_HOVER, UiKit.C_ORANGE_DARK, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("pressed", UiKit.make_style_box(UiKit.C_ORANGE_PRESSED, UiKit.C_ORANGE_DARK, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_SLATE, 3, 10.0, 6.0))
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(state, UiKit.C_TEXT)
	else:
		button.add_theme_stylebox_override("normal", UiKit.make_style_box(UiKit.C_CREAM, Color("#CBBBA5"), 2, 10.0, 6.0))
		button.add_theme_stylebox_override("hover", UiKit.make_style_box(Color("#FFF0DD"), UiKit.C_ORANGE, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("pressed", UiKit.make_style_box(Color("#F0E2D0"), UiKit.C_ORANGE_DARK, 2, 10.0, 6.0))
		button.add_theme_stylebox_override("focus", UiKit.make_style_box(Color(0, 0, 0, 0), UiKit.C_ORANGE, 3, 10.0, 6.0))
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(state, UiKit.C_SLATE)


func _on_touch_mode_pressed(mode: String) -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.set_touch_mode(mode)
	_refresh_help_state()


func _show_help() -> void:
	_refresh_help_state()
	_help_overlay.visible = true
	_help_close_button.call_deferred("grab_focus")


func _hide_help() -> void:
	_help_overlay.visible = false
	_continue_button.call_deferred("grab_focus")


func _on_start_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_level_select()


func _on_continue_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.start_level(GameManager.next_unplayed_index())


func _on_daily_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("daily")
	if _pill252 != null and _pill252.is_open:
		_pill252.is_open = false
	GameManager.start_daily()


func _on_checkin_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_checkin()


func _on_journal_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_journal()


func _on_char_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	GameManager.goto_character_select()


func _on_help_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	_show_help()


func _on_quit_pressed() -> void:
	if AudioManager != null:
		AudioManager.play_sfx("click")
	get_tree().quit()


func _unhandled_input(event: InputEvent) -> void:
	if _rebind_panel != null and _rebind_panel.visible:
		if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
			_hide_rebind()
			get_viewport().set_input_as_handled()
		return
	if _help_overlay != null and _help_overlay.visible:
		if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
			_hide_help()
			get_viewport().set_input_as_handled()
