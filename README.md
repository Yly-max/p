# 橙方跃动 · Orange Roll

操控会翻滚跳跃的方块主角，在 **6 个章节、60 个逐关手工设计的矩形几何关卡** 中跑跳、收集并抵达青色终点。每一关都很短，都有明确的「一关一题」和一句通关寄语；配合星级、无伤连胜、寄语册、每日一关与每日签到奖励，让每一步都有继续走下去的理由。

- 引擎：Godot 4.7.2 stable（GDScript，GL Compatibility）
- 平台：Windows 与 Android 双端适配；Web 版可直接静态托管
- 分辨率：1280×720，40px 网格；Android 传感器横屏
- 内容：**60 个独立关卡、180 枚收集品、60 句通关寄语、6 段章节尾语、15 类机关**；**8 位预设角色 + 4 款签到限定配色 + 自由配色**
- 语言：简体中文 / English / 日本語 / 한국어（含寄语与章节尾语）
- 美术：零外部图片，主角、机关、地形、背景、界面全部由矩形绘制/拼成

![主菜单](screenshots/menu_v30_01_cn.png)
![角色选择](screenshots/01c_character_orange.png)

## 下载与发行

仓库：<https://github.com/Yly-max/p>　·　发行版：<https://github.com/Yly-max/p/releases>

