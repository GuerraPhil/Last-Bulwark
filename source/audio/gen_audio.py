# 程序化生成全部音效与背景音乐（numpy 合成 → wav → ogg（UrhoX）/ mp3（HTML 版））
import numpy as np, os, sys, subprocess, wave
from scipy.signal import butter, lfilter
SR = 22050
rng = np.random.default_rng(7)
OUT = sys.argv[1] if len(sys.argv) > 1 else 'out'
os.makedirs(OUT + '/wav', exist_ok=True)

def T(d): return np.arange(int(d * SR)) / SR
def N(d): return rng.uniform(-1, 1, int(d * SR))
def filt(x, kind, f, order=2):
    f = np.clip(np.atleast_1d(np.asarray(f, float)) / (SR / 2), 1e-4, .999)
    w = f if kind == 'band' else float(f[0])
    b, a = butter(order, w, btype={'lp': 'low', 'hp': 'high', 'band': 'band'}[kind]); return lfilter(b, a, x)
def sweep_lp(x, f0, f1):
    # 一阶低通，截止频率随时间指数变化
    n = len(x); fc = f0 * (f1 / f0) ** (np.arange(n) / max(1, n - 1)); a = np.exp(-2 * np.pi * fc / SR); y = np.zeros(n); s = 0.
    for i in range(n): s = a[i] * s + (1 - a[i]) * x[i]; y[i] = s
    return y
def env(n, a=.005, d=.2, curve=4.):
    n = int(n); t = np.arange(n) / SR; e = np.where(t < a, t / max(a, 1e-6), np.exp(-(t - a) / max(d, 1e-6) * curve / 4)); return e
def adsr(n, a, d, s, r, hold=None):
    n = int(n); t = np.arange(n) / SR; dur = n / SR; rel = dur - r if hold is None else hold
    e = np.interp(t, [0, a, a + d, max(a + d, rel), dur], [0, 1, s, s, 0]); return e
def osc(freq, d, shape='sine', duty=.5):
    n = int(d * SR); f = np.broadcast_to(np.asarray(freq, float), (n,)) if np.ndim(freq) else np.full(n, float(freq))
    ph = np.cumsum(f) / SR % 1.0
    if shape == 'sine': return np.sin(2 * np.pi * ph)
    if shape == 'square': return np.where(ph < duty, 1., -1.)
    if shape == 'saw': return 2 * ph - 1
    if shape == 'tri': return 2 * np.abs(2 * ph - 1) - 1
def gl(f0, f1, d, curve='exp'):
    n = int(d * SR); k = np.arange(n) / max(1, n - 1)
    return f0 * (f1 / f0) ** k if curve == 'exp' else f0 + (f1 - f0) * k
def pad(x, d): n = int(d * SR); return np.pad(x, (0, max(0, n - len(x))))[:max(n, len(x))]
def mix(*xs):
    n = max(len(x) for x in xs); y = np.zeros(n)
    for x in xs: y[:len(x)] += x
    return y
def at(x, t0, total=None):
    o = int(t0 * SR); y = np.zeros(o + len(x) if total is None else int(total * SR)); seg = x[:max(0, len(y) - o)]; y[o:o + len(seg)] += seg; return y
def norm(x, peak=.89): m = np.max(np.abs(x)) or 1; return x / m * peak
def sat(x, k=2.): return np.tanh(x * k) / np.tanh(k)
def fade(x, a=.002, r=.01):
    n = len(x); e = np.ones(n); na, nr = int(a * SR), int(r * SR)
    if na: e[:na] = np.linspace(0, 1, na)
    if nr: e[-nr:] = np.minimum(e[-nr:], np.linspace(1, 0, nr))
    return x * e
def reverb(x, d=.6, mixv=.25):
    out = x.copy()
    for k, (dl, g) in enumerate([(.031, .5), (.047, .42), (.071, .35), (.097, .28), (.13, .2), (.17, .14)]):
        o = int(dl * SR * (1 + d)); y = np.zeros(len(x) + o); y[o:] += x * g; out = mix(out, y * mixv)
    return out

