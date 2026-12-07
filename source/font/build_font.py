# 生成游戏字体：把站酷庆科黄油体（@fontsource 分片 woff）合并并裁剪为游戏实际用到的字，
# 再补画几个原字体没有的符号（· ✓ 箭头 ≈ ★ ☆）。输出 ../../assets/lbfonts/LastBulwarkFont.ttf
# 依赖：python3 + fonttools，npm（用于下载 @fontsource/zcool-qingke-huangyou）
import glob, re, sys, os, subprocess
HERE = os.path.dirname(os.path.abspath(__file__))
GAME = os.environ.get('LB_GAME') or os.path.join(HERE, '..', 'game.js')
OUT = os.environ.get('LB_FONT_OUT') or os.path.join(HERE, '..', '..', 'assets', 'lbfonts', 'LastBulwarkFont.ttf')
CACHE = os.path.join(HERE, '.cache')
if not glob.glob(os.path.join(CACHE, 'package', 'files', '*.woff')):
    os.makedirs(CACHE, exist_ok=True)
    subprocess.check_call('npm pack @fontsource/zcool-qingke-huangyou && tar xzf fontsource-zcool-qingke-huangyou-*.tgz', shell=True, cwd=CACHE)
from fontTools.ttLib import TTFont
src = open(GAME, encoding='utf-8').read()
for _f in glob.glob(os.path.join(HERE, '..', 'lua', '*.lua')): src += open(_f, encoding='utf-8').read()  # 加载界面等 Lua 侧文字
chars = set(ch for ch in src if ord(ch) > 127)
chars |= set(chr(c) for c in range(32, 127))
chars |= set('０１２３４５６７８９：；，。！？、…—·「」『』（）《》【】～✓×→←↑↓★☆％＋－')
# 额外收录 GB2312 一级常用汉字（3755 字）：以后改文案、加内容基本不用再更新字体文件
# （TapTap 工程只能同步 scripts/ 下的 Lua，字体文件更新需要重新导入，所以字库一次放足）
for hi in (range(0xB0, 0xD8) if not os.environ.get('LB_FONT_SMALL') else []):
    for lo in range(0xA1, 0xFF):
        try: chars.add(bytes([hi, lo]).decode('gb2312'))
        except UnicodeDecodeError: pass
need = {ord(c) for c in chars}
files = sorted(glob.glob(os.path.join(CACHE, 'package', 'files', '*-400-normal.woff')))
base = None; have = set()
fonts = []
for f in files:
    t = TTFont(f)
    cm = t.getBestCmap()
    if not (set(cm) & need): continue
    fonts.append(t)
print('fonts with needed chars:', len(fonts))
base = fonts[0]
glyf, hmtx = base['glyf'], base['hmtx']
cmap = base.getBestCmap()
order = list(base.getGlyphOrder())
for t in fonts[1:]:
    cm = t.getBestCmap(); g2 = t['glyf']; h2 = t['hmtx']
    for cp, gn in cm.items():
        if cp not in need or cp in cmap: continue
        newn = gn if gn not in glyf.glyphs else f'{gn}_{cp:x}'
        gl = g2[gn]
        if gl.isComposite():
            for comp in gl.components:
                if comp.glyphName not in glyf.glyphs:
                    glyf[comp.glyphName] = g2[comp.glyphName]; hmtx[comp.glyphName] = h2[comp.glyphName]; order.append(comp.glyphName)
        glyf[newn] = gl; hmtx[newn] = h2[gn]; order.append(newn)
        cmap[cp] = newn
base.setGlyphOrder(order)
for tb in base['cmap'].tables:
    if tb.isUnicode(): tb.cmap = {cp: gn for cp, gn in cmap.items() if (tb.format != 4 or cp <= 0xFFFF)}
base.flavor = None
for tag in ['DSIG']:
    if tag in base: del base[tag]
base['maxp'].numGlyphs = len(order)
import tempfile
_tmp = os.path.join(tempfile.gettempdir(), 'lb_merged.ttf')
base.save(_tmp)
f = TTFont(_tmp, recalcTimestamp=False)



from fontTools.pens.ttGlyphPen import TTGlyphPen
upm = f['head'].unitsPerEm
glyf, hmtx = f['glyf'], f['hmtx']
cm = f.getBestCmap()
adv = hmtx[cm[ord('中')]][0]
asc = f['hhea'].ascent
u = upm / 1000.0
def poly_glyph(polys, width):
    pen = TTGlyphPen(None)
    for pts in polys:
        pen.moveTo((int(pts[0][0]*adv/1000), int(pts[0][1]*u)))
        for p in pts[1:]: pen.lineTo((int(p[0]*adv/1000), int(p[1]*u)))
        pen.closePath()
    return pen.glyph(), width
def rect(x0,y0,x1,y1): return [(x0,y0),(x0,y1),(x1,y1),(x1,y0)]  # clockwise for TrueType
W = adv
mid = 330  # vertical centre of CJK glyphs (units of 1000)
G = {}
G[0xB7] = ([rect(420, 300, 580, 460)], int(W*0.9))
G[0x2713] = ([[(130,360),(250,470),(400,320),(780,700),(890,590),(400,100)][::-1]], W)
def harrow(right):
    pts=[(120,mid-55),(120,mid+55),(560,mid+55),(560,mid+190),(880,mid),(560,mid-190),(560,mid-55)]
    if not right: pts=[(1000-x,y) for x,y in pts]
    return pts if not right else pts[::-1]
G[0x2192] = ([harrow(True)], W)
G[0x2190] = ([harrow(False)[::-1]], W)
def varrow(up):
    pts=[(445,-60),(445,450),(310,450),(500,770),(690,450),(555,450),(555,-60)]
    if not up: pts=[(x,mid*2-y) for x,y in pts]
    return pts[::-1] if up else pts
G[0x2191] = ([varrow(True)], W)
G[0x2193] = ([varrow(False)], W)
G[0x2248] = ([rect(150,mid+60,850,mid+150), rect(150,mid-150,850,mid-60)], W)
import math
def star(r1, r2, cx=500, cy=mid+20):
    pts=[]
    for i in range(10):
        a = math.pi/2 + i*math.pi/5
        r = r1 if i%2==0 else r2
        pts.append((cx+r*math.cos(a), cy+r*math.sin(a)))
    return pts[::-1]
G[0x2605] = ([star(430,180)], W)
G[0x2606] = ([star(430,180), star(300,125)[::-1]], W)
order = list(f.getGlyphOrder())
for cp,(polys,w) in G.items():
    name = f'uni{cp:04X}_pf'
    g, wd = poly_glyph(polys, w)
    glyf[name] = g; hmtx[name] = (wd, 0); order.append(name)
    for tb in f['cmap'].tables:
        if tb.isUnicode(): tb.cmap[cp] = name
f.setGlyphOrder(order); glyf.glyphOrder = order; f['maxp'].numGlyphs = len(order)
f['name'].setName('LastBulwark ZCOOL', 1, 3, 1, 0x409)
f['name'].setName('LastBulwark ZCOOL', 4, 3, 1, 0x409)
f['name'].setName('LastBulwarkZCOOL', 6, 3, 1, 0x409)
os.makedirs(os.path.dirname(OUT), exist_ok=True)
f['head'].modified = f['head'].created  # 固定时间戳：字没变时字体文件也不变，避免无意义的更新
f.save(OUT)
cm2 = f.getBestCmap()
miss = sorted(chr(c) for c in need if c not in cm2)
print('font ->', OUT, 'glyphs', len(order), 'missing:', ''.join(miss) or 'none')
