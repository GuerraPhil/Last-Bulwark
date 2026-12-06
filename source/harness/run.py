"""Local test harness: runs the UrhoX Lua project with stubbed engine + cairo NanoVG renderer.
usage: python3 run.py <scriptsdir> <script.json>
script: list of actions: ["frames", n], ["shot", "name.png"], ["tap", x, y] (logical), ["drag", x0,y0,x1,y1],
        ["lua", "code"], ["wait_run"], ["size", w, h]
"""
import sys, json, time, math
import cairo, numpy as np, os
FONTFAM = os.environ.get("HFONT", "Noto Sans CJK SC")
from lupa import lua54

SCRIPTS = sys.argv[1]
ACTIONS = json.load(open(sys.argv[2]))
OUT = sys.argv[3] if len(sys.argv) > 3 else "."

_L = lua54.LuaRuntime(unpack_returned_tuples=True, encoding=None)
class _LW:
    def execute(self, code): return _L.execute(code.encode() if isinstance(code, str) else code)
    def eval(self, code):
        r = _L.eval(code.encode() if isinstance(code, str) else code)
        return r.decode() if isinstance(r, bytes) else r
    def globals(self): return _L.globals()
L = _LW()
def _s(v): return v.decode('utf-8', 'replace') if isinstance(v, bytes) else v
W, H = 2340, 1080
surf = None
cr = None
textures = {}
DEBUGP = '--dbgp' in sys.argv
st = {"fill": (0, 0, 0, 1), "stroke": (0, 0, 0, 1), "lw": 1, "font": 14, "align": 1 | 64, "alpha": 1.0, "ls": 0}
stack = []

class Bridge: pass
PY = Bridge()

def begin_frame(w, h, dpr):
    global surf, cr
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, int(w), int(h))
    cr = cairo.Context(surf)
    cr.set_antialias(cairo.ANTIALIAS_NONE)
    cr.select_font_face(FONTFAM, cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_NORMAL)

def tex_surface(w, h, data):
    a = np.frombuffer(data, dtype=np.uint8).reshape(h, w, 4).astype(np.float32)
    al = a[:, :, 3:4] / 255.0
    rgb = a[:, :, :3] * al
    bgra = np.zeros((h, w, 4), dtype=np.uint8)
    bgra[:, :, 0] = rgb[:, :, 2]; bgra[:, :, 1] = rgb[:, :, 1]; bgra[:, :, 2] = rgb[:, :, 0]; bgra[:, :, 3] = a[:, :, 3]
    s = cairo.ImageSurface.create_for_data(bytearray(bgra.tobytes()), cairo.FORMAT_ARGB32, w, h)
    return s

def create_texture(w, h, data):
    hid = len(textures) + 1
    textures[hid] = tex_surface(int(w), int(h), bytes(data))
    return hid
def update_texture(hid, w, h, data):
    textures[hid] = tex_surface(int(w), int(h), bytes(data))

PY.create_texture = create_texture
PY.update_texture = update_texture
PY.nvgCreate = lambda *a: 1
PY.nvgCreateFont = lambda *a: 1
PY.nvgBeginFrame = begin_frame
PY.nvgEndFrame = lambda *a: None
def nsave(*a): cr.save(); stack.append(dict(st))
def nrestore(*a):
    cr.restore()
    if stack: st.update(stack.pop())
PY.nvgSave = nsave; PY.nvgRestore = nrestore
PY.nvgResetTransform = lambda *a: cr.identity_matrix()
PY.nvgTransform = lambda a, b, c, d, e, f: cr.transform(cairo.Matrix(a, b, c, d, e, f))
PY.nvgTranslate = lambda x, y: cr.translate(x, y)
PY.nvgRotate = lambda a: cr.rotate(a)
PY.nvgScale = lambda x, y: cr.scale(x, y) if x != 0 and y != 0 else None
def iscis(x, y, w, h):
    cr.new_path(); cr.rectangle(x, y, w, h); cr.clip()