S = {}
def add(name, x, peak=.89): S[name] = fade(norm(x, peak))

# ---------- 界面 ----------
add('ui_click', mix(osc(1250, .03, 'square', .3) * env(.03 * SR, .001, .02), at(osc(1850, .025, 'square', .3) * env(.025 * SR, .001, .015), .018)), .45)
add('deny', mix(osc(240, .09, 'square') * env(.09 * SR, .002, .08), at(osc(170, .12, 'square') * env(.12 * SR, .002, .1), .09)), .45)
def chime(fs, d=.5, step=.06, shape='sine', dec=.25):
    return mix(*[at((osc(f, d, shape) * .7 + osc(f * 2, d) * .2) * env(d * SR, .002, dec), i * step) for i, f in enumerate(fs)])
add('coin', chime([988, 1319], .25, .07, 'square', .12), .5)
add('buff', reverb(chime([523, 659, 784, 1047, 1319], .7, .07, 'tri', .35), .5, .35), .7)
add('ach', reverb(chime([784, 988, 1175, 1568], .8, .09, 'square', .3), .4, .3), .6)
add('upgrade', mix(osc(gl(300, 1200, .25), .25, 'square', .25) * env(.25 * SR, .005, .2) * .5, at(chime([880, 1320], .5, .05, 'sine', .3), .18)), .7)
add('skill', mix(chime([660, 880, 1175], .35, .04, 'square', .18) * .7, filt(N(.3), 'hp', 3000) * env(.3 * SR, .01, .15) * .25), .6)

# ---------- 建造 / 合并 / 拆除 ----------
def thud(f=110, d=.25, nf=500):
    return osc(gl(f * 1.6, f, d), d) * env(d * SR, .002, d * .5) + filt(N(d), 'lp', nf) * env(d * SR, .001, d * .25) * .8
def clank(fs=(900, 1370, 2210), d=.35):
    return mix(*[osc(f, d) * env(d * SR, .001, d * (.6 - i * .15)) * (.5 / (i + 1)) for i, f in enumerate(fs)])
add('build', mix(thud(100, .3), at(clank(), .02), at(clank((1100, 1690)) * .6, .12)), .8)
add('merge', mix(reverb(chime([523, 784, 1047, 1568], .45, .05, 'square', .2), .3, .3), filt(N(.5), 'band', [800, 4000]) * adsr(.5 * SR, .2, .1, .3, .2) * .3), .75)
def crumble(d=.5):
    x = np.zeros(int(d * SR))
    for k in range(30):
        g = filt(N(.04), 'band', [300 + rng.random() * 900, 2500]) * env(.04 * SR, .001, .02); x = mix(x, at(g * rng.uniform(.3, 1), rng.random() * d * .8))
    return x
add('demolish', mix(thud(80, .4, 400), crumble(.6)), .8)
add('spawn', mix(filt(N(.05), 'band', [900, 2500]) * env(.05 * SR, .001, .02), at(osc(520, .04, 'tri') * env(.04 * SR, .001, .03) * .5, .01)), .3)

# ---------- 武器 ----------
def crack(d=.08, hp=1200, f=150):
    return filt(N(d), 'hp', hp) * env(d * SR, .0005, d * .35) + osc(gl(f * 2, f * .6, d), d) * env(d * SR, .001, d * .4) * .9
