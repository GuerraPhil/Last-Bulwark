# 终焉壁垒·亡潮（UrhoX 移植版）

僵尸塔防游戏《终焉壁垒·亡潮》从单文件 HTML 版（v19）完整移植到 **UrhoX 引擎（Lua 5.4 + NanoVG）**，用于在 **TapTap 制造** 中导入并发布网页版。

玩法、数值、关卡、难度、美术与 HTML 版一致：
- 12 格营房（4 种 × 3 级，同级合并）
- 5 座围墙炮塔（机枪 / 火焰 / 电弧 / 火箭，各 3 级）
- 10 夜关卡与尸山巨人，4 档难度
- 避难所升级、图鉴、成就、3 个存档位、战斗中途保存与继续
- 动态主菜单插画

## 在 TapTap 制造中使用

1. 打开 [TapTap 制造](https://maker.taptap.cn/)。
2. 在聊天窗口粘贴本仓库的 GitHub 地址，对 AI 说「复制这个项目」。
3. 复制完成后直接运行预览；确认无误后在 TapTap 制造里发布网页版。

首次进入时，游戏会在加载界面里用代码现场生成全部像素美术（与 HTML 版同一套程序化绘制），并上传为贴图，进度条走完即进入主菜单。

### 音效自动同步（内嵌进 scripts/）

TapTap 工程只会自动同步 `scripts/` 里的 Lua，`assets/` 下的资源要手动上传。为了让改音效不用再手动上传，
构建时会把 `assets/lbsounds/*.ogg` 全部编码进 `scripts/lb_sounds.lua`（约 1.2 MB，`source/audio/embed_sounds.py` 生成）。

- 游戏会比较工程里 `assets/lbsounds/*.ogg` 与内嵌版本的文件大小：**大小不同（旧版）或缺失时**从 `lb_sounds.lua` 解码新版（`scripts/pf_embed.lua`），相同时直接用工程文件。
- 解码后依次尝试两种加载方式：内存缓冲（`VectorBuffer` + `Sound:LoadOggVorbis`），或写到用户存档目录再读取。
- 日志会打印结果：`[Embed] 内嵌音效可用，方式: buffer/file`，或 `[Embed] 内嵌音效在此引擎上不可用…`（此时仍需手动上传）。
- 日志里 `[Embed] 工程里的 xxx.ogg 是旧版…改用内嵌新版` 表示该音效走了内嵌数据；不用再手动删工程里的旧 ogg。
- 字体（`assets/lbfonts/`）没有内嵌，仍需手动上传。

## 快速试玩（浏览器）

直接用浏览器打开 `html/终焉壁垒 亡潮.html` 即可，不需要联网。它和 UrhoX 版共用同一份 `source/game.js` 和同一套字体，画面、玩法一致；存档保存在浏览器本地。

## 目录结构

```
scripts/                     # UrhoX 运行的全部 Lua（入口 main.lua）
  main.lua                   # 平台层入口：NanoVG、加载流程、输入、渲染调度
  lastbulwark_game.lua       # 游戏本体（由 source/game.js 编译生成，勿手改）
  lualib_bundle.lua          # TypeScriptToLua 运行库
  jsrt.lua                   # JavaScript 语义补丁（真值、位运算、null、JSON 等）
  pf_raster.lua              # 软件光栅：Canvas2D 子集，用于程序化像素美术
  pf_fx.lua                  # 描边 / EPX 放大 / 倒角 / 剪影 / 裁边
  pf_bg.lua                  # 公路噪点、主菜单天空的逐像素填充
  pf_atlas.lua               # 画布打包成贴图页（Image → Texture2D → nvgCreateVideo）
  pf_screen.lua              # 基于 NanoVG 的 Canvas2D 风格屏幕绘制
  pf_text.lua                # 文本换行与 <b> 富文本
  pf_store.lua               # 存档：内存 + 本地文件 + TapTap 云变量同步
assets/lbfonts/              # 游戏字体（站酷庆科黄油体，按游戏用字裁剪）
assets/lbsounds/             # 背景音乐与音效（.ogg，由 source/audio/gen_audio.py 程序化生成）
html/                        # 快速试玩用的单文件 HTML（构建生成）
source/                      # 移植源码与工具（修改游戏请改这里）
  game.js                    # 游戏逻辑 + 美术生成 + 画布界面（由 HTML 版改写）
  platform.d.ts              # 平台接口声明（PF_*）
  jsplugin.js                # TSTL 插件：让无类型 JS 在 Lua 中保持 JS 语义
  prepass.js                 # 预处理：拆分多变量声明
  lua/                       # 平台层 Lua 源文件（构建时复制到 scripts/）
  font/build_font.py         # 重新裁剪字体（游戏里新增文字后需要重跑）
  audio/gen_audio.py         # 程序化合成全部音效与 3 首背景音乐（输出 ogg 给 UrhoX、mp3 给 HTML 版）
  html/                      # 快速试玩 HTML 外壳与生成脚本
  harness/                   # 本地测试：桩引擎 + cairo 渲染截图
  original-v19.html          # 原 HTML 版，便于对照
```

## 美术规范

所有像素美术遵循统一的像素细节密度标准（屏幕上 1 个美术像素 ≈ 1 个逻辑像素），详见 [source/ART_STYLE.md](source/ART_STYLE.md)。新增或修改美术前请先对照。

## 修改与重新构建

游戏逻辑在 `source/game.js` 里，构建前需要先装好 Node.js（npm 能用即可）。

```sh
cd source
sh build.sh        # 生成 UrhoX 用的 Lua、重新裁剪字体、生成快速试玩 HTML
```

只改平台层时，直接改 `source/lua/*.lua` 再运行 `build.sh` 即可，也可以直接改 `scripts/` 下对应文件。

本地测试（不需要引擎）。依赖：`pip install lupa pycairo numpy`，以及一套中文字体（Noto Sans CJK）。

```sh
python3 source/harness/run.py "$PWD/scripts" actions.json out
```

`actions.json` 示例：`[["wait_run"],["shot","menu.png"],["tapkey","mStart"],["shot","select.png"]]`

## 实现说明

- **画面**：逻辑分辨率 1170×540（19.5:9），按屏幕等比缩放居中。营房、炮塔、角色、背景都在加载时由代码逐像素生成。
- **存档**：网页版的本地文件在刷新后会丢失，所以每次写入都会延迟约 1.5 秒同步到 TapTap 云变量（`clientCloud`，旧版为 `clientScore`）。启动时优先读取云端；6 秒内云端无响应则离线进入。
- **输入**：触摸与鼠标统一换算到逻辑坐标；鼠标滚轮或手指拖动可以滚动长列表；Esc / 返回键可以暂停。
- **日志**：加载各阶段、贴图通道顺序检测、贴图上传方式都会打印到控制台，方便在 TapTap 制造里排查问题。

## 激励视频广告（预留接口）

游戏里已经留好三个看广告的位置：建造时金币不够（营房确认窗、炮塔菜单，每夜最多 3 次）；每夜结算的三选一增益可以看广告三项全拿，也可以看广告刷新选项（每次奖励最多刷新 3 次）。

接入 TapTap 广告 SDK 时只需改 `source/lua/main.lua` 里的两个函数：

- `PF_adMode()`：返回 `"sdk"`（当前返回 `"mock"`，游戏会显示 3 秒的测试占位广告）。
- `PF_showRewardedAd(place, cb)`：播放广告；看完调用 `cb(nil, true)`（也可以写 `cb(true)`），中途关闭或失败调用 `cb(nil, false)`。玩家点击后游戏会先立刻显示「广告加载中」遮罩，两帧后才调用它。遮罩上没有取消按钮，所以无论看完、失败还是玩家中途关闭，都必须调用 cb，否则游戏会一直停在加载遮罩上。
- `PF_preloadRewardedAd()`（可选）：预加载下一条广告。游戏启动时和每次看完广告后会调用它；实现后玩家点「看广告」就能立刻播放，不用等网络加载。`place` 是 `"gold"`、`"buffs"` 或 `"buffref"`（刷新增益选项）。
