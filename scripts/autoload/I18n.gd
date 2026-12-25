extends Node
## 多语言字典与查询。所有 UI 文案、关卡名与副标题都通过 t(key) 获取。
## 语言设置由 GameManager 持久化，本节点只负责当前语言与翻译表。

const Catalog = preload("res://scripts/level/LevelCatalog.gd")
const LevelText = preload("res://scripts/level/LevelI18n.gd")

const LANGUAGES := [
	{"code": "zh_CN", "name": "简体中文"},
	{"code": "en", "name": "English"},
	{"code": "ja", "name": "日本語"},
	{"code": "ko", "name": "한국어"},
]

var locale: String = "zh_CN"

var _strings: Dictionary = {
	"zh_CN": {
		"app_label": "矩形几何平台跳跃", "app_tagline": "翻滚、跳跃，抵达青色终点。",
		"menu_start": "开始游戏", "menu_help": "操作说明", "menu_quit": "退出游戏",
		"menu_footer": "v2.0  ·  Godot 4.7.2  ·  电脑 / Android",
		"menu_progress": "已解锁 %d / %d 关  ·  已收集 %d / %d 枚",
		"menu_language": "语言",
		"help_title": "操作说明", "help_operation": "操作", "help_keyboard": "键盘", "help_touch": "触屏",
		"help_move": "移动", "help_jump": "跳跃", "help_pause": "暂停", "help_restart": "重开", "help_confirm": "确认",
		"help_move_key": "A / D 或 ← / →", "help_jump_key": "空格 / W / ↑（按住更高，轻点更矮）",
		"help_pause_key": "Esc 或右上角暂停按钮", "help_restart_key": "R 或暂停菜单「重玩本关」",
		"help_confirm_key": "Enter / 空格，或鼠标点击",
		"help_move_touch": "左下「左」「右」键，可同时按住", "help_jump_touch": "右下「跳」键（按住更高，轻点更矮）",
		"help_pause_touch": "右上角暂停按钮", "help_restart_touch": "暂停菜单「重玩本关」", "help_confirm_touch": "直接点击按钮",
		"help_touch_label": "触屏按键", "help_touch_auto": "自动", "help_touch_on": "开启", "help_touch_off": "关闭",
		"help_touch_auto_show": "自动 · 当前显示触控按键", "help_touch_auto_hide": "自动 · 当前不显示触控按键",
		"help_touch_on_desc": "已开启 · 关卡内始终显示触控按键", "help_touch_off_desc": "已关闭 · 始终使用键盘 / 鼠标",
		"help_note": "橙色方块每次主动跳跃都会翻滚一周。红色是危险块，黄色是收集品，青色门框是终点；弹簧、移动平台、碎裂块与单向平台会逐关登场。",
		"help_close": "知道了", "help_gamepad": "手柄：左摇杆 / 十字键移动，A / Cross 跳跃，Start 暂停。", "rebind_open": "按键设置", "rebind_title": "按键设置", "rebind_move_left": "向左移动", "rebind_move_right": "向右移动", "rebind_jump": "跳跃", "rebind_restart": "重开本关", "rebind_pause": "暂停游戏", "rebind_wait": "按任意键…", "rebind_reset": "恢复默认", "rebind_back": "返回",
		"device_label": "当前设备：%s", "device_windows": "电脑端（%s）", "device_android": "Android 移动设备",
		"device_ios": "iOS 移动设备", "device_mobile": "移动设备",
		"pause_tooltip": "暂停 (Esc)", "pause_eyebrow": "P A U S E D", "pause_title": "已暂停",
		"pause_resume": "继续游戏", "pause_retry": "重玩本关", "pause_select": "返回选关",
		"pause_main": "返回主菜单", "pause_hint": "按 Esc 继续游戏",
		"result_eyebrow": "L E V E L   C L E A R", "result_title": "关卡完成", "result_time": "用时",
		"result_best": "最佳时间", "result_collect": "收集品", "result_new_best": "新纪录",
		"result_remark_all": "三枚收集品全部到手！", "result_remark_missing": "还差 %d 枚收集品，可以再挑战一次。",
		"result_next": "下一关", "result_next_fmt": "下一关：%s", "result_retry": "重玩本关",
		"result_replay": "再玩一次", "result_select": "返回选关",
		"select_eyebrow": "关卡选择", "select_title": "选择关卡", "select_subtitle": "%d 个关卡  ·  每关 3 枚收集品  ·  最佳成绩自动保存",
		"select_unlocked": "已解锁 %d / %d 关", "select_collected": "已收集 %d / %d 枚", "select_back": "返回主菜单",
		"select_cleared": "已通关", "select_available": "可挑战", "select_locked": "未解锁",
		"select_best_fmt": "最佳 %s", "select_not_cleared": "尚未通关", "select_locked_hint": "通关上一关后解锁",
		"chapter_1_title": "第一章 · 基础", "chapter_1_sub": "跑跳、弹簧与机关入门",
		"chapter_2_title": "第二章 · 进阶", "chapter_2_sub": "单向平台与综合试炼",
		"hud_level": "LEVEL", "hud_checkpoint": "检查点已激活", "error_level_load": "关卡加载失败：\n",
		"touch_left": "左", "touch_right": "右", "touch_jump": "跳",
		"level_1_1_name": "初次起跳", "level_1_1_tag": "跑跳、翻滚与第一道缺口",
		"level_1_2_name": "弹簧之上", "level_1_2_tag": "借弹簧跨越长距离与高台",
		"level_1_3_name": "红色警戒", "level_1_3_tag": "跳过危险块，在检查点喘口气",
		"level_1_4_name": "移动节拍", "level_1_4_tag": "踩准水平与垂直移动平台",
		"level_1_5_name": "脆弱之路", "level_1_5_tag": "碎裂块不能停留，只能向前",
		"level_1_6_name": "橙色终章", "level_1_6_tag": "第一章全部机关的最后考验",
		"level_2_1_name": "向上攀登", "level_2_1_tag": "踩着单向平台向上跳，再借弹簧越过缺口",
		"level_2_2_name": "交错台阶", "level_2_2_tag": "单向平台与弹簧接力，注意落点",
		"level_2_3_name": "碎裂回廊", "level_2_3_tag": "碎裂桥、移动平台与上下两条路线",
		"level_2_4_name": "升降之间", "level_2_4_tag": "先乘垂直平台登高，再换水平平台过谷",
		"level_2_5_name": "弹簧与危途", "level_2_5_tag": "两段弹簧接力，穿越危险块",
		"level_2_6_name": "橙色试炼", "level_2_6_tag": "全部机关的最后综合考验",
	},
	"en": {
		"app_label": "Rectangle platformer", "app_tagline": "Roll, jump, and reach the cyan goal.",
		"menu_start": "Start Game", "menu_help": "Controls", "menu_quit": "Quit",
		"menu_footer": "v2.0  ·  Godot 4.7.2  ·  PC / Android",
		"menu_progress": "Unlocked %d / %d  ·  Collected %d / %d",
		"menu_language": "Language",
		"help_title": "Controls", "help_operation": "Action", "help_keyboard": "Keyboard", "help_touch": "Touch",
		"help_move": "Move", "help_jump": "Jump", "help_pause": "Pause", "help_restart": "Restart", "help_confirm": "Confirm",
		"help_move_key": "A / D or ← / →", "help_jump_key": "Space / W / ↑ (hold for higher jump)",
		"help_pause_key": "Esc or the top-right pause button", "help_restart_key": "R or Restart in the pause menu",
		"help_confirm_key": "Enter / Space, or mouse click",
		"help_move_touch": "Bottom-left Left / Right, hold both if needed", "help_jump_touch": "Bottom-right Jump (hold for higher jump)",
		"help_pause_touch": "Top-right pause button", "help_restart_touch": "Restart in the pause menu", "help_confirm_touch": "Tap the button",
		"help_touch_label": "Touch Buttons", "help_touch_auto": "Auto", "help_touch_on": "On", "help_touch_off": "Off",
		"help_touch_auto_show": "Auto · touch buttons are shown", "help_touch_auto_hide": "Auto · touch buttons are hidden",
		"help_touch_on_desc": "On · always show touch buttons in levels", "help_touch_off_desc": "Off · always use keyboard / mouse",
		"help_note": "The orange square rolls once on every active jump. Red blocks hurt, yellow squares are collectibles, and the cyan door is the goal. Springs, moving platforms, crumbling blocks, and one-way platforms appear stage by stage.",
		"help_close": "Got it", "help_gamepad": "Gamepad: left stick / D-pad to move, A / Cross to jump, Start to pause.", "rebind_open": "Key Bindings", "rebind_title": "Key Bindings", "rebind_move_left": "Move Left", "rebind_move_right": "Move Right", "rebind_jump": "Jump", "rebind_restart": "Restart Level", "rebind_pause": "Pause", "rebind_wait": "Press a key...", "rebind_reset": "Reset", "rebind_back": "Back",
		"device_label": "Device: %s", "device_windows": "Desktop (%s)", "device_android": "Android device",
		"device_ios": "iOS device", "device_mobile": "Mobile device",
		"pause_tooltip": "Pause (Esc)", "pause_eyebrow": "P A U S E D", "pause_title": "Paused",
		"pause_resume": "Resume", "pause_retry": "Retry Level", "pause_select": "Level Select",
		"pause_main": "Main Menu", "pause_hint": "Press Esc to resume",
		"result_eyebrow": "L E V E L   C L E A R", "result_title": "Level Clear", "result_time": "Time",
		"result_best": "Best Time", "result_collect": "Collectibles", "result_new_best": "New Record",
		"result_remark_all": "All three collectibles found!", "result_remark_missing": "%d collectible(s) still missing. Try again!",
		"result_next": "Next Level", "result_next_fmt": "Next: %s", "result_retry": "Retry Level",
		"result_replay": "Play Again", "result_select": "Level Select",
		"select_eyebrow": "LEVEL SELECT", "select_title": "Select Level", "select_subtitle": "%d levels  ·  3 collectibles each  ·  best results saved automatically",
		"select_unlocked": "Unlocked %d / %d", "select_collected": "Collected %d / %d", "select_back": "Main Menu",
		"select_cleared": "Cleared", "select_available": "Available", "select_locked": "Locked",
		"select_best_fmt": "Best %s", "select_not_cleared": "Not cleared", "select_locked_hint": "Clear the previous level",
		"chapter_1_title": "Chapter 1 · Basics", "chapter_1_sub": "Running, springs, and basic mechanics",
		"chapter_2_title": "Chapter 2 · Advanced", "chapter_2_sub": "One-way platforms and combined trials",
		"hud_level": "LEVEL", "hud_checkpoint": "Checkpoint activated", "error_level_load": "Level failed to load:\n",
		"touch_left": "◀", "touch_right": "▶", "touch_jump": "JUMP",
		"level_1_1_name": "First Jump", "level_1_1_tag": "Run, roll, and clear the first gap",
		"level_1_2_name": "Over the Spring", "level_1_2_tag": "Use springs for long jumps and high ledges",
		"level_1_3_name": "Red Alert", "level_1_3_tag": "Jump over hazards and reach a checkpoint",
		"level_1_4_name": "Moving Beat", "level_1_4_tag": "Time horizontal and vertical moving platforms",
		"level_1_5_name": "Fragile Path", "level_1_5_tag": "Crumbling blocks: keep moving forward",
		"level_1_6_name": "Orange Finale", "level_1_6_tag": "A final test of chapter one mechanics",
		"level_2_1_name": "Climb Up", "level_2_1_tag": "Climb one-way platforms, then spring across the gap",
		"level_2_2_name": "Staggered Steps", "level_2_2_tag": "Springs and one-way platforms in a relay",
		"level_2_3_name": "Crumbled Corridor", "level_2_3_tag": "Crumbling bridge, moving platform, two routes",
		"level_2_4_name": "Between Lifts", "level_2_4_tag": "Ride up vertically, then cross the valley horizontally",
		"level_2_5_name": "Springs and Danger", "level_2_5_tag": "Two spring relays through hazard blocks",
		"level_2_6_name": "Orange Trial", "level_2_6_tag": "The final trial combining every mechanic",
	},
	"ja": {
		"app_label": "矩形アクション", "app_tagline": "転がって跳んで、青いゴールへ。",
		"menu_start": "ゲーム開始", "menu_help": "操作説明", "menu_quit": "終了",
		"menu_footer": "v2.0  ·  Godot 4.7.2  ·  PC / Android",
		"menu_progress": "解放 %d / %d  ·  收集 %d / %d",
		"menu_language": "言語",
		"help_title": "操作説明", "help_operation": "操作", "help_keyboard": "キーボード", "help_touch": "タッチ",
		"help_move": "移動", "help_jump": "ジャンプ", "help_pause": "ポーズ", "help_restart": "やり直し", "help_confirm": "決定",
		"help_move_key": "A / D または ← / →", "help_jump_key": "Space / W / ↑（長押しで高く跳ぶ）",
		"help_pause_key": "Esc または右上のポーズボタン", "help_restart_key": "R またはポーズメニューの「やり直し」",
		"help_confirm_key": "Enter / Space、またはクリック",
		"help_move_touch": "左下の「左」「右」ボタン（同時押し可能）", "help_jump_touch": "右下の「跳」ボタン（長押しで高く）",
		"help_pause_touch": "右上のポーズボタン", "help_restart_touch": "ポーズメニューの「やり直し」", "help_confirm_touch": "ボタンをタップ",
		"help_touch_label": "タッチボタン", "help_touch_auto": "自動", "help_touch_on": "オン", "help_touch_off": "オフ",
		"help_touch_auto_show": "自動 · タッチボタンを表示", "help_touch_auto_hide": "自動 · タッチボタンを非表示",
		"help_touch_on_desc": "オン · ステージ内で常に表示", "help_touch_off_desc": "オフ · キーボード / マウスのみ",
		"help_note": "オレンジの四角はジャンプごとに一周回転します。赤は危険、黄色は收集品、青い扉はゴールです。バネ、動く床、崩れる床、一方通行床が順に登場します。",
		"help_close": "わかった", "help_gamepad": "ゲームパッド：左スティック / 十字キーで移動、A / Crossでジャンプ、Startでポーズ。", "rebind_open": "キー設定", "rebind_title": "キー設定", "rebind_move_left": "左に移動", "rebind_move_right": "右に移動", "rebind_jump": "ジャンプ", "rebind_restart": "やり直し", "rebind_pause": "ポーズ", "rebind_wait": "キーを押してください…", "rebind_reset": "初期化", "rebind_back": "戻る",
		"device_label": "デバイス：%s", "device_windows": "PC（%s）", "device_android": "Android デバイス",
		"device_ios": "iOS デバイス", "device_mobile": "モバイルデバイス",
		"pause_tooltip": "ポーズ (Esc)", "pause_eyebrow": "P A U S E D", "pause_title": "ポーズ中",
		"pause_resume": "再開", "pause_retry": "ステージをやり直す", "pause_select": "ステージ選択",
		"pause_main": "メインメニュー", "pause_hint": "Esc で再開",
		"result_eyebrow": "L E V E L   C L E A R", "result_title": "ステージクリア", "result_time": "タイム",
		"result_best": "ベストタイム", "result_collect": "收集品", "result_new_best": "新記録",
		"result_remark_all": "3つすべて收集しました！", "result_remark_missing": "あと %d 個足りません。もう一度！",
		"result_next": "次のステージ", "result_next_fmt": "次：%s", "result_retry": "やり直す",
		"result_replay": "もう一度遊ぶ", "result_select": "ステージ選択",
		"select_eyebrow": "ステージ選択", "select_title": "ステージを選ぶ", "select_subtitle": "%d ステージ  ·  各 3 個  ·  ベスト記録は自動保存",
		"select_unlocked": "解放 %d / %d", "select_collected": "收集 %d / %d", "select_back": "メインメニュー",
		"select_cleared": "クリア済み", "select_available": "挑戦可能", "select_locked": "未解放",
		"select_best_fmt": "ベスト %s", "select_not_cleared": "未クリア", "select_locked_hint": "前のステージをクリア",
		"chapter_1_title": "第1章 · 基礎", "chapter_1_sub": "走る、跳ぶ、バネと仕掛け",
		"chapter_2_title": "第2章 · 応用", "chapter_2_sub": "一方通行床と総合試練",
		"hud_level": "LEVEL", "hud_checkpoint": "チェックポイント有効", "error_level_load": "ステージ読み込み失敗：\n",
		"touch_left": "←", "touch_right": "→", "touch_jump": "跳",
		"level_1_1_name": "初めての跳躍", "level_1_1_tag": "走って転がり、最初の穴を越える",
		"level_1_2_name": "バネの上へ", "level_1_2_tag": "バネで長距離と高台へ",
		"level_1_3_name": "赤色警戒", "level_1_3_tag": "危険ブロックを跳び、チェックポイントへ",
		"level_1_4_name": "移動のリズム", "level_1_4_tag": "横と縦の動く床を踏みこなす",
		"level_1_5_name": "脆い道", "level_1_5_tag": "崩れる床では止まらない",
		"level_1_6_name": "オレンジの終章", "level_1_6_tag": "第1章の仕掛けを総復習",
		"level_2_1_name": "上へ登る", "level_2_1_tag": "一方通行床を登り、バネで谷を越える",
		"level_2_2_name": "ずらりとした段", "level_2_2_tag": "一方通行床とバネのリレー",
		"level_2_3_name": "崩壊回廊", "level_2_3_tag": "崩れる橋、動く床、上下のルート",
		"level_2_4_name": "昇降の間", "level_2_4_tag": "縦のリフトで登り、横のリフトで谷へ",
		"level_2_5_name": "バネと危途", "level_2_5_tag": "二段バネで危険ブロックを越える",
		"level_2_6_name": "オレンジ試練", "level_2_6_tag": "全仕掛けの最終試練",
	},
	"ko": {
		"app_label": "사각형 플랫폼", "app_tagline": "굴리고 점프해서 청록색 결승점으로!",
		"menu_start": "게임 시작", "menu_help": "조작 설명", "menu_quit": "종료",
		"menu_footer": "v2.0  ·  Godot 4.7.2  ·  PC / Android",
		"menu_progress": "잠금 해제 %d / %d  ·  수집 %d / %d",
		"menu_language": "언어",
		"help_title": "조작 설명", "help_operation": "동작", "help_keyboard": "키보드", "help_touch": "터치",
		"help_move": "이동", "help_jump": "점프", "help_pause": "일시정지", "help_restart": "다시 시작", "help_confirm": "확인",
		"help_move_key": "A / D 또는 ← / →", "help_jump_key": "Space / W / ↑ (길게 누르면 더 높게)",
		"help_pause_key": "Esc 또는 오른쪽 위 일시정지 버튼", "help_restart_key": "R 또는 일시정지 메뉴의 다시 시작",
		"help_confirm_key": "Enter / Space 또는 마우스 클릭",
		"help_move_touch": "왼쪽 아래 「왼쪽」「오른쪽」 버튼 (동시 누름 가능)", "help_jump_touch": "오른쪽 아래 「점프」 버튼 (길게 누르면 더 높게)",
		"help_pause_touch": "오른쪽 위 일시정지 버튼", "help_restart_touch": "일시정지 메뉴의 다시 시작", "help_confirm_touch": "버튼을 누르세요",
		"help_touch_label": "터치 버튼", "help_touch_auto": "자동", "help_touch_on": "켜기", "help_touch_off": "끄기",
		"help_touch_auto_show": "자동 · 터치 버튼 표시", "help_touch_auto_hide": "자동 · 터치 버튼 숨김",
		"help_touch_on_desc": "켜기 · 스테이지에서 항상 표시", "help_touch_off_desc": "끄기 · 키보드 / 마우스만 사용",
		"help_note": "주황색 사각형은 점프할 때마다 한 바퀴 회전합니다. 빨간색은 위험, 노란색은 수집품, 청록색 문은 결승점입니다. 스프링, 이동 발판, 부서지는 발판, 일방 통행 발판이 차례로 등장합니다.",
		"help_close": "확인했어요", "help_gamepad": "게임패드: 왼쪽 스틱 / 십자키로 이동, A / Cross로 점프, Start로 일시정지.", "rebind_open": "키 설정", "rebind_title": "키 설정", "rebind_move_left": "왼쪽 이동", "rebind_move_right": "오른쪽 이동", "rebind_jump": "점프", "rebind_restart": "다시 시작", "rebind_pause": "일시정지", "rebind_wait": "키를 누르세요...", "rebind_reset": "기본값", "rebind_back": "뒤로",
		"device_label": "기기: %s", "device_windows": "PC (%s)", "device_android": "Android 기기",
		"device_ios": "iOS 기기", "device_mobile": "모바일 기기",
		"pause_tooltip": "일시정지 (Esc)", "pause_eyebrow": "P A U S E D", "pause_title": "일시정지",
		"pause_resume": "계속하기", "pause_retry": "스테이지 다시 시작", "pause_select": "스테이지 선택",
		"pause_main": "메인 메뉴", "pause_hint": "Esc를 눌러 계속",
		"result_eyebrow": "L E V E L   C L E A R", "result_title": "스테이지 클리어", "result_time": "시간",
		"result_best": "최고 기록", "result_collect": "수집품", "result_new_best": "신기록",
		"result_remark_all": "수집품 3개를 모두 모았어요!", "result_remark_missing": "%d개가 부족해요. 다시 도전해 보세요!",
		"result_next": "다음 스테이지", "result_next_fmt": "다음: %s", "result_retry": "다시 시작",
		"result_replay": "다시 플레이", "result_select": "스테이지 선택",
		"select_eyebrow": "스테이지 선택", "select_title": "스테이지 고르기", "select_subtitle": "%d개 스테이지  ·  각 3개 수집품  ·  최고 기록 자동 저장",
		"select_unlocked": "잠금 해제 %d / %d", "select_collected": "수집 %d / %d", "select_back": "메인 메뉴",
		"select_cleared": "클리어", "select_available": "도전 가능", "select_locked": "잠김",
		"select_best_fmt": "최고 %s", "select_not_cleared": "미클리어", "select_locked_hint": "이전 스테이지를 클리어하세요",
		"chapter_1_title": "1장 · 기초", "chapter_1_sub": "달리기, 스프링, 기본 장치",
		"chapter_2_title": "2장 · 심화", "chapter_2_sub": "일방 통행 발판과 종합 시련",
		"hud_level": "LEVEL", "hud_checkpoint": "체크포인트 활성화", "error_level_load": "스테이지 불러오기 실패:\n",
		"touch_left": "◀", "touch_right": "▶", "touch_jump": "점프",
		"level_1_1_name": "첫 점프", "level_1_1_tag": "달리고 굴러 첫 구멍을 넘기",
		"level_1_2_name": "스프링 위로", "level_1_2_tag": "스프링으로 먼 곳과 높은 곳으로",
		"level_1_3_name": "적색 경계", "level_1_3_tag": "위험 블록을 넘고 체크포인트로",
		"level_1_4_name": "이동의 리듬", "level_1_4_tag": "가로·세로 이동 발판 익히기",
		"level_1_5_name": "취약한 길", "level_1_5_tag": "부서지는 발판에서는 멈추지 마세요",
		"level_1_6_name": "오렌지 피날레", "level_1_6_tag": "1장 장치들의 총정리",
		"level_2_1_name": "위로 오르기", "level_2_1_tag": "일방 통행 발판을 오르고 스프링으로 계곡 건너기",
		"level_2_2_name": "엇갈린 계단", "level_2_2_tag": "일방 통행 발판과 스프링 릴레이",
		"level_2_3_name": "붕괴 회랑", "level_2_3_tag": "부서지는 다리, 이동 발판, 두 갈래 길",
		"level_2_4_name": "승강 사이", "level_2_4_tag": "세로 리프트로 오르고 가로 리프트로 계곡 건너기",
		"level_2_5_name": "스프링과 위험", "level_2_5_tag": "두 번의 스프링으로 위험 블록 통과",
		"level_2_6_name": "오렌지 시련", "level_2_6_tag": "모든 장치를 합친 최종 시련",
	},
}