add('shot_rifle', mix(crack(.09, 1500, 160), osc(gl(2200, 500, .07), .07, 'square', .3) * env(.07 * SR, .001, .04) * .25), .6)
add('shot_mg', crack(.07, 700, 110), .6)
add('cannon', mix(filt(N(.4), 'lp', 1400) * env(.4 * SR, .001, .15), osc(gl(120, 40, .4), .4) * env(.4 * SR, .002, .25) * 1.2), .85)
add('rocket', mix(filt(N(.45), 'band', [500, 3000]) * adsr(.45 * SR, .02, .1, .6, .25), osc(gl(300, 900, .45), .45, 'saw') * env(.45 * SR, .01, .3) * .12), .55)
def boom(d=.8, f0=1600, f1=200, sub=60):
    x = sweep_lp(N(d), f0, f1) * env(d * SR, .002, d * .45) * 1.4 + osc(gl(sub * 1.8, sub * .7, d), d) * env(d * SR, .003, d * .5)
    for k in range(int(d * 20)):
        x = mix(x, at(filt(N(.01), 'hp', 2000) * rng.uniform(.1, .4) * env(.01 * SR, .0005, .005), rng.random() * d * .7))
    return sat(x, 1.6)
add('explode_s', boom(.55, 2000, 300, 70), .75)
add('explode_b', reverb(boom(1.3, 1600, 150, 50), .6, .3), .9)
add('whistle', osc(gl(1900, 600, .45) * (1 + .01 * np.sin(2 * np.pi * 9 * T(.45))), .45) * adsr(.45 * SR, .05, .05, .8, .03) * .7, .5)
def zapx(d=.25, f=90):
    car = osc(f + 40 * rng.standard_normal(int(d * SR)).cumsum() / 300, d, 'saw')
    cr = filt(N(d), 'hp', 2500) * (rng.random(int(d * SR)) < .25)
    return (car * .6 + cr * .9) * adsr(d * SR, .002, .03, .7, .08)
add('zap', mix(zapx(.25), osc(gl(1500, 300, .2), .2, 'square', .2) * env(.2 * SR, .001, .1) * .2), .6)
add('flame', filt(N(.35), 'band', [250, 1400]) * (0.7 + .3 * np.sin(2 * np.pi * 23 * T(.35))) * adsr(.35 * SR, .03, .05, .8, .12), .5)
add('emp', reverb(mix(osc(gl(150, 2400, .3), .3, 'square', .3) * env(.3 * SR, .01, .25) * .35, at(zapx(.5, 60) * 1.2, .25), at(boom(.6, 3000, 600, 90) * .6, .25)), .5, .35), .85)

# ---------- 打击 ----------
add('hit_blunt', mix(thud(170, .12, 900), clank((1500, 2300), .12) * .5), .55)
add('hit_slash', mix(filt(N(.1), 'band', [1200, 5000]) * env(.1 * SR, .015, .05) * .7, at(thud(150, .1, 700), .03)), .5)
add('hit_shock', mix(zapx(.12, 120), thud(150, .1, 800) * .6), .5)
add('hit_crash', mix(thud(70, .3, 600) * 1.3, crumble(.3) * .7, clank((700, 1100, 1650), .3) * .6), .7)
add('hit_flesh', mix(filt(N(.13), 'lp', 700) * env(.13 * SR, .002, .06), osc(gl(190, 110, .12), .12) * env(.12 * SR, .002, .06) * .8), .5)
add('wall_hit', mix(thud(85, .25, 500), clank((380, 620), .25) * .6), .55)
def wet(d=.25, f0=300, f1=600):
    bub = osc(gl(f0, f1, d) * (1 + .15 * np.sin(2 * np.pi * 37 * T(d))), d) * .4
    return filt(N(d), 'band', [600, 2400]) * env(d * SR, .004, d * .35) + bub * env(d * SR, .01, d * .4)
add('spit', wet(.22, 350, 650), .55)
add('splash', mix(wet(.3, 500, 250), filt(N(.3), 'lp', 2200) * env(.3 * SR, .001, .1) * .6), .55)

# ---------- 嗓音（丧尸 / 人类 / 乌鸦）----------
def voice(f0, f1, d, forms=((600, 1.), (1200, .6), (2500, .25)), trem=6, vib=.04, noise=.15):
    t = T(d); f = gl(f0, f1, d) * (1 + vib * np.sin(2 * np.pi * 5.5 * t)); src = osc(f, d, 'saw') + N(d) * noise
    y = sum(filt(src, 'band', [fc * .8, fc * 1.25]) * g for fc, g in forms)
    return y * (1 - .35 * (.5 + .5 * np.sin(2 * np.pi * trem * t)))