PY.nvgIntersectScissor = iscis
PY.nvgResetScissor = lambda *a: cr.reset_clip()
PY.nvgBeginPath = lambda *a: cr.new_path()
PY.nvgRect = lambda x, y, w, h: cr.rectangle(x, y, w, h)
PY.nvgMoveTo = lambda x, y: cr.move_to(x, y)
PY.nvgLineTo = lambda x, y: cr.line_to(x, y)
PY.nvgClosePath = lambda *a: cr.close_path()
PY.nvgArc = lambda x, y, r, a0, a1, d: cr.arc(x, y, r, a0, a1)
def circ(x, y, r): cr.new_sub_path(); cr.arc(x, y, r, 0, 6.2832)
PY.nvgCircle = circ
def ell(x, y, rx, ry):
    cr.save(); cr.translate(x, y); cr.scale(rx, ry); cr.new_sub_path(); cr.arc(0, 0, 1, 0, 6.2832); cr.restore()
PY.nvgEllipse = ell
def fillc(r, g, b, a): st["fill"] = (r, g, b, a); st["paint"] = None
def strokec(*a):
    if len(a)!=4: print('STROKEC', a); import traceback; return
    st['stroke'] = a
PY.nvgFillColor = fillc; PY.nvgStrokeColor = strokec
def nfill(*a):
    p = st.get("paint")
    if p:
        pat, alpha = p
        cr.set_source(pat); cr.save(); cr.clip_preserve(); cr.paint_with_alpha(alpha); cr.restore()
    else:
        cr.set_source_rgba(*st["fill"]); cr.fill_preserve()
PY.nvgFill = nfill
def nstroke(*a):
    cr.set_source_rgba(*st["stroke"]); cr.set_line_width(st["lw"]); cr.stroke_preserve()
PY.nvgStroke = nstroke
PY.nvgStrokeWidth = lambda w: st.__setitem__("lw", w)
PY.nvgGlobalAlpha = lambda a: st.__setitem__("alpha", a)
def fillpaint(*args):
    if len(args)!=6: print('FILLPAINT', args); return
    ox, oy, ex, ey, img, alpha = args
    s = textures.get(img)
    if DEBUGP: print('fillpaint', ox, oy, ex, ey, img, alpha, s is not None, list(textures.keys())[:5])
    if s is None: return
    pat = cairo.SurfacePattern(s)
    pat.set_filter(cairo.FILTER_NEAREST)
    m = cairo.Matrix(s.get_width() / ex, 0, 0, s.get_height() / ey, 0, 0)
    m = cairo.Matrix(1, 0, 0, 1, -ox, -oy).multiply(m)
    pat.set_matrix(m)
    st["paint"] = (pat, alpha)
PY.nvgFillPaint = fillpaint
PY.nvgFontFace = lambda *a: None
PY.nvgFontSize = lambda s: st.__setitem__("font", s)
PY.nvgTextAlign = lambda a: st.__setitem__("align", int(a))
PY.nvgTextLetterSpacing = lambda s: st.__setitem__("ls", s)
def ntext(x, y, s):
    s = _s(s)
    cr.save()
    cr.set_font_size(st["font"])
    e = cr.text_extents(s)
    fe = cr.font_extents()
    w = e.x_advance + st["ls"] * max(0, len(s) - 1)
    al = st["align"]
    if al & 2: x -= w / 2
    elif al & 4: x -= w
    if al & 16: y += (fe[0] - fe[1]) / 2
    elif al & 8: y += fe[0]
    elif al & 32: y -= fe[1]
    cr.set_source_rgba(*st["fill"])
    if st["ls"]:
        cx = x
        for ch in s:
            cr.move_to(cx, y); cr.show_text(ch); cx += cr.text_extents(ch).x_advance + st["ls"]
    else:
        cr.move_to(x, y); cr.show_text(s)
    cr.new_path()
    cr.restore()
