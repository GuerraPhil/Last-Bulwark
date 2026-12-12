#!/bin/sh
# 一键构建：
#   1) game.js -> ../scripts/lastbulwark_game.lua（UrhoX 版）+ 复制平台层 Lua
#   2) 重新裁剪游戏字体 -> ../assets/lbfonts/LastBulwarkFont.ttf（需要 python3 + fonttools，缺少时跳过）
#   3) 生成快速试玩用的单文件 HTML -> ../html/终焉壁垒 亡潮.html
set -e
cd "$(dirname "$0")"
[ -d node_modules ] || npm install
if python3 -c "import fontTools" 2>/dev/null; then python3 font/build_font.py; else echo "跳过字体裁剪（未安装 fonttools）"; fi
mkdir -p gen
node prepass.js game.js gen/lastbulwark_game.js
cp platform.d.ts gen/
npx tstl -p tsconfig.json
cp lua/*.lua ../scripts/
# 音效同时放一份进 scripts/sfx/：scripts/ 也是引擎的资源根目录，TapTap 同步 scripts/ 时如果带上这些文件，改音效就不用手动上传
rm -rf ../scripts/sfx && mkdir -p ../scripts/sfx && cp ../assets/lbsounds/*.ogg ../scripts/sfx/
rm -f ../scripts/lb_sounds.lua   # 旧的内嵌方案：TapTap 引擎无法从内存/用户目录加载音效，已停用
# 网页试玩版只嵌入游戏实际用到的字（体积小），游戏工程用的字体文件则带上常用字库
if python3 -c "import fontTools" 2>/dev/null; then LB_FONT_SMALL=1 LB_FONT_OUT=gen/html_font.ttf python3 font/build_font.py; LB_FONT=gen/html_font.ttf python3 html/build_html.py; else python3 html/build_html.py; fi
echo "built -> ../scripts, ../html"