# 死亡音效：不用合成嗓音（听起来像电流嗡嗡），改成「受击 + 倒地」的拟音，干脆利落
def squish(d=.18, f0=900, f1=250):
    # 湿软的「噗嗤」：带通噪声，中心频率从高往低扫
    x = N(d); n = len(x); out = np.zeros(n); seg = 256
    for i in range(0, n, seg):
        k = i / n; fc = f0 * (f1 / f0) ** k
        out[i:i + seg] = filt(x[i:i + seg + 64], 'band', [fc * .6, fc * 1.6])[:len(out[i:i + seg])]
    return out * env(n, .003, d * .45)
def bones(n=5, d=.12):
    # 几下细碎的骨头断裂声
    x = np.zeros(int(d * SR))
    for k in range(n): x = mix(x, at(filt(N(.012), 'hp', 1800) * env(.012 * SR, .0003, .004) * rng.uniform(.4, 1), rng.random() * d * .8))
    return x
def bodyfall(f=75, d=.22):
    # 身体倒地的闷响
    return osc(gl(f * 1.8, f * .7, d), d) * env(d * SR, .002, d * .16) * .9 + filt(N(d), 'lp', 450) * env(d * SR, .001, d * .22) * 1.2
add('zdie1', mix(squish(.2, 1100, 300), at(bones(5, .1) * .7, .02), at(bodyfall(70, .25), .16)), .6)
add('zdie2', mix(squish(.24, 800, 220) * .9, at(bones(3, .08) * .6, .05), at(bodyfall(62, .28), .2), at(filt(N(.15), 'lp', 900) * env(.15 * SR, .002, .05) * .4, .22)), .6)
# 人类阵亡：一记沉闷的中弹声 + 装备磕碰的金属声 + 倒地
add('hdie', mix(filt(N(.06), 'lp', 1400) * env(.06 * SR, .001, .025) * .9, osc(gl(240, 120, .08), .08, 'tri') * env(.08 * SR, .002, .03) * .3,
                at(clank((1250, 1880), .18) * .35, .07), at(bodyfall(85, .22) * .9, .12), at(crumble(.15) * .25, .14)), .5)
add('groan', voice(105, 88, 1.3, ((450, 1.), (900, .5), (2100, .2)), 3, .05, .2) * adsr(1.3 * SR, .25, .2, .8, .45), .45)
def caw(d=.22): return voice(650, 480, d, ((1500, 1.), (2600, .5)), 32, .02, .3) * adsr(d * SR, .01, .03, .8, .08)
add('crow', mix(caw(), at(caw(.18), .27)), .45)
add('crow_die', mix(voice(900, 400, .25, ((1600, 1.), (2800, .4)), 40, .02, .3) * env(.25 * SR, .005, .15), at(thud(140, .1, 600), .2)), .5)
add('pop', mix(filt(N(.02), 'hp', 1000) * 1.5, at(wet(.45, 220, 90) * 1.2, .01), at(filt(N(.45), 'lp', 1600) * env(.45 * SR, .002, .15), .01), osc(gl(90, 40, .3), .3) * env(.3 * SR, .002, .12)), .8)
def roarx(f0, f1, d, k=3.):
    return sat(voice(f0, f1, d, ((300, 1.), (700, .7), (1600, .3)), 9, .06, .5) * adsr(d * SR, .08, .2, .9, d * .35) * 2, k)