const EXTRA := {
	"zh_CN": {
		"menu_char": "角色选择", "char_eyebrow": "角色管理", "char_title": "角色选择",
		"char_sub": "更换角色与主题色 · 造型不变，只换颜色 · 自动保存",
		"char_roster": "角色阵容", "char_preview": "当前角色", "char_custom": "自定义颜色",
		"char_preset": "推荐色", "char_hue": "色相", "char_sat": "饱和度", "char_val": "明度",
		"char_reset": "恢复默认色", "char_using": "使用中", "char_custom_badge": "自定义",
		"char_back": "返回主菜单", "char_theme_note": "界面与关卡背景的主题色会同步变化",
		"char_footer": "所有角色共用同一套矩形块造型，只改变描边、主体与高光配色；颜色可自由自定义。",
		"char_orange_name": "橙方", "char_orange_tag": "最初的橙色方块，经典手感",
		"char_sky_name": "晴空", "char_sky_tag": "像天空一样清爽的蓝色",
		"char_cherry_name": "樱桃", "char_cherry_tag": "热烈鲜明的樱桃红",
		"char_mint_name": "薄荷", "char_mint_tag": "清凉通透的薄荷绿",
		"char_violet_name": "藤紫", "char_violet_tag": "神秘优雅的藤萝紫",
		"char_lemon_name": "柠檬", "char_lemon_tag": "明亮跳跃的柠檬黄",
		"char_sakura_name": "樱花", "char_sakura_tag": "温柔醒目的樱花粉",
		"char_graphite_name": "石墨", "char_graphite_tag": "沉稳冷静的石墨灰蓝",
		"level_count_fmt": "%d 个关卡",
	},
	"en": {
		"menu_char": "Characters", "char_eyebrow": "CHARACTER HUB", "char_title": "Characters",
		"char_sub": "Switch heroes and theme colors · same shape, new colors · auto-saved",
		"char_roster": "Roster", "char_preview": "Current Hero", "char_custom": "Custom Color",
		"char_preset": "Presets", "char_hue": "Hue", "char_sat": "Saturation", "char_val": "Brightness",
		"char_reset": "Reset Color", "char_using": "Active", "char_custom_badge": "Custom",
		"char_back": "Main Menu", "char_theme_note": "UI and level backgrounds follow this color",
		"char_footer": "Every hero shares the same rectangle design; only outline, body and highlight colors change. Customize freely.",
		"char_orange_name": "Orange", "char_orange_tag": "The original orange square",
		"char_sky_name": "Sky", "char_sky_tag": "Fresh blue like a clear sky",
		"char_cherry_name": "Cherry", "char_cherry_tag": "Bold and vivid cherry red",
		"char_mint_name": "Mint", "char_mint_tag": "Cool and breezy mint green",
		"char_violet_name": "Violet", "char_violet_tag": "Elegant wisteria violet",
		"char_lemon_name": "Lemon", "char_lemon_tag": "Bright and bouncy lemon yellow",
		"char_sakura_name": "Sakura", "char_sakura_tag": "Soft yet striking sakura pink",
		"char_graphite_name": "Graphite", "char_graphite_tag": "Calm graphite blue-grey",
		"level_count_fmt": "%d levels",
	},
	"ja": {
		"menu_char": "キャラ選択", "char_eyebrow": "キャラクター管理", "char_title": "キャラ選択",
		"char_sub": "キャラとテーマ色を変更 · 形はそのまま色だけ · 自動保存",
		"char_roster": "キャラ一覧", "char_preview": "選択中のキャラ", "char_custom": "カスタムカラー",
		"char_preset": "おすすめ色", "char_hue": "色相", "char_sat": "彩度", "char_val": "明度",
		"char_reset": "初期色に戻す", "char_using": "使用中", "char_custom_badge": "カスタム",
		"char_back": "メインメニュー", "char_theme_note": "UI とステージ背景のテーマ色も連動します",
		"char_footer": "全キャラ共通の矩形デザインで、縁・本体・ハイライトの色だけが変わります。自由にカスタマイズ可能。",
		"char_orange_name": "オレンジ", "char_orange_tag": "最初のオレンジの四角",
		"char_sky_name": "スカイ", "char_sky_tag": "澄み渡る空の青",
		"char_cherry_name": "チェリー", "char_cherry_tag": "鮮やかなチェリーレッド",
		"char_mint_name": "ミント", "char_mint_tag": "涼しげなミントグリーン",
		"char_violet_name": "バイオレット", "char_violet_tag": "気品ある藤色",
		"char_lemon_name": "レモン", "char_lemon_tag": "明るく元気なレモンイエロー",
		"char_sakura_name": "サクラ", "char_sakura_tag": "やさしく目を引く桜色",
		"char_graphite_name": "グラファイト", "char_graphite_tag": "落ち着いたグラファイトブルー",
		"level_count_fmt": "%d ステージ",
	},
	"ko": {
		"menu_char": "캐릭터 선택", "char_eyebrow": "캐릭터 관리", "char_title": "캐릭터 선택",
		"char_sub": "캐릭터와 테마 색 변경 · 모양은 그대로, 색만 변경 · 자동 저장",
		"char_roster": "캐릭터 목록", "char_preview": "현재 캐릭터", "char_custom": "사용자 지정 색",
		"char_preset": "추천 색", "char_hue": "색상", "char_sat": "채도", "char_val": "명도",
		"char_reset": "기본 색으로", "char_using": "사용 중", "char_custom_badge": "사용자 지정",
		"char_back": "메인 메뉴", "char_theme_note": "UI와 스테이지 배경 테마 색도 함께 바뀝니다",
		"char_footer": "모든 캐릭터는 같은 사각형 디자인을 쓰며 테두리·본체·하이라이트 색만 바뀝니다. 자유롭게 꾸며 보세요.",
		"char_orange_name": "오렌지", "char_orange_tag": "처음의 오렌지 사각형",
		"char_sky_name": "스카이", "char_sky_tag": "맑은 하늘 같은 파랑",
		"char_cherry_name": "체리", "char_cherry_tag": "선명한 체리 레드",
		"char_mint_name": "민트", "char_mint_tag": "시원한 민트 그린",
		"char_violet_name": "바이올렛", "char_violet_tag": "우아한 등나무 보라",
		"char_lemon_name": "레몬", "char_lemon_tag": "밝고 경쾌한 레몬 옐로",
		"char_sakura_name": "사쿠라", "char_sakura_tag": "부드럽게 눈에 띄는 벚꽃 핑크",
		"char_graphite_name": "그래파이트", "char_graphite_tag": "차분한 그래파이트 블루그레이",
		"level_count_fmt": "%d개 스테이지",
	},
}