| 平台 | 直接下载（v3.0.0） |
| --- | --- |
| Windows 免安装版 | [OrangeRoll.exe](https://github.com/Yly-max/p/releases/download/v3.0.0/OrangeRoll.exe) |
| Android 安装包 | [OrangeRoll.apk](https://github.com/Yly-max/p/releases/download/v3.0.0/OrangeRoll.apk) |
| Web 网页版压缩包 | [OrangeRoll-Web.zip](https://github.com/Yly-max/p/releases/download/v3.0.0/OrangeRoll-Web.zip) |
| 源码（Git） | `git clone https://github.com/Yly-max/p.git` |

构建产物不纳入 Git 仓库，统一以 GitHub Release 附件形式发行；`build/Web/` 可从源码按下方导出命令重新生成。

## 运行

用 Godot 4.7.2 打开 `D:/Godot/p`，按 `F5` 运行；或直接使用命令行：

```bash
"D:/Godot/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64.exe" --path "D:/Godot/p"
```

Windows 免安装版：双击 `build/OrangeRoll.exe`（单文件导出，内嵌 PCK）。  
Android：安装 `build/OrangeRoll.apk`（Android 7.0+，arm64-v8a，调试签名）。  
Web：把 `build/Web/` 里的全部文件上传到任意静态托管平台，以 `index.html` 为入口。

存档与设置保存在 `user://save.cfg`。

## 为什么值得继续玩下去

这不是「把障碍排成一长条」的关卡合集，而是一段有节奏、有回声的 60 步旅程：

1. **一关一题，短而精**：每关 34–42 格宽、30–90 秒可通关，起承转合清晰；收集品放在跳跃弧线与安全落点上，负责引导路线，而不是硬塞在角落。第一章完全不放致命机关，先把手感与信任建立起来。
2. **通关寄语（60 句独立文案）**：每通一关，结算面板用 Tween 逐颗点亮星级，再淡入属于这一关的一句话；每章第 10 关全通后额外解锁一段「章节尾语」，六章连起来是一条完整的暗线。
3. **寄语册**：主菜单可随时回看已收集的寄语，未解锁显示 `？？？`，形成叙事收集动力。
4. **三星评价**：★1 通关 · ★2 收齐 3 枚收集品 · ★3 无死亡且不超过本关 par 时间；选关卡片显示星级，主菜单显示总星数（满分 180），给重玩一个明确目标。
5. **无伤连胜**：连续无死亡通关累加连胜，HUD 实时显示并带缩放反馈；死亡清零，存档记录最高连胜。
6. **每日一关**：按系统日期确定性抽取一关并可能水平镜像（物理完全对称，保证可解），每天一份固定挑战，记录今日最佳与连续打卡天数。
7. **继续游戏**：主菜单首按钮直接显示下一关编号与名称，一键回到上次进度。
8. **Godot 原生能力**：Tween 动效、程序化合成音效与 BGM（`AudioManager` 随章节切换舒缓/主旋律）、相机震屏、矩形粒子、ConfigFile 存档、Time 日期系统、InputMap 键盘/手柄/触屏重绑定、动态主题色。
9. **每日签到（v2.1 新增）**：累计签到天数永不清零；断签不丢累计奖励，可使用里程碑赠送的「补签卡」补最近 3 天漏签。每天签到可得一句「今日赠语」，累计 1 / 3 / 7 / 14 / 21 / 30 天解锁 6 枚限定徽章、补签卡与 4 款限定角色配色（琥珀铜 / 极光碧 / 星云洋红 / 星轨青柠），所有奖励写入 `user://save.cfg`。
10. **中途检查点与关卡打磨（v2.2–v3.0）**：在 **20 个多机关/长关卡**的安全地面设置检查点旗 `K`（自动避开尖刺、锯齿与移动平台扫掠区，全部通过真实死亡重生→静置→通关验证）。踩下开关开闸时 HUD 弹出独立闸门图标徽章，与检查点小旗徽章区分（v3.0 起为零文字白色圆角图标徽章）。
11. **「Porcelain Studio」大厂圆角界面 + 全新冷瓷皮肤（v3.0）**：右侧回归原版母题——平台地面、原地轻跳翻滚的橙色主角与三枚悬浮收集品，升级为深墨蓝圆角展示舱（玻璃高光主角、主题色柔光、软阴影、玻璃色票坞一键换色）；左侧为冷瓷白底上的大厂式排版：圆角主操作按钮（带关卡胶囊）、2×3 白色圆角功能卡、圆角胶囊进度条与两次点击的数字摘要。**所有按钮（主菜单、选关页签与卡片、暂停、帮助、改键、签到、角色、结算、触屏键）统一挂载 Lucian #002 动效令牌：悬停放大 1.032、按下缩至 0.958、松手弹性回弹**；HUD 改为白色玻璃关卡胶囊 + 圆角进度条 + 圆角收集小方 + 无文字圆角图标徽章；选关、暂停、结算、签到与角色页统一冷瓷白/墨蓝/主题色新皮肤，关卡背景按主题呈现天蓝/薄荷/薰衣草/蜜桃/落日的清爽色相。
12. **60 关全部重设计（v3.0 关卡 2.0）**：修正离线可达模型忽略 32px 主角身位的问题（2-9 两次弹簧跳此前余量为零/负、实测不可达），按「引入 → 发展 → 变化 → 收束」重写 6 章 60 关：普通跳缺口 ≤4 格、上台阶只抬 1–2 格、弹簧落点横向余量 ≥5 格并预留 2–3 格助跑、闸门加高为 4 格无法跳过；每关 3 枚收集品、20 个安全检查点（闸门关不放在需要回穿传送门踩开关的关卡），离线求解 60/60 与实机机器人逐关验证。
13. **关卡视觉丰富（v2.3 新增）**：6 个章节各有专属远景几何风貌（阶梯方框、弹力方环、锋芒锯齿线、流转冰晶菱形、折跃门框折线、归途星芒坐标）与带窗格镂空的几何建筑群、柔和天光光束；主角增加高速运动方块拖影，终点门增加雷达扩散方环与上升光点。全部为纯视觉增强，零物理改动。
14. **Lucian UX/UI 动效移植**：按 [Lucian UX/UI Prompt](https://lucianlabs.dev/uxui-prompt/) 移植并保留 `#002` 按钮弹性、`#039` 选关交错入场与卡片切换、`#372` 进度条（结算）、`#379` 生长火苗连签、`#386` 徽章解锁与翻面（签到徽章与结算星级）、`#093` 庆祝彩带、`#435` 弹簧 Toast（主菜单提示）；保留矩形几何造型与动态主题色，源码与说明均标注 MIT License。

![结算与寄语](screenshots/05_result.png)
![寄语册](screenshots/07_journal.png)

## 六章内容

| 章节 | 玩法主题 | 代表关卡 |
| --- | --- | --- |
| 第一章 · 起跳 | 跑跳、缺口、高低差与浮岛 | 第一步、三拍、浮岛、云下石阶、起跳毕业 |
| 第二章 · 弹力 | 弹簧与单向平台，空间向上延伸 | 第一次弹起、穿云、连弹、云梯、弹力毕业 |
| 第三章 · 锋芒 | 尖刺与齿轮锯齿，精确到「刚好」 | 红色警戒、锯齿初见、巡逻刃、低顶、锋芒毕业 |
| 第四章 · 流转 | 冰面、碎裂与移动平台，借势与等时机 | 薄冰、冰面急停、渡船、升降、流转毕业 |
| 第五章 · 折跃 | 传送门与开关闸门，空间与因果谜题 | 门之彼端、上层密室、开关、双闸一门、折跃毕业 |
| 第六章 · 归途 | 全机关精炼综合与收束 | 回望、双线、时差、静默、抵达 |

![选关](screenshots/level_select_v30.png)
![第三章选关](screenshots/03_level_select_ch3.png)
![终章选关](screenshots/03_level_select_ch6.png)

## 机关一览（15 类）

| 符号 / 指令 | 机关 | 说明 |
| --- | --- | --- |
| `#` | 实心地形 | 合并矩形碰撞，深灰蓝矩形块 |
| `=` | 单向平台 | 可从下方跳穿，落在上方 |
| `B` | 碎裂块 | 踩上后 0.55s 碎裂，2.5s 后恢复 |
| `I` | 冰面 | 低摩擦，起跳/减速更滑，用于惯性谜题 |
| `S` | 弹簧 | 以 -1000px/s 弹起并触发翻滚 |
| `^` | 危险块 | 静态红色尖刺 |
| `X` | 齿轮锯齿 | 8 枚矩形齿的高速旋转圆盘，可静止或沿轨道巡逻 |
| `D` / `E` | 闸门 / 压力开关 | 踩下开关永久打开本关所有闸门 |
| `P` / `G` / `K` / `C` | 出生点 / 终点 / 检查点 / 收集品 | 每关 1 个 P、1 个 G、3 枚 C |
| `platform=` | 移动平台 | 水平/垂直/斜向往返，可载人 |
| `hazard=` | 巡逻危险块 | 红块沿路径往返 |
| `saw=` | 巡逻齿轮锯 | 旋转锯沿路径往返 |
| `portal=` | 传送门 | 双向成对，彩色能量框，保留部分动量并带冷却防回弹 |

![齿轮锯齿关](screenshots/level_023_saw.png)
![冰面关](screenshots/level_033_ice.png)
![传送门关](screenshots/level_043_portal.png)
![终章](screenshots/level_060_arrival.png)

## 角色管理与主题色

主菜单 →「角色选择」：

- **8 位预设角色**：橙方（默认）、晴空、樱桃、薄荷、藤紫、柠檬、樱花、石墨。所有角色共用同一套 5 矩形造型，只改变配色。
- **4 款签到限定配色**：累计签到 3 / 14 / 21 / 30 天解锁琥珀铜、极光碧、星云洋红、星轨青柠；可在「每日签到」页一键装备，也可在「角色选择」页的限定栏切换。
- **自由自定义颜色**：16 个推荐色 + 色相/饱和度/明度渐变滑杆实时预览；可恢复默认色。
- **主题色联动**：主角颜色即主题色，主菜单、选关、角色界面、按钮强调色、关卡天空与剪影、粒子与残影全部同步变化。
- 选择与自定义颜色写入存档；每个角色可单独保存自己的自定义颜色。

## 每日签到界面

![每日签到](screenshots/08_checkin_ready.png)
![签到奖励与翻转徽章](screenshots/08c_checkin_done.png)

## 主菜单与关卡细节（v2.3）

![v2.3 主菜单](screenshots/menu_v23_01_cn.png)
![天蓝主题英文界面](screenshots/menu_v23_03_sky_en.png)
![第三章背景与方块拖影](screenshots/rich_level_ch3_saw.png)
![第五章传送门与终点](screenshots/rich_level_ch5_portal_goal.png)

![蓝色主题](screenshots/01d_character_sky.png)
![紫色主题](screenshots/01e_character_violet.png)

## 操作

| 操作 | 键盘 | 触屏 | 手柄 |
| --- | --- | --- | --- |
| 左右移动 | `A` / `D` 或 `←` / `→` | 左下「左」「右」键，可多指同时按 | 左摇杆 / 十字键 |
| 跳跃 | `Space` / `W` / `↑`（按住更高，轻点更矮） | 右下「跳」键 | A / Cross |
| 暂停 | `Esc` 或右上角暂停按钮 | 右上角暂停按钮 | Start |
| 重开本关 | `R` 或暂停菜单「重玩本关」 | 暂停菜单「重玩本关」 | X / Square |

「操作说明」中可开启/关闭/自动触屏按键，并可打开**按键设置**重绑定 5 个动作；备用方向键 / WASD 与手柄映射保留，可一键恢复默认。

## 工程结构

```text
res://
├─ project.godot / icon.svg / README.md / export_presets.cfg
├─ data/levels/level_001.txt … level_060.txt
├─ scenes/                  # MainMenu / CheckIn / LevelSelect / CharacterSelect / WhisperJournal / LevelRoot / 机关 / UI
├─ scripts/
│  ├─ autoload/             # GameManager / AudioManager / I18n / SceneTransition
│  ├─ data/                 # CharacterCatalog / ThemePalette / DailyChallenge / CheckInData
│  ├─ player/ level/ objects/ ui/
├─ tools/v3/                # 60 关手工设计套件：canvas / common / ch1..ch6 / reach / place / export
├─ tests/                   # TestRunner / Playtest / FlowTest / Capture / AutoPlayAll（实机通关机器人） / level_solver.py
├─ screenshots/             # 界面与代表关卡截图（含 .gdignore）
└─ build/                   # OrangeRoll.exe / OrangeRoll.apk / Web/
```

## 自动检查与重新生成

```bash
GODOT="D:/Godot/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
"$GODOT" --headless --fixed-fps 60 --path "D:/Godot/p" res://tests/TestRunner.tscn
"$GODOT" --headless --fixed-fps 60 --path "D:/Godot/p" res://tests/FlowTest.tscn
"$GODOT" --headless --fixed-fps 60 --path "D:/Godot/p" res://tests/Playtest.tscn
python "D:/Godot/p/tests/level_solver.py"
```

- `level_solver.py` / `tools/v3/reach.py`：离线物理求解器，60/60 通过结构校验、终点与 3 枚收集品可达。
- `TestRunner`（479 项）：60 关解析与实例化、输入映射、跳跃手感、角色与主题色、四语言、寄语/星级/连胜/每日挑战、新机关实例化、签到系统与主菜单按钮微交互/布局紧凑度/色票换色/reduced-motion 检查。
- `FlowTest`（56 项）：主菜单 → 签到页 → 寄语册 → 角色选择 → 选关 → 关卡 → 暂停/重开 → 结算寄语与星级 → 下一关 → 存档读写。
- `Playtest`（35 项）：真实物理输入验证弹簧、危险块、齿轮锯、传送门、开关闸门、冰面、移动平台载人、单向平台、碎裂桥与角色颜色。
- `AutoPlayAll`（实机自动通关机器人）：在真实 Godot 物理中用 A* 规划与闭环按键驱动主角跑完 **60/60 普通关卡 + 60/60 镜像每日关卡**（运行 `AutoPlayAll.tscn` 加 `-- --from=0 --to=60`）。
- `ProdBootstrap.tscn`（生产链路检查，257 项）：验证含检查点关卡的真实 `start_level` → 踩开关/检查点 → 死亡 → 0.45s 自动重载重生 → 检查点静置安全 → 从检查点通关与结算面板。

重新生成 60 关与目录：`python tools/v3/export.py`。  
截图重生成：`"$GODOT" --fixed-fps 60 --resolution 1280x720 --path "D:/Godot/p" res://tests/Capture.tscn`。

## 导出

```bash
"$GODOT" --headless --path "D:/Godot/p" --export-release "Windows Desktop" "D:/Godot/p/build/OrangeRoll.exe"
"$GODOT" --headless --path "D:/Godot/p" --export-debug "Android" "D:/Godot/p/build/OrangeRoll.apk"
"$GODOT" --headless --path "D:/Godot/p" --export-release "Web" "D:/Godot/p/build/Web/index.html"
```

- Windows：`build/OrangeRoll.exe`，单文件，双击即可运行。
- Android：`build/OrangeRoll.apk`，`com.workbuddy.orangeroll` v3.0.0（versionCode 10），调试签名，arm64-v8a，minSdk 24 / targetSdk 36。
- Web：`build/Web/`（`index.html` + `.wasm` + `.pck` 等）。

## 已知边界

- APK 使用调试签名；上架商店需在导出预设配置自有 release keystore。
- 关卡可达性由物理求解器逐关校验，极限手感建议实机体验微调。
- 无头模式下无法合成真实屏幕触摸，触控按钮的绑定与视觉反馈由自动检查覆盖，多指手感建议实机确认。