add('roar', reverb(mix(roarx(80, 55, 1.5), filt(N(1.5), 'lp', 300) * adsr(1.5 * SR, .1, .2, .6, .5) * .6), .5, .3), .9)
add('roar_small', roarx(130, 95, .8, 2.), .75)
add('boss_die', reverb(mix(roarx(90, 35, 2.2), at(boom(1.5, 1200, 100, 45), .6)), .7, .35), .95)
add('mutant', reverb(osc(gl(300, 600, .8) * (1 + .08 * np.sin(2 * np.pi * 11 * T(.8))), .8, 'tri') * adsr(.8 * SR, .1, .1, .7, .3) * .6 + voice(160, 120, .8) * .4 * adsr(.8 * SR, .1, .1, .7, .3), .5, .3), .55)

# ---------- 技能 ----------
add('quake', mix(thud(55, .7, 300) * 1.5, crumble(.8), filt(N(.8), 'lp', 200) * env(.8 * SR, .01, .4) * .8), .85)
add('shield_up', reverb(mix(*[osc(gl(f, f * 1.5, .6), .6) * adsr(.6 * SR, .05, .1, .6, .3) * (1 - .3 * (.5 + .5 * np.sin(2 * np.pi * 14 * T(.6)))) * .4 for f in (400, 600, 800)]), .4, .35), .6)
add('emp_burst', mix(zapx(.45, 70) * 1.2, boom(.5, 3500, 800, 100) * .7), .8)
add('engine', mix(osc(gl(55, 150, .8), .8, 'saw') * .6, osc(gl(110, 300, .8), .8, 'square', .3) * .25, filt(N(.8), 'lp', 900) * .4) * adsr(.8 * SR, .05, .1, .9, .2) * (1 - .3 * (.5 + .5 * np.sin(2 * np.pi * 28 * T(.8)))), .7)
def stab(): return mix(filt(N(.08), 'band', [800, 4000]) * env(.08 * SR, .0005, .03), thud(120, .1, 800) * .7)
add('spikes', mix(*[at(stab() * (1 - i * .15), i * .09) for i in range(5)]), .7)
add('gas', mix(filt(N(1.1), 'hp', 1800) * adsr(1.1 * SR, .08, .2, .6, .5) * .8, wet(.4, 200, 300) * .3), .5)
add('stomp', reverb(mix(thud(40, 1.0, 250) * 1.6, crumble(.9), boom(1.0, 600, 80, 38) * .8), .6, .3), .95)
# 轰炸机掠过：双发螺旋桨低频嗡鸣 + 多普勒下滑 + 由远及近再远去
def plane(d=2.6):
    t = T(d); f = 78 * (1.12 - .24 / (1 + np.exp(-(t - d * .5) * 4)))
    ph = 2 * np.pi * np.cumsum(f) / SR
    body = np.sign(np.sin(ph)) * .35 + np.sin(ph * 2) * .4 + np.sin(ph * 3.02) * .2
    buzz = (1 + .5 * np.sin(2 * np.pi * np.cumsum(f * .5) / SR)) * .5
    rumble = filt(N(d), 'lp', 380) * 1.4
    vol = np.exp(-((t - d * .5) / (d * .28)) ** 2)
    return filt(mix(body * buzz, rumble), 'lp', 1500) * vol
add('plane', plane(), .85)
add('whoosh', filt(N(.5), 'band', [300, 2400]) * adsr(.5 * SR, .2, .1, .5, .2) * .8, .55)
# Boss 来袭警报（第三版）：两段能量积蓄式的上扬“呜↗ 呜↗”（锯齿波叠低八度与噪声，音调与音量一起往上推）
def riser(d=1.15, f0=120, f1=900, v0=.1, v1=.9):
    t = T(d); f = np.interp(t, [0, d], [f0, f1])
    x = osc(f, d, 'saw') * .4 + osc(f * 1.005, d, 'saw') * .25 + osc(f * .5, d, 'saw') * .2 + N(d) * .15
    return filt(x, 'lp', 3200) * np.interp(t, [0, d], [v0, v1]) * adsr(len(t), .01, 0, 1, .04)