const ROMAN := ["", "I", "II", "III", "IV", "V"]


const V2_TEXT := {
	"zh_CN": {
		"menu_continue": "继续游戏", "menu_daily": "每日一关", "menu_journal": "寄语册",
		"menu_progress": "已通关 %d / %d  ·  星级 ★ %d / %d  ·  最高连胜 %d",
		"daily_tag": "每日一关", "daily_today": "今日挑战", "daily_best": "今日最佳 %s",
		"daily_first": "今天还没有记录，来跑第一趟", "daily_days": "连续打卡 %d 天",
		"journal_title": "寄语册", "journal_eyebrow": "六十步的回声",
		"journal_sub": "每通一关，收下一句话；集齐六章，读完整个故事。",
		"journal_locked": "？？？", "journal_note_locked": "通关本章全部 10 关后解锁章节尾语",
		"journal_back": "返回主菜单", "journal_progress": "已收集 %d / %d 句寄语",
		"result_whisper": "本关寄语", "result_chapter_note": "章节尾语",
		"result_stars": "评价", "result_streak": "无伤连胜 ×%d",
		"result_par": "三星目标：%s 内 · 全收集 · 无死亡",
		"select_stars": "星", "chapter_complete": "本章已通关",
		"hud_streak": "连胜", "daily_result": "每日一关完成",
	},
	"en": {
		"menu_continue": "Continue", "menu_daily": "Daily Trial", "menu_journal": "Whisper Journal",
		"menu_progress": "Cleared %d / %d  ·  Stars ★ %d / %d  ·  Best streak %d",
		"daily_tag": "Daily Trial", "daily_today": "Today's Challenge", "daily_best": "Today's best %s",
		"daily_first": "No record yet today — make the first run", "daily_days": "%d-day streak",
		"journal_title": "Whisper Journal", "journal_eyebrow": "Echoes of sixty steps",
		"journal_sub": "Clear a level, keep a line. Finish all six chapters to read the whole story.",
		"journal_locked": "???", "journal_note_locked": "Clear all 10 levels in this chapter to unlock its closing note",
		"journal_back": "Main Menu", "journal_progress": "%d / %d whispers collected",
		"result_whisper": "Whisper", "result_chapter_note": "Chapter Closing",
		"result_stars": "Rating", "result_streak": "No-death streak ×%d",
		"result_par": "3 stars: under %s · all orbs · no deaths",
		"select_stars": "Stars", "chapter_complete": "Chapter cleared",
		"hud_streak": "Streak", "daily_result": "Daily Trial Cleared",
	},
	"ja": {
		"menu_continue": "つづきから", "menu_daily": "デイリー挑戦", "menu_journal": "言葉の手帳",
		"menu_progress": "クリア %d / %d  ·  星 ★ %d / %d  ·  最高連勝 %d",
		"daily_tag": "デイリー", "daily_today": "今日の挑戦", "daily_best": "今日の最速 %s",
		"daily_first": "今日はまだ記録がない。最初の走りを", "daily_days": "連続 %d 日",
		"journal_title": "言葉の手帳", "journal_eyebrow": "六十歩のこだま",
		"journal_sub": "一関クリアするたびに一言。六章を揃えると物語が完結する。",
		"journal_locked": "？？？", "journal_note_locked": "この章の10関をすべてクリアすると末尾の言葉が開く",
		"journal_back": "メインメニュー", "journal_progress": "%d / %d 句を回収",
		"result_whisper": "この関の言葉", "result_chapter_note": "章の結び",
		"result_stars": "評価", "result_streak": "ノーミス連勝 ×%d",
		"result_par": "三星の条件：%s 以内・全収集・ノーミス",
		"select_stars": "星", "chapter_complete": "章クリア",
		"hud_streak": "連勝", "daily_result": "デイリー達成",
	},
	"ko": {
		"menu_continue": "이어서 하기", "menu_daily": "오늘의 도전", "menu_journal": "메모장",
		"menu_progress": "클리어 %d / %d  ·  별 ★ %d / %d  ·  최고 연승 %d",
		"daily_tag": "오늘의 도전", "daily_today": "오늘의 과제", "daily_best": "오늘 최고 %s",
		"daily_first": "오늘 아직 기록이 없다. 첫 주행을 시작해라", "daily_days": "%d일 연속",
		"journal_title": "메모장", "journal_eyebrow": "예순 걸음의 메아리",
		"journal_sub": "한 관을 깰 때마다 한 문장을 모은다. 여섯 장을 모으면 이야기가 완성된다.",
		"journal_locked": "???", "journal_note_locked": "이 장의 10관을 모두 클리어하면 끝맺음 문장이 열린다",
		"journal_back": "메인 메뉴", "journal_progress": "%d / %d 문장 수집",
		"result_whisper": "이 관의 한마디", "result_chapter_note": "장의 끝맺음",
		"result_stars": "평가", "result_streak": "무사망 연승 ×%d",
		"result_par": "별 3개: %s 이내 · 전부 수집 · 노 데스",
		"select_stars": "별", "chapter_complete": "장 클리어",
		"hud_streak": "연승", "daily_result": "오늘의 도전 완료",
	},
}

