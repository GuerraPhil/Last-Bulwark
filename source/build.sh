#!/bin/sh
# 把 game.js（HTML 版游戏逻辑与美术生成代码）编译为 ../scripts/lastbulwark_game.lua，并复制平台层 Lua
set -e
cd "$(dirname "$0")"
[ -d node_modules ] || npm install
mkdir -p gen
node prepass.js game.js gen/lastbulwark_game.js
cp platform.d.ts gen/
npx tstl -p tsconfig.json
cp lua/*.lua ../scripts/
echo "built -> ../scripts"
