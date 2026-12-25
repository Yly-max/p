# 橙方跃动 · Orange Roll

操控会翻滚跳跃的方块主角，在 **10 大章节、200 个互不重复的矩形几何关卡** 中跑跳、收集并抵达青色终点；可随时更换角色并自由自定义主题色。

- 引擎：Godot 4.7.2 stable（GDScript，GL Compatibility）
- 平台：Windows 与 Android 双端适配，自动识别设备；Web 版可直接静态托管
- 分辨率：1280×720，40px 网格；Android 传感器横屏
- 内容：**200 个独立设计关卡、600 枚收集品、15 类机关**；**8 位预设角色 + 自由配色**
- 语言：简体中文 / English / 日本語 / 한국어，主菜单右上角切换
- 美术：零外部图片，主角、机关、地形、背景、角色界面全部由矩形绘制/拼成

![主菜单](screenshots/01_main_menu.png)
![角色选择](screenshots/01c_character_orange.png)

## 下载与发行

仓库：<https://github.com/Yly-max/p>　·　发行版：<https://github.com/Yly-max/p/releases>

| 平台 | 直接下载（v1.3.0） |
| --- | --- |
| Windows 免安装版 | [OrangeRoll.exe](https://github.com/Yly-max/p/releases/download/v1.3.0/OrangeRoll.exe) |
| Android 安装包 | [OrangeRoll.apk](https://github.com/Yly-max/p/releases/download/v1.3.0/OrangeRoll.apk) |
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

## 关卡设计：200 关不重复

- **前 12 关保留原版设计**：1-1 初次起跳、1-2 弹簧之上、1-4 移动节拍、2-1 向上攀登、2-4 升降之间为原版关卡原文恢复；其余 7 关按原目录的玩法、名称与视觉风格复原。
- **后 188 关逐关独立设计**：`tools/v2/` 提供 48 个横版玩法构件 + 6 类立体塔构造器，每一关由独立命名的构件序列与参数手写编排；生成器执行结构校验、物理可达性求解（终点 + 3 枚收集品 + 全部开关可达）与 200 关两两机关布局相似度去重（最大重合度 0.737，网格尺寸 71 种，绝无模板复用）。
- 每关 3 枚收集品，由求解器放在可达路径上；自动存档最佳时间与最高收集数；通关解锁下一关。

## 十章内容

| 章节 | 玩法主题 | 核心机关 / 玩法 |
| --- | --- | --- |
| 第一章 · 启程草原 | 跑跳、缺口、台阶与浮岛 | 原版 1-1 ~ 1-6 + 三连浅坑、错落群岛、长空拱桥、浮空阶梯等 |
| 第二章 · 弹力天空 | 弹簧高台、渡河、单向平台 | 原版 2-1 ~ 2-6 + 连弹过河、云上渡河、三连弹珠、斜轨与弹簧等 |
| 第三章 · 荆棘锯廊 | 尖刺与齿轮锯齿 | 静态锯齿、锯齿深坑、横向/垂直巡逻刃轮、锯轮云梯等 |
| 第四章 · 碎裂寒冰 | 碎裂桥与冰面惯性 | 碎裂桥、碎裂阶梯、陷阱地板、冰面滑行、冰锯滑道等 |
| 第五章 · 浮空轨道 | 移动平台与升降 | 高架轨道、低渡船、垂直升降、斜行平台、双轨接力、双竖井等 |
| 第六章 · 云端阶梯 | 单向平台与立体攀登 | 之字云梯、云端浮桥、螺旋塔、弹珠塔、双井回廊等 |
| 第七章 · 跃迁迷宫 | 成对传送门 | 传送越坑、上层密室、折返跃迁、三重跃迁、传送阶梯塔等 |
| 第八章 · 机关工坊 | 开关与闸门解谜 | 压力开关、双闸联动、门后传送、锯齿密室、闸门通天塔等 |
| 第九章 · 极速试炼 | 高密度连跑 | 疾风缺口、巡逻节拍、瞬移冲刺、全机关疾走、极速锯塔等 |
| 第十章 · 终焉圣殿 | 全机关综合 | 圣殿长征、三重开关谜、通天塔 I/II、终焉传送塔、终焉之巅等 |

![选关](screenshots/03_level_select.png)
![第三章选关](screenshots/03_level_select_ch3.png)
![第十章选关](screenshots/03_level_select_ch10.png)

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

![齿轮锯齿关](screenshots/level_053_saw.png)
![传送门关](screenshots/level_133_portal.png)
![开关闸门关](screenshots/level_153_switch.png)
![冰面关](screenshots/level_073_ice.png)

## 角色管理与主题色

主菜单 →「角色选择」进入独立界面（`scenes/CharacterSelect.tscn` + `scripts/ui/CharacterSelect.gd`）：

- **8 位预设角色**：橙方（默认）、晴空、樱桃、薄荷、藤紫、柠檬、樱花、石墨。所有角色共用同一套 5 矩形造型（描边 / 主体 / 高光 / 双眼），只改变配色。
- **自由自定义颜色**：16 个推荐色一键套用，或拖动「色相 / 饱和度 / 明度」三条渐变滑杆实时预览；「恢复默认色」可清除自定义。
- **主题色联动**：主角颜色即主题色——主菜单与选关背景、按钮与强调色、角色界面、关卡天空与矩形剪影、主角粒子与翻滚残影全部同步变化（`scripts/data/ThemePalette.gd` 由主体色推导整套调色板）；主角为蓝色时界面与关卡背景即为蓝色系。
- 选择结果与自定义颜色写入存档；每个角色可单独保存自己的自定义颜色。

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
├─ data/levels/level_001.txt … level_200.txt
├─ scenes/                  # MainMenu / LevelSelect / CharacterSelect / Player / LevelRoot / 机关 / UI / 触屏层
├─ scripts/
│  ├─ autoload/             # GameManager（进度+角色存档）/ AudioManager / I18n / SceneTransition
│  ├─ data/                 # CharacterCatalog / ThemePalette
│  ├─ player/ level/ objects/ ui/
├─ tools/v2/                # 200 关生成器：canvas / segments / vertical / place / reach / levels / export + originals/
├─ tests/                   # TestRunner / Playtest / FlowTest / Capture / level_solver.py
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

- `level_solver.py` / `tools/v2/reach.py`：离线物理求解器，200/200 通过结构校验、终点与 3 枚收集品可达、全部开关可达。
- `TestRunner`：200 关解析与实例化、输入映射、跳跃手感、角色与主题色、四语言、新机关实例化与 200 关唯一性校验。
- `FlowTest`：主菜单 → 角色选择 → 选关 → 关卡 → 暂停/重开 → 结算 → 下一关 → 存档读写。
- `Playtest`：真实物理输入验证弹簧、危险块、齿轮锯、传送门、开关闸门、冰面、移动平台载人、单向平台、碎裂桥与检查点。

重新生成 200 关与目录：`python tools/v2/export.py`。  
截图重生成：`"$GODOT" --fixed-fps 60 --resolution 1280x720 --path "D:/Godot/p" res://tests/Capture.tscn`。

## 导出

三个平台均使用 **Godot 4.7.2 官方导出模板** 导出到 `build/`（预设 `include_filter` 含 `data/levels/*.txt`，`exclude_filter` 排除 `tools/`、`tests/` 等开发文件）：

```bash
"$GODOT" --headless --path "D:/Godot/p" --export-release "Windows Desktop" "D:/Godot/p/build/OrangeRoll.exe"
"$GODOT" --headless --path "D:/Godot/p" --export-debug "Android" "D:/Godot/p/build/OrangeRoll.apk"
"$GODOT" --headless --path "D:/Godot/p" --export-release "Web" "D:/Godot/p/build/Web/index.html"
```

- Windows：`build/OrangeRoll.exe`，单文件，双击即可运行。
- Android：`build/OrangeRoll.apk`，`com.workbuddy.orangeroll` v1.3.0（versionCode 3），调试签名，arm64-v8a，minSdk 24 / targetSdk 36。
- Web：`build/Web/`（`index.html` + `.wasm` + `.pck` 等）。

## 已知边界

- APK 使用调试签名；上架商店需在导出预设配置自有 release keystore。
- 关卡可达性由物理求解器逐关校验，极限手感建议实机体验微调。
- 无头模式下无法合成真实屏幕触摸，触控按钮的绑定与视觉反馈由自动检查覆盖，多指手感建议实机确认。