func _ready() -> void:
	locale = GameManager.language


func t(key: String) -> String:
	var v2table: Dictionary = V2_TEXT.get(locale, V2_TEXT["zh_CN"])
	if v2table.has(key):
		return str(v2table[key])
	var extra: Dictionary = EXTRA.get(locale, EXTRA["zh_CN"])
	if extra.has(key):
		return str(extra[key])
	var table: Dictionary = _strings.get(locale, _strings["zh_CN"])
	return str(table.get(key, _strings["zh_CN"].get(key, key)))


func has_language(code: String) -> bool:
	for lang in LANGUAGES:
		if str(lang["code"]) == code:
			return true
	return false


func language_name(code: String) -> String:
	for lang in LANGUAGES:
		if str(lang["code"]) == code:
			return str(lang["name"])
	return code


func _level_table() -> Dictionary:
	if locale == "en":
		return LevelText.EN
	if locale == "ja":
		return LevelText.JA
	if locale == "ko":
		return LevelText.KO
	return {}


func chapter_title(index: int) -> String:
	if index < 0 or index >= Catalog.CHAPTERS.size():
		return ""
	if locale == "zh_CN":
		return str(Catalog.CHAPTERS[index]["title"])
	return str(_level_table()["chapters"][index][0])


func chapter_subtitle(index: int) -> String:
	if index < 0 or index >= Catalog.CHAPTERS.size():
		return ""
	if locale == "zh_CN":
		return str(Catalog.CHAPTERS[index]["subtitle"])
	return str(_level_table()["chapters"][index][1])


