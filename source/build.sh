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
python3 html/build_html.py
echo "built -> ../scripts, ../html"
