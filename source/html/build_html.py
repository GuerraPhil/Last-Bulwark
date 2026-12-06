# 生成快速试玩用的单文件 HTML（与 UrhoX 版共用 game.js 与字体）
import base64, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
game = open(os.environ.get('LB_GAME') or os.path.join(HERE, '..', 'game.js'), encoding='utf-8').read()
font = open(os.environ.get('LB_FONT') or os.path.join(HERE, '..', '..', 'assets', 'lbfonts', 'LastBulwarkFont.ttf'), 'rb').read()
out = os.environ.get('LB_HTML_OUT') or os.path.join(HERE, '..', '..', 'html', '终焉壁垒 亡潮.html')
shell = open(os.path.join(HERE, 'shell.html'), encoding='utf-8').read()
snd_dir = os.environ.get('LB_SND') or os.path.join(HERE, 'audio')
snd = {f[:-4]: base64.b64encode(open(os.path.join(snd_dir, f), 'rb').read()).decode() for f in sorted(os.listdir(snd_dir)) if f.endswith('.mp3')} if os.path.isdir(snd_dir) else {}
import json
html = shell.replace('__FONT__', base64.b64encode(font).decode()).replace('__SOUNDS__', json.dumps(snd)).replace('__GAME__', game)
os.makedirs(os.path.dirname(out), exist_ok=True)
open(out, 'w', encoding='utf-8').write(html)
print('html ->', out, len(html) // 1024, 'KB')