add('siren', reverb(mix(at(riser(1.15), 0), at(riser(1.15, 140, 1000), 1.2)), .6, .25), .62)
S['siren2'] = S['siren']  # 新文件名：TapTap 工程里留着旧的 siren.ogg，换名后一定走内嵌的新版
# 集束火箭专属：齐射发射音——低沉“咚”的抛射、点火爆裂、拖着尾焰呼啸远去的嘶声
def rk_salvo():
    d = .75; n = int(d * SR)
    thump = boom(.35, 700, 90, 55) * .8
    crack = filt(N(.06), 'hp', 2500) * env(int(.06 * SR), .001, .04) * .7
    hiss = filt(N(d), 'band', [900, 5000]) * adsr(n, .02, .15, .55, .4) * .55
    whine = osc(gl(1200, 420, d), d, 'saw') * env(n, .02, .6) * .08
    return mix(at(thump, 0), at(crack, 0), at(hiss, .02), at(whine, .03))
add('rk_salvo', reverb(rk_salvo(), .4, .2), .6)

# ---------- 旋律提示 ----------
def note(m): return 440 * 2 ** ((m - 69) / 12)
def lead(m, d, shape='square', duty=.5, dec=None):
    x = osc(note(m), d, shape, duty) * .6 + osc(note(m) * 1.003, d, 'saw') * .25
    return x * (adsr(d * SR, .01, .08, .7, min(.2, d * .5)) if dec is None else env(d * SR, .005, dec))
add('win', reverb(mix(*[at(lead(m, .22), i * .13) for i, m in enumerate([60, 64, 67, 72])], at(mix(lead(72, 1.1), lead(76, 1.1), lead(79, 1.1)) * .6, .55)), .5, .35), .75)
add('lose', reverb(mix(*[at(lead(m, .4, 'tri'), i * .32) for i, m in enumerate([64, 62, 60, 55])], at(mix(lead(52, 1.2, 'saw') * .6, lead(55, 1.2, 'saw') * .5), 1.25)), .6, .4), .7)
add('start', reverb(mix(at(lead(45, .45, 'saw') * 1.2, 0), at(lead(52, .9, 'saw') * 1.2, .5), at(lead(57, .9, 'saw') * .7, .5)), .6, .35), .7)

# ================= 背景音乐 =================
def kick(): d = .22; return mix(osc(gl(130, 42, d), d) * env(d * SR, .001, .12) * 1.2, filt(N(.01), 'hp', 3000) * .3)
def snare(): d = .18; return filt(N(d), 'band', [1200, 6000]) * env(d * SR, .001, .07) + osc(gl(220, 160, d), d) * env(d * SR, .001, .04) * .5
def hat(o=False): d = .12 if o else .035; return filt(N(d), 'hp', 7000) * env(d * SR, .001, d * .4) * .5
def tom(f): d = .3; return osc(gl(f * 1.5, f, d), d) * env(d * SR, .001, .15)
def bassn(m, d, cut=600, dist=1.):
    x = osc(note(m), d, 'saw') + osc(note(m) * .5, d, 'square') * .5
    x = sweep_lp(x, cut * 3, cut) * adsr(d * SR, .005, .05, .8, .03)
    return sat(x, dist) if dist > 1 else x
def padc(ms, d, cut=1400):
    x = sum(osc(note(m) * (1 + dt), d, 'saw') for m in ms for dt in (-.004, 0, .005)) / (3 * len(ms))
    return filt(x, 'lp', cut) * adsr(d * SR, d * .25, .1, .85, d * .3)
def arpn(m, d, duty=.25): return osc(note(m), d, 'square', duty) * env(d * SR, .002, d * .6) * .5
def song(bpm, bars, chords, fill, seed=1):
    beat = 60 / bpm; L = bars * 4 * beat; n = int(L * SR); buf = np.zeros(n + SR * 3)
    def put(x, t, g=1.):
        o = int(t * SR); buf[o:o + len(x)] += x * g
    fill(put, beat, chords)
    y = buf[:n].copy(); tail = buf[n:]; y[:len(tail)] += tail[:n]   # 尾音回卷，保证无缝循环
    return y
