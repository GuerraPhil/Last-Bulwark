# 生成快速试玩用的单文件 HTML（与 UrhoX 版共用 game.js 与字体）
import base64, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
game = open(os.environ.get('LB_GAME') or os.path.join(HERE, '..', 'game.js'), encoding='utf-8').read()
font = open(os.environ.get('LB_FONT') or os.path.join(HERE, '..', '..', 'assets', 'lbfonts', 'LastBulwarkFont.ttf'), 'rb').read()
out = os.environ.get('LB_HTML_OUT') or os.path.join(HERE, '..', '..', 'html', '终焉壁垒 亡潮.html')
shell = open(os.path.join(HERE, 'shell.html'), encoding='utf-8').read()
html = shell.replace('__FONT__', base64.b64encode(font).decode()).replace('__GAME__', game)
os.makedirs(os.path.dirname(out), exist_ok=True)
open(out, 'w', encoding='utf-8').write(html)
print('html ->', out, len(html) // 1024, 'KB')