PY.nvgText = ntext
_tmp = cairo.Context(cairo.ImageSurface(cairo.FORMAT_ARGB32, 4, 4))
_tmp.select_font_face(FONTFAM)
def twidth(s):
    s = _s(s)
    _tmp.set_font_size(st["font"])
    return _tmp.text_extents(s).x_advance + st["ls"] * max(0, len(s) - 1)
PY.nvgTextWidth = twidth

_t = _L.table()
for _k, _v in vars(PY).items():
    _t[_k.encode()] = _v
L.globals()[b'PY'] = _t
L.execute(f'package.path="{SCRIPTS}/?.lua;"..package.path')
L.execute(open(__file__.replace("run.py", "stubs.lua")).read())
L.execute(f"graphics.w={W}; graphics.h={H}")
t0 = time.time()
L.execute('require("main"); Start()')

def frame(dt=1 / 60):
    L.execute(f'__fire("Update", __ed({{TimeStep={dt}}})); __fire("NanoVGRender", {{}})')

def to_phys(x, y):
    s = min(W / 1170, H / 540)
    return x * s + (W - 1170 * s) / 2, y * s + (H - 540 * s) / 2

def mouse(name, x, y, btn=1):
    px, py = to_phys(x, y)
    L.execute(f"input.mousePosition={{x={px},y={py}}}")
    if name == "move": L.execute("__fire('MouseMove', {})")
    else: L.execute(f"__fire('{name}', __ed({{Button={btn}}}))")

for act in ACTIONS:
    k = act[0]
    if k == "frames":
        for i in range(act[1]): frame()
    elif k == "wait_run":
        n = 0
        while L.eval("_G.GAME_frame ~= nil and true or false") is False or n < 2:
            frame(); n += 1
            if n > 20000: break
        # wait until phase run: detect via loading text absence -> poll a lua flag
        while L.eval('(function() local d=debug.getinfo; return _G.__loaded end)()') is None:
            frame(); n += 1
            ph = L.eval('(function() for i=1,60 do local name,val=debug.getupvalue(HandleNanoVGRender,i); if name=="phase" then return val end; if not name then break end end end)()')
            if ph == "run" or ph == "error": break
            if n > 50000: break
        print(f"[harness] run after {n} frames, {time.time()-t0:.1f}s, phase={ph}")
    elif k == "shot":
        frame()
        surf.write_to_png(f"{OUT}/{act[1]}")
        print("[harness] shot", act[1])
    elif k == "tap":
        mouse("MouseButtonDown", act[1], act[2]); frame(); mouse("MouseButtonUp", act[1], act[2]); frame()
    elif k == "drag":
        x0, y0, x1, y1 = act[1:5]
        mouse("MouseButtonDown", x0, y0); frame()
        for i in range(1, 9):
            mouse("move", x0 + (x1 - x0) * i / 8, y0 + (y1 - y0) * i / 8); frame()
        mouse("MouseButtonUp", x1, y1); frame()
    elif k == "tapkey":
        frame()
        r = L.eval('(function() for _,h in ipairs(GUI.hits) do if h.key=="%s" then local z=GUI.uz or 1 return (h.x+h.w/2-585)*z+585 .. "," .. (h.y+h.h/2-270)*z+270 end end return "" end)()' % act[1])
        if not r: print("[harness] key not found", act[1]); continue
        x, y = map(float, r.split(","))
        mouse("MouseButtonDown", x, y); frame(); mouse("MouseButtonUp", x, y); frame()
    elif k == "lua":
        r = L.execute(act[1])
        if r is not None: print("[lua]", r)
    elif k == "size":
        W, H = act[1], act[2]; L.execute(f"graphics.w={W}; graphics.h={H}")
print(f"[harness] total {time.time()-t0:.1f}s")
if "--dump" in sys.argv:
    for hid, s in textures.items():
        s.write_to_png(f"{OUT}/tex_{hid}.png")
    print("dumped", len(textures))