def menu_fill(put, b, ch):
    prog = [[50, 53, 57], [46, 50, 53], [41, 45, 48], [48, 52, 55]]   # Dm Bb F C
    for bar in range(16):
        c = prog[(bar // 2) % 4]; t0 = bar * 4 * b
        if bar % 2 == 0: put(padc([m + 12 for m in c], 8 * b, 1100), t0, .5)
        put(bassn(c[0] - 12, 2 * b, 300), t0, .35); put(bassn(c[0] - 12, 2 * b, 300), t0 + 2 * b, .3)
        for k in range(8):
            if (k + bar) % 3 == 0 or k in (0, 5): put(arpn(c[k % 3] + 24 + (12 if k == 5 else 0), b * .5, .5) , t0 + k * b * .5, .2)
        if bar >= 4: put(kick(), t0, .45); put(kick(), t0 + 2.5 * b, .3)
        if bar >= 8: put(snare() * .5, t0 + 2 * b, .25)
        for k in range(4): put(hat(), t0 + k * b + b * .5, .12 if bar >= 4 else 0)
    put(filt(N(16 * 4 * b), 'band', [200, 900]) * .05, 0, 1.)                    # 风声
def bell(m, d=1.6):
    f = note(m); x = osc(f, d, 'tri') * .6 + osc(f * 2.76, d) * .25 + osc(f * 5.4, d) * .1
    return x * env(d * SR, .002, d * .5)
def battle_fill(put, b, ch):
    # 阴沉压抑的战斗曲：D 小调、92 BPM，低音脉冲 + 心跳鼓 + 阴暗和声铺底 + 稀疏的诡异钟声
    prog = [[50, 53, 57], [46, 50, 53], [43, 46, 50], [45, 49, 52]]   # Dm Bb Gm A
    motif = [74, 75, 74, 70, 69, 70, 74, 72]
    for bar in range(16):
        c = prog[(bar // 2) % 4]; t0 = bar * 4 * b
        if bar % 2 == 0: put(padc([c[0], c[1], c[2], c[0] + 12], 8 * b, 900), t0, .42)
        put(padc([38, 45], 4 * b, 400), t0, .3)                                   # 低音持续音
        for k in range(8):
            acc = 1. if k % 4 == 0 else .55
            put(bassn(c[0] - 24 + (12 if k == 6 else 0), b * .45, 350, 1.8), t0 + k * b * .5, .34 * acc)
        put(kick(), t0, .62); put(kick(), t0 + .5 * b, .42)                       # 心跳
        put(kick(), t0 + 2 * b, .55); put(kick(), t0 + 2.5 * b, .35)
        if bar >= 4: put(snare() * .7, t0 + 3 * b, .3)
        for k in range(16):
            if k % 2 == 1 or bar >= 8: put(hat(), t0 + k * b * .25 + (.03 if k % 2 else 0), .07 + (.04 if k % 4 == 2 else 0))
        if bar % 4 == 3: [put(tom(f), t0 + 3 * b + k * b * .25, .35) for k, f in enumerate([140, 120, 100, 80])]
        if bar >= 4 and bar % 2 == 1:
            for k in range(2): put(reverb(bell(motif[(bar * 2 + k) % 8] - 12, 1.8), .8, .45), t0 + k * 2 * b + b, .16)
        if bar % 8 == 6: put(clank((420, 690, 1130), 1.2) * .8, t0 + 1.5 * b, .18)
    put(filt(N(16 * 4 * b), 'band', [150, 700]) * .06, 0, 1.)                      # 风声
def boss_fill(put, b, ch):
    prog = [40, 40, 41, 40, 40, 40, 43, 41]   # E 弗里几亚
    for bar in range(16):
        r = prog[bar % 8]; t0 = bar * 4 * b
        put(padc([r + 12, r + 15, r + 19], 4 * b, 900), t0, .3)
        for k in range(16):
            mm = r - 12 + ([0, 0, 12, 0, 1, 0, 12, 0][k % 8])
            put(bassn(mm, b * .23, 900, 3.), t0 + k * b * .25, .36)
        for k in range(8): put(kick(), t0 + k * b * .5, .62 if k % 2 == 0 else .4)
        put(snare(), t0 + b, .6); put(snare(), t0 + 3 * b, .6)
        for k in range(16): put(hat(), t0 + k * b * .25, .22)
        if bar % 4 == 3: [put(tom(f), t0 + 2 * b + k * b * .5, .45) for k, f in enumerate([180, 150, 120, 90])]
        if bar % 2 == 1:
            sire = osc(gl(note(r + 24), note(r + 25), 4 * b), 4 * b, 'saw') * adsr(4 * b * SR, .3, .2, .6, .6) * .5
            put(filt(sire, 'lp', 2500), t0, .14)
music = {'bgm_menu': song(76, 16, None, menu_fill), 'bgm_battle': song(92, 16, None, battle_fill), 'bgm_boss': song(144, 16, None, boss_fill)}
for k, v in music.items(): S[k] = norm(sat(v * 1.2, 1.3), .8)

# 精英「铁甲暴尸」暴怒咆哮：短促吸气 → 低沉怒吼（粗砺颤动）+ 次低音 → 低频冲击和气浪
# 用独立随机数，放在最后，不影响前面所有音效的随机噪声
def _rage_roar():
    R = np.random.default_rng(2024)
    def Nl(d): return R.uniform(-1, 1, int(d * SR))
    def grit(d, rate, depth):
        t = T(d); return 1 - depth * (.5 + .5 * np.sign(np.sin(2 * np.pi * rate * t + 3 * np.sin(2 * np.pi * 7 * t))))
    def blast(d, f0, f1, f2):
        n = int(d * SR); x = Nl(d); h = n // 3
        return np.concatenate([sweep_lp(x[:h], f0, f1), sweep_lp(x[h:], f1, f2)]) * adsr(n, .05, .2, .7, d * .5)
    d = 1.15; t = T(d); pitch = np.interp(t, [0, .3, d], [62, 82, 52])
    inh = filt(Nl(.2), 'band', [900, 3200]) * np.interp(T(.2), [0, .16, .2], [0, .5, 0])
    src = osc(pitch * (1 + .04 * np.sin(2 * np.pi * 4.5 * t)), d, 'saw') + Nl(d) * .28
    cr = sat(sum(filt(src, 'band', [fc * .8, fc * 1.25]) * g for fc, g in ((170, 1.), (400, .8), (900, .4), (1800, .12))) * 2.6, 3.)
    cr = filt(cr, 'lp', 2600) * grit(d, 22, .38) * adsr(int(d * SR), .05, .2, .9, .4)
    sub = osc(pitch * .5, d, 'sine') * adsr(int(d * SR), .06, .2, .8, .4) * .45
    return reverb(mix(inh, at(cr, .22), at(sub, .22), at(thud(48, .55, 220) * 1.4, .27), at(blast(.85, 180, 1800, 300) * .45, .27)), .7, .32)
S['rage_roar'] = fade(norm(_rage_roar(), .8))

def write_wav(path, x):
    d = (np.clip(x, -1, 1) * 32767).astype('<i2'); w = wave.open(path, 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(d.tobytes()); w.close()
os.makedirs(OUT + '/ogg', exist_ok=True); os.makedirs(OUT + '/mp3', exist_ok=True)
for k, v in S.items():
    wp = f'{OUT}/wav/{k}.wav'; write_wav(wp, v); big = k.startswith('bgm')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', wp, '-c:a', 'libvorbis', '-q:a', '1' if big else '2', f'{OUT}/ogg/{k}.ogg'], check=True)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', wp, '-c:a', 'libmp3lame', '-b:a', '56k' if big else '48k', f'{OUT}/mp3/{k}.mp3'], check=True)
print(len(S), 'sounds ->', OUT)