func level_entry(index: int) -> Array:
	var table: Dictionary = _level_table()
	if table.is_empty():
		return ["", ""]
	var levels: Array = table.get("levels", [])
	if index < 0 or index >= levels.size():
		return ["", ""]
	return levels[index]


func level_name(index: int) -> String:
	if index < 0 or index >= Catalog.LEVELS.size():
		return ""
	if locale == "zh_CN":
		return str(Catalog.LEVELS[index]["name"])
	return str(level_entry(index)[0])


func level_tagline(index: int) -> String:
	if index < 0 or index >= Catalog.LEVELS.size():
		return ""
	if locale == "zh_CN":
		return str(Catalog.LEVELS[index]["tagline"])
	return str(level_entry(index)[1])


func level_whisper(index: int) -> String:
	if index < 0 or index >= Catalog.LEVELS.size():
		return ""
	if locale == "zh_CN":
		return str(Catalog.LEVELS[index]["whisper"])
	var entry: Array = level_entry(index)
	return str(entry[2]) if entry.size() > 2 else ""


func chapter_note(index: int) -> String:
	if index < 0 or index >= Catalog.CHAPTERS.size():
		return ""
	if locale == "zh_CN":
		return str(Catalog.CHAPTERS[index]["note"])
	var notes: Array = _level_table().get("notes", [])
	if index < notes.size():
		return str(notes[index])
	return ""
