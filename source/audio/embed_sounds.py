#!/usr/bin/env python3
# 把 assets/lbsounds/*.ogg 编码成 base64，生成 scripts/lb_sounds.lua。
# 目的：TapTap 工程只自动同步 scripts/ 里的 Lua，资源文件要手动上传；把音效内嵌进 Lua 后，
# 改音效只要同步 scripts/ 就会生效。工程里的 ogg 与内嵌版本大小不同（旧文件）或缺失时，用这里的内嵌数据（见 lua/pf_embed.lua）。
import base64, os, sys
here = os.path.dirname(os.path.abspath(__file__))
src = os.path.join(here, '..', '..', 'assets', 'lbsounds')
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(here, '..', '..', 'scripts', 'lb_sounds.lua')
names = sorted(f[:-4] for f in os.listdir(src) if f.endswith('.ogg'))
with open(out, 'w', encoding='utf-8') as fp:
    fp.write('-- 自动生成：音效内嵌数据（base64），由 source/audio/embed_sounds.py 生成，请勿手改。\n')
    fp.write('-- 工程里的 assets/lbsounds/*.ogg 缺失、或大小与这里不同（说明是旧版音效）时，从这里解码（见 pf_embed.lua）。\n')
    fp.write('return {\n')
    total = 0
    sizes = {}
    for n in names:
        b = open(os.path.join(src, n + '.ogg'), 'rb').read(); total += len(b); sizes[n] = len(b)
        fp.write('["%s"]="%s",\n' % (n, base64.b64encode(b).decode('ascii')))
    fp.write('__size={%s},\n' % ','.join('["%s"]=%d' % (n, sizes[n]) for n in names))
    fp.write('}\n')
print('embedded %d sounds, %d KB -> %s' % (len(names), total // 1024, os.path.relpath(out)))
