"""Drawing kit for the ability concept boards (docs/Design/Formen & Elemente.md, user order 12.12.2026).

Concept sketches only, never imported into the game: a small top-down scene per idea (hero, enemies, the effect in
its phases), drawn in low resolution and scaled up without smoothing. Ground circles are squashed by SQ like the
tilted camera of the 3D levels; upright things (flames, crystals, pillars) grow towards the top of the picture.
"""
import math, random
import numpy as np
from PIL import Image, ImageDraw

W, H, SQ = 160, 100, .55
K = W / 240   # scenes are written in units of 240 x 150; figures keep their pixels, so they read larger
def C(r, g, b): return np.array((r, g, b), dtype=np.float32) / 255
# [core, light, body, shadow], the ramps of scripts/style_colors (wind plays the green ramp, darkness the violet one)
RAMP = {
    'steel': [C(255, 255, 255), C(230, 233, 238), C(174, 182, 194), C(94, 102, 114)],
    'fire': [C(255, 246, 216), C(255, 211, 106), C(255, 138, 42), C(184, 52, 26)],
    'ice': [C(244, 254, 255), C(191, 243, 255), C(95, 200, 240), C(42, 111, 176)],
    'bolt': [C(255, 255, 255), C(216, 236, 255), C(142, 195, 255), C(62, 95, 216)],
    'wind': [C(242, 255, 216), C(184, 242, 122), C(108, 203, 58), C(46, 122, 42)],
    'earth': [C(250, 232, 190), C(213, 174, 101), C(140, 104, 62), C(80, 60, 40)],
    'light': [C(255, 255, 240), C(255, 240, 176), C(255, 208, 112), C(176, 122, 32)],
    'dark': [C(255, 240, 255), C(231, 184, 255), C(176, 112, 255), C(90, 42, 168)],
}
INK = C(12, 14, 18)
WHITE = C(255, 255, 255)

HERO = ["...khhk....", "..khhhhk...", "..khffk....", "..kfffk..w.", ".kccccck.w.", "kcccgcckw..", "kcccgccwk..",
        "kccccck....", ".kcccck....", ".kdccdk....", "..kbkbk....", "..kbkbk...."]
FOE = ["k.....k..", "kk...kk..", "krkkkrk..", "krrrrrk..", "kyrryrk..", "krrrrrk..", "kmrrrmk..", ".krrrk...",
       ".kr.rk...", ".kk.kk..."]
BIG = ["kk.......kk..", "krk.....krk..", "krrkkkkkrrk..", "krrrrrrrrrk..", "kryyrrryyrk..", "krryrrryrrk..",
       "krrrrrrrrrk..", "kmrrkkkrrmk..", "kmrrrrrrrmk..", ".kmrrrrrmk...", ".krrrrrrrk...", ".krrk.krrk...",
       ".krrk.krrk...", ".kkkk.kkkk..."]
PAL = {'k': INK, 'h': C(214, 170, 84), 'f': C(240, 204, 168), 'c': C(72, 118, 190), 'd': C(44, 74, 132),
       'g': C(232, 196, 96), 'w': C(236, 240, 246), 'b': C(70, 52, 44), 'r': C(138, 56, 60), 'm': C(98, 36, 46),
       'y': C(255, 226, 120)}


class Scene:
    def __init__(s, seed=1):
        s.rnd = random.Random(seed)
        rs = np.random.RandomState(seed)
        def noise(a, b):
            low = rs.rand(a, b).astype(np.float32)
            return np.asarray(Image.fromarray((low * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC), dtype=np.float32) / 255
        n, n2, fine = noise(5, 8), noise(9, 14), rs.rand(H, W).astype(np.float32)
        v = .80 + .34 * n + .07 * (fine - .5)
        s.b = np.stack([v * 30 / 255, v * 42 / 255, v * 39 / 255], axis=2)
        moss = np.clip((n2 - .58) * 3, 0, 1)[..., None]
        s.b += moss * np.array((5, 13, 3), np.float32) / 255
        s.b = np.floor(s.b * 48) / 48 + 1 / 96   # a few flat tones, like painted tiles
        for _ in range(60):   # grass blades
            x, y = rs.randint(2, W - 2), rs.randint(3, H - 2)
            s.b[y, x] = s.b[y, x] * .7; s.b[y - 1, x] = s.b[y - 1, x] * 1.45 + .01
            if rs.rand() < .5: s.b[y - 1, x + 1] = s.b[y - 1, x + 1] * 1.3
        yy, xx = np.mgrid[0:H, 0:W]
        d = ((xx - W / 2) / (W * .62)) ** 2 + ((yy - H / 2) / (H * .62)) ** 2
        s.b *= np.clip(1.06 - .34 * d, .6, 1.06)[..., None]
        s.g = np.zeros((H, W, 3), np.float32)
        s.notes = []

    # ---------- raster ----------
    def _m(s, fn):
        m = Image.new('L', (W, H), 0); fn(ImageDraw.Draw(m)); return np.asarray(m, dtype=np.float32) / 255

    def _put(s, m, col, a=1., add=False):
        col = np.asarray(col, dtype=np.float32)
        if add: s.g += m[..., None] * col * a
        else: s.b = s.b * (1 - m[..., None] * a) + m[..., None] * col * a

    def disc(s, x, y, r, col, a=1., sq=SQ, add=False):
        x, y, r = x * K, y * K, r * K
        s._put(s._m(lambda d: d.ellipse([x - r, y - r * sq, x + r, y + r * sq], fill=255)), col, a, add)

    def ring(s, x, y, r, col, a=1., w=1, sq=SQ, add=False, a0=0, a1=360):
        x, y, r = x * K, y * K, r * K
        box = [x - r, y - r * sq, x + r, y + r * sq]
        s._put(s._m(lambda d: d.arc(box, a0, a1, fill=255, width=w)), col, a, add)

    def line(s, pts, col, a=1., w=1, add=False):
        pts = [(float(p[0]) * K, float(p[1]) * K) for p in pts]
        s._put(s._m(lambda d: d.line(pts, fill=255, width=w)), col, a, add)

    def poly(s, pts, col, a=1., add=False):
        pts = [(float(p[0]) * K, float(p[1]) * K) for p in pts]
        s._put(s._m(lambda d: d.polygon(pts, fill=255)), col, a, add)

    def rect(s, x0, y0, x1, y1, col, a=1., add=False):
        s._put(s._m(lambda d: d.rectangle([x0 * K, y0 * K, x1 * K, y1 * K], fill=255)), col, a, add)

    def px(s, x, y, col, a=1., n=1, add=False, raw=False):
        x, y = (int(x), int(y)) if raw else (int(round(x * K)), int(round(y * K)))
        if x < 0 or y < 0 or x + n > W or y + n > H: return
        col = np.asarray(col, dtype=np.float32)
        if add: s.g[y:y + n, x:x + n] += col * a
        else: s.b[y:y + n, x:x + n] = s.b[y:y + n, x:x + n] * (1 - a) + col * a

    def glow(s, x, y, r, col, a=.6, sq=1.):
        if r <= 0: return
        x, y, r = x * K, y * K, r * K
        x0, x1, y0, y1 = int(max(0, x - r)), int(min(W, x + r + 1)), int(max(0, y - r * sq)), int(min(H, y + r * sq + 1))
        if x1 <= x0 or y1 <= y0: return
        yy, xx = np.mgrid[y0:y1, x0:x1]
        d = np.sqrt((xx - x) ** 2 + ((yy - y) / sq) ** 2) / r
        s.g[y0:y1, x0:x1] += (np.clip(1 - d, 0, 1) ** 2)[..., None] * np.asarray(col, dtype=np.float32) * a

    def dark(s, x, y, r, a=.5, sq=SQ):
        x, y, r = x * K, y * K, r * K
        x0, x1, y0, y1 = int(max(0, x - r)), int(min(W, x + r + 1)), int(max(0, y - r * sq)), int(min(H, y + r * sq + 1))
        if x1 <= x0 or y1 <= y0: return
        yy, xx = np.mgrid[y0:y1, x0:x1]
        d = np.sqrt((xx - x) ** 2 + ((yy - y) / sq) ** 2) / r
        s.b[y0:y1, x0:x1] *= (1 - a * np.clip(1 - d, 0, 1) ** 1.2)[..., None]

    def spray(s, x, y, rx, ry, n, ramp, add=True, tones=(0, 1, 2), big=.3, a=1.):
        R = RAMP[ramp] if isinstance(ramp, str) else ramp
        for _ in range(n):
            ang, rad = s.rnd.uniform(0, math.tau), math.sqrt(s.rnd.random())
            s.px(x + math.cos(ang) * rad * rx, y + math.sin(ang) * rad * ry, R[s.rnd.choice(tones)], a * s.rnd.uniform(.6, 1),
                 2 if s.rnd.random() < big else 1, add)

    def trail(s, pts, ramp, n=3, spread=2, a=1., add=True, tones=(1, 2, 3)):
        """Loose pixels along a path, the 'swarm' behind something that flies."""
        R = RAMP[ramp] if isinstance(ramp, str) else ramp
        for i, p in enumerate(pts):
            k = i / max(1, len(pts) - 1)
            for _ in range(n):
                s.px(p[0] + s.rnd.uniform(-spread, spread), p[1] + s.rnd.uniform(-spread, spread), R[s.rnd.choice(tones)],
                     a * (.35 + .65 * k), 1 if s.rnd.random() < .7 else 2, add)

    # ---------- paths ----------
    @staticmethod
    def bez(p0, c, p1, n=18):
        return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * c[0] + t * t * p1[0], (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * c[1] + t * t * p1[1])
                for t in [i / n for i in range(n + 1)]]

    @staticmethod
    def lob(p0, p1, h, n=18):
        """Thrown path: straight on the ground, lifted by h in the middle."""
        return Scene.bez(p0, ((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2 - 2 * h), p1, n)

    @staticmethod
    def circ(x, y, r, n=24, a0=0., a1=360., sq=SQ):
        return [(x + math.cos(math.radians(a0 + (a1 - a0) * i / n)) * r, y + math.sin(math.radians(a0 + (a1 - a0) * i / n)) * r * sq)
                for i in range(n + 1)]

    def dash(s, pts, col=WHITE, a=.75, on=3, off=2, w=1):
        acc, draw, seg = 0., True, [pts[0]]
        for i in range(1, len(pts)):
            x0, y0 = pts[i - 1]; x1, y1 = pts[i]; L = math.hypot(x1 - x0, y1 - y0)
            if L <= 0: continue
            t = 0.
            while t < L:
                lim = on if draw else off
                step = min(lim - acc, L - t); t += step; acc += step
                p = (x0 + (x1 - x0) * t / L, y0 + (y1 - y0) * t / L)
                if draw: seg.append(p)
                if acc >= lim - 1e-6:
                    if draw and len(seg) > 1: s.line(seg, col, a, w)
                    draw = not draw; acc = 0.; seg = [p]
        if draw and len(seg) > 1: s.line(seg, col, a, w)

    def arrow(s, pts, col=WHITE, a=.8, head=4, solid=False):
        """Motion arrow (what moves where); not part of the effect."""
        if solid: s.line(pts, col, a)
        else: s.dash(pts, col, a)
        (x0, y0), (x1, y1) = pts[-2], pts[-1]
        k = 2
        while math.hypot(x1 - x0, y1 - y0) < 2 and k < len(pts): k += 1; x0, y0 = pts[-k]
        ang = math.atan2(y1 - y0, x1 - x0)
        for da in (2.6, -2.6):
            s.line([(x1, y1), (x1 + math.cos(ang + da) * head, y1 + math.sin(ang + da) * head)], col, a)

    def num(s, x, y, n): s.notes.append((x, y, str(n)))

    # ---------- figures ----------
    def sprite(s, rows, x, y, pal=PAL, flip=False, a=1., tint=None, tk=0.):
        h, w = len(rows), len(rows[0]); x0 = int(round(x * K - w / 2)); y0 = int(round(y * K - h + 1))
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch == '.': continue
                col = pal.get(ch, INK)
                if tint is not None and ch != 'k': col = col * (1 - tk) + tint * tk
                s.px(x0 + (w - 1 - i if flip else i), y0 + j, col, a, raw=True)

    def shadow(s, x, y, r=8, a=.5): s.dark(x, y + 1, r, a)

    def hero(s, x, y, flip=False, a=1.):
        s.shadow(x, y, 9); s.sprite(HERO, x + 1, y, flip=flip, a=a)

    def foe(s, x, y, st='', big=False, flip=False, a=1.):
        """st: b burning, i frozen, s slowed, z stunned, m marked, c cursed, d dead, g ghost (where it stood), h held."""
        rows = BIG if big else FOE; top = y - len(rows) / K - 1
        if 'g' in st:
            s.sprite(rows, x + 1, y, flip=flip, a=.28, tint=WHITE, tk=.6); return
        s.shadow(x, y, 12 if big else 8)
        tint, tk = None, 0.
        if 'i' in st: tint, tk = RAMP['ice'][1], .8
        elif 's' in st: tint, tk = RAMP['ice'][2], .45
        elif 'd' in st: tint, tk = C(70, 74, 82), .85
        elif 'c' in st: tint, tk = RAMP['dark'][3], .35
        elif 'b' in st: tint, tk = RAMP['fire'][2], .3
        elif 'x' in st: tint, tk = RAMP['dark'][2], .72   # shadow double
        s.sprite(rows, x + 1, y, flip=flip, a=a * (.55 if 'd' in st else 1), tint=tint, tk=tk)
        if 'i' in st:
            wd = 11 if big else 8
            s.poly([(x - wd, y + 2), (x - wd + 1, top + 3), (x - 1, top), (x + wd - 1, top + 2), (x + wd, y + 2)], RAMP['ice'][1], .32)
            s.line([(x - wd, y + 2), (x - wd + 1, top + 3), (x - 1, top), (x + wd - 1, top + 2), (x + wd, y + 2)], RAMP['ice'][0], .8)
            s.px(x - 2, top + 3, WHITE); s.px(x - 3, top + 4, WHITE)
        if 'b' in st: s.flame(x, top + 4, 7, 'fire'); s.glow(x, y - 5, 12, RAMP['fire'][2], .35)
        if 'z' in st:
            for k, dx in enumerate((-4, 0, 4)): s.px(x + dx, top - 1 - (k % 2) * 2, RAMP['bolt'][0], 1, 1); s.px(x + dx + 1, top - (k % 2) * 2, RAMP['light'][1])
            s.glow(x, top, 6, RAMP['bolt'][2], .5)
        if 'm' in st:
            s.line([(x, top - 5), (x + 3, top - 2), (x, top + 1), (x - 3, top - 2), (x, top - 5)], RAMP['light'][1]); s.px(x, top - 2, WHITE)
            s.glow(x, top - 2, 7, RAMP['light'][2], .5)
        if 'c' in st:
            s.poly([(x - 2, top), (x, top - 5), (x + 2, top)], RAMP['dark'][2]); s.px(x, top - 2, RAMP['dark'][0]); s.glow(x, top - 2, 7, RAMP['dark'][3], .7)
        if 'h' in st: s.ring(x, y, 9, WHITE, .5)

    def foes(s, pts, st='', **kw):
        for p in sorted(pts, key=lambda q: q[1]): s.foe(p[0], p[1], st, **kw)

    # ---------- pieces of the elements ----------
    def flame(s, x, y, h=8, ramp='fire', w=None, glow=True):
        R = RAMP[ramp]; w = w or max(2., h * .42)
        for k, (f, tone) in enumerate(((1., 3), (.72, 2), (.46, 1), (.22, 0))):
            hh, ww = h * f, w * f
            s.poly([(x - ww, y - hh * .25), (x - ww * .6, y - hh * .62), (x + s.rnd.uniform(-1, 1) * (k == 0), y - hh), (x + ww * .6, y - hh * .55),
                    (x + ww, y - hh * .25), (x + ww * .5, y), (x - ww * .5, y)], R[tone], .95)
        if glow: s.glow(x, y - h * .4, h * 1.5, R[2], .4)

    def fire_ground(s, x, y, r, ramp='fire', n=None, a=1.):
        """Burning ground: scorched disc, glow, low flames."""
        R = RAMP[ramp]; s.dark(x, y, r * 1.1, .45); s.disc(x, y, r, R[3], .35 * a); s.glow(x, y, r * 1.5, R[2], .35 * a, SQ + .15)
        for _ in range(n if n is not None else max(3, int(r * .7))):
            ang, rad = s.rnd.uniform(0, math.tau), math.sqrt(s.rnd.random()) * r
            s.flame(x + math.cos(ang) * rad, y + math.sin(ang) * rad * SQ + 1, s.rnd.uniform(3, 6), ramp, glow=False)

    def burst(s, x, y, r, ramp='fire', smoke=True, a=1.):
        R = RAMP[ramp]
        if smoke:
            for _ in range(6):
                ang = s.rnd.uniform(0, math.tau); s.disc(x + math.cos(ang) * r * .9, y + math.sin(ang) * r * .8, r * .34, C(34, 30, 34), .7, 1)
        s.glow(x, y, r * 2.4, R[2], .7 * a); s.disc(x, y, r, R[3], .9 * a, 1); s.disc(x, y, r * .8, R[2], a, 1)
        s.disc(x, y, r * .56, R[1], a, 1); s.disc(x, y, r * .3, R[0], a, 1)
        for _ in range(int(8 + r)):
            ang, rad = s.rnd.uniform(0, math.tau), s.rnd.uniform(r * .9, r * 1.7)
            s.px(x + math.cos(ang) * rad, y + math.sin(ang) * rad, R[s.rnd.choice((0, 1, 2))], 1, 1 if s.rnd.random() < .6 else 2, True)

    def shard(s, x, y, h=10, w=3, ramp='ice', lean=0.):
        R = RAMP[ramp]; tx = x + lean
        s.poly([(x - w, y), (tx, y - h), (x, y + 1)], R[1]); s.poly([(x, y + 1), (tx, y - h), (x + w, y)], R[2])
        s.line([(x - w, y), (tx, y - h)], R[0], .9); s.line([(x + w, y), (x, y + 1), (x - w, y)], R[3], .8); s.px(tx, y - h, WHITE)

    def crystals(s, x, y, n=3, h=10, ramp='ice', spread=5):
        for k in range(n):
            dx = (k - (n - 1) / 2) * spread
            s.shard(x + dx, y + (1 if k % 2 else 0), h * (1 if k == n // 2 else .65), 2.5, ramp, dx * .25)
        s.glow(x, y - h * .4, h * 1.2, RAMP[ramp][2], .25)

    def ice_ground(s, x, y, r, a=1.):
        R = RAMP['ice']; s.disc(x, y, r, R[3], .45 * a); s.disc(x, y, r * .82, R[2], .25 * a); s.ring(x, y, r, R[1], .7 * a)
        for _ in range(int(r * .5)):
            ang, rad = s.rnd.uniform(0, math.tau), math.sqrt(s.rnd.random()) * r * .8
            px, py = x + math.cos(ang) * rad, y + math.sin(ang) * rad * SQ
            s.line([(px - 2, py), (px + 2, py - 1)], R[0], .55)

    def rock(s, x, y, r=6, ramp='earth', sh=True):
        R = RAMP[ramp]
        if sh: s.shadow(x, y + r * .3, r * 1.3)
        pts = []
        for k in range(7):
            ang = math.tau * k / 7 + s.rnd.uniform(-.2, .2); rr = r * s.rnd.uniform(.8, 1.05)
            pts.append((x + math.cos(ang) * rr, y - r * .55 + math.sin(ang) * rr * .85))
        s.poly(pts, R[2]); s.poly([(p[0] * .5 + (x - r * .2) * .5, p[1] * .5 + (y - r * .9) * .5) for p in pts], R[1], .9)
        s.poly([(x - r * .8, y - r * .1), (x + r * .8, y - r * .1), (x + r * .5, y + r * .3), (x - r * .5, y + r * .3)], R[3], .9)
        s.line(pts + [pts[0]], INK, .8); s.px(x - r * .4, y - r * 1.0, R[0])

    def spike(s, x, y, h=12, w=3, ramp='earth', lean=0.):
        R = RAMP[ramp]; tx = x + lean
        s.poly([(x - w, y), (tx, y - h), (x, y + 1)], R[1]); s.poly([(x, y + 1), (tx, y - h), (x + w, y)], R[3])
        s.line([(x - w, y), (tx, y - h), (x + w, y)], INK, .7); s.px(tx, y - h + 1, R[0])

    def crack(s, pts, ramp='earth', w=2, hot=None):
        j = [(p[0] + s.rnd.uniform(-1.5, 1.5), p[1] + s.rnd.uniform(-1, 1)) for p in pts]; j[0], j[-1] = pts[0], pts[-1]
        s.line(j, INK, .95, w + 1); s.line([(p[0], p[1] - 1) for p in j], RAMP[ramp][2], .7)
        if hot: s.line(j, RAMP[hot][2], .9, max(1, w - 1)); [s.glow(p[0], p[1], 6, RAMP[hot][2], .3) for p in j]

    def pillar(s, x, y, w=5, ramp='light', top=0, a=1.):
        R = RAMP[ramp]
        s.rect(x - w, top, x + w, y, R[2], .22 * a, True); s.rect(x - w * .55, top, x + w * .55, y, R[1], .4 * a, True)
        s.rect(x - max(1, w * .2), top, x + max(1, w * .2), y, R[0], .8 * a, True)
        s.glow(x, y, w * 3.2, R[1], .8 * a, SQ + .1); s.ring(x, y, w * 2.2, R[1], .9 * a, add=True)

    def sigil(s, x, y, r=8, ramp='light', a=1., spokes=4):
        R = RAMP[ramp]; s.ring(x, y, r, R[1], a, add=True); s.ring(x, y, r * .6, R[2], a * .7, add=True)
        for k in range(spokes):
            ang = math.tau * k / spokes
            s.line([(x + math.cos(ang) * r * .6, y + math.sin(ang) * r * .6 * SQ), (x + math.cos(ang) * r, y + math.sin(ang) * r * SQ)], R[0], a, add=True)
        s.glow(x, y, r * 1.4, R[2], .3 * a, SQ + .1)

    def bolt(s, p0, p1, ramp='bolt', jag=5, w=1, forks=1, a=1.):
        R = RAMP[ramp]
        def path(a_, b_, j, depth):
            if depth == 0: return [a_, b_]
            mx, my = (a_[0] + b_[0]) / 2 + s.rnd.uniform(-j, j), (a_[1] + b_[1]) / 2 + s.rnd.uniform(-j, j)
            return path(a_, (mx, my), j * .55, depth - 1)[:-1] + path((mx, my), b_, j * .55, depth - 1)
        pts = path(p0, p1, jag, 3)
        s.line(pts, R[3], .55 * a, w + 2, True); s.line(pts, R[2], .8 * a, w + 1, True); s.line(pts, R[0], a, w)
        for _ in range(forks):
            q = pts[s.rnd.randrange(2, len(pts) - 1)]; ang = s.rnd.uniform(0, math.tau); L = s.rnd.uniform(5, 10)
            f = path(q, (q[0] + math.cos(ang) * L, q[1] + math.sin(ang) * L), 2, 2)
            s.line(f, R[2], .7 * a, 1, True); s.line(f, R[1], .8 * a)
        s.glow(p1[0], p1[1], 9, R[2], .6 * a); s.glow(p0[0], p0[1], 5, R[2], .3 * a)
        return pts

    def beam(s, p0, p1, w=3, ramp='light', a=1.):
        R = RAMP[ramp]
        s.line([p0, p1], R[3], .5 * a, w + 4, True); s.line([p0, p1], R[2], .8 * a, w + 2, True); s.line([p0, p1], R[1], a, w); s.line([p0, p1], R[0], a, max(1, w - 2))
        for t in (0, .25, .5, .75, 1): s.glow(p0[0] + (p1[0] - p0[0]) * t, p0[1] + (p1[1] - p0[1]) * t, w * 3.5, R[2], .3 * a)

    def chain(s, pts, ramp='steel', a=1., step=3):
        R = RAMP[ramp]; k = 0
        for i in range(1, len(pts)):
            x0, y0 = pts[i - 1]; x1, y1 = pts[i]; L = math.hypot(x1 - x0, y1 - y0); t = 0.
            while t < L:
                p = (x0 + (x1 - x0) * t / L, y0 + (y1 - y0) * t / L)
                if k % 2 == 0: s.px(p[0] - 1, p[1] - 1, R[3], a, 2); s.px(p[0] - 1, p[1] - 1, R[1], a)
                else: s.px(p[0], p[1], R[2], a)
                k += 1; t += step

    def orb(s, x, y, r=4, ramp='fire', a=1.):
        R = RAMP[ramp]; s.glow(x, y, r * 3, R[2], .6 * a)
        s.disc(x, y, r, R[3], a, 1); s.disc(x, y, r * .8, R[2], a, 1); s.disc(x - r * .1, y - r * .1, r * .5, R[1], a, 1); s.px(x - 1, y - 1, R[0], a)

    def blade(s, x, y, ang=0., L=7, ramp='steel', a=1.):
        R = RAMP[ramp]; c, sn = math.cos(math.radians(ang)), math.sin(math.radians(ang))
        s.line([(x - c * L, y - sn * L), (x + c * L, y + sn * L)], R[3], a, 3); s.line([(x - c * L, y - sn * L), (x + c * L, y + sn * L)], R[1], a)
        s.px(x + c * L, y + sn * L, R[0], a); s.glow(x, y, L * 1.6, R[2], .25 * a)

    def crescent(s, x, y, r=8, ang=0., ramp='wind', a=1., w=2, span=110):
        """Sickle: an arc open towards -ang (flies towards ang)."""
        R = RAMP[ramp]; pts = [(x + math.cos(math.radians(ang + t)) * r - math.cos(math.radians(ang)) * r * .6,
                                y + math.sin(math.radians(ang + t)) * r - math.sin(math.radians(ang)) * r * .6) for t in range(-span // 2, span // 2 + 1, 10)]
        s.line(pts, R[3], .6 * a, w + 2, True); s.line(pts, R[1], a, w); s.line(pts, R[0], a, max(1, w - 1))

    def swirl(s, x, y, r, ramp='wind', turns=1.6, a=1., sq=SQ, n=40, w=1, phase=0.):
        R = RAMP[ramp]; pts = []
        for i in range(n + 1):
            t = i / n; ang = phase + turns * math.tau * t; rr = r * (.15 + .85 * t)
            pts.append((x + math.cos(ang) * rr, y + math.sin(ang) * rr * sq))
        s.line(pts, R[2], .6 * a, w + 1, True); s.line(pts, R[1], a, w)

    def tornado(s, x, y, h=30, w=10, ramp='wind', a=1.):
        R = RAMP[ramp]
        for k in range(int(h / 3)):
            t = k / (h / 3); ww = w * (.25 + .75 * t); cx = x + math.sin(t * 5 + 1) * w * .18
            s.ring(cx, y - t * h, ww, R[2 if k % 2 else 1], (.9 - .3 * t) * a, 2 if k % 3 == 0 else 1, .32, a0=20 * k, a1=20 * k + 250)
        s.glow(x, y - h * .5, h * .8, R[2], .3 * a); s.spray(x, y - h * .4, w, h * .5, 14, ramp, a=a)

    def cloud(s, x, y, w=22, dark_=True):
        base, top = (C(44, 46, 60), C(86, 90, 112)) if dark_ else (C(150, 156, 170), C(220, 226, 236))
        for k in range(5):
            dx = (k - 2) * w * .22; r = w * (.3 if k in (0, 4) else .4)
            s.disc(x + dx, y + (2 if k in (0, 4) else 0), r, base, 1, .7); s.disc(x + dx - 1, y - 2 + (2 if k in (0, 4) else 0), r * .7, top, .9, .6)

    def puff(s, x, y, r=5, col=None, a=.6): s.disc(x, y, r, col if col is not None else C(60, 62, 70), a, .8)

    def soul(s, x, y, ramp='dark', a=1.):
        R = RAMP[ramp]; s.glow(x, y, 7, R[2], .7 * a); s.disc(x, y, 2.2, R[1], a, 1); s.px(x, y, R[0], a)
        s.line([(x, y + 2), (x - 1, y + 4), (x, y + 6)], R[2], .8 * a)

    def heal(s, x, y, n=4):
        for k in range(n):
            px, py = x + s.rnd.uniform(-7, 7), y - 6 - s.rnd.uniform(0, 14)
            s.line([(px - 1, py), (px + 1, py)], C(140, 255, 150), 1, 1, True); s.line([(px, py - 1), (px, py + 1)], C(140, 255, 150), 1, 1, True)
        s.glow(x, y - 8, 12, C(90, 230, 120), .35)

    def knock(s, x, y, ang, L=12, col=WHITE):
        """Short lines behind something that is thrown towards ang."""
        c, sn = math.cos(math.radians(ang)), math.sin(math.radians(ang))
        for off in (-3, 0, 3):
            ox, oy = -sn * off, c * off * SQ
            s.line([(x - c * 5 + ox, y - sn * 5 + oy - 4), (x - c * (5 + L * (1 if off == 0 else .6)) + ox, y - sn * (5 + L * (1 if off == 0 else .6)) + oy - 4)], col, .55)

    def cone(s, x, y, ang, spread, r, col, a=.3, add=False, n=14):
        pts = [(x, y)] + [(x + math.cos(math.radians(ang - spread / 2 + spread * i / n)) * r, y + math.sin(math.radians(ang - spread / 2 + spread * i / n)) * r * SQ)
                          for i in range(n + 1)]
        s.poly(pts, col, a, add)

    # ---------- output ----------
    def image(s, scale=3):
        g = s.g
        k = np.ones(3, np.float32) / 3
        soft = g.copy()
        for ax in (0, 1): soft = np.apply_along_axis(lambda v: np.convolve(v, k, mode='same'), ax, soft)
        out = np.clip(s.b + g * .7 + soft * .5, 0, 1)
        out = 1 - (1 - out) ** 1.0
        im = Image.fromarray((out * 255).astype(np.uint8)).resize((W * scale, H * scale), Image.NEAREST)
        return im


def seg(p0, p1, n=12, t0=0., t1=1.):
    return [(p0[0] + (p1[0] - p0[0]) * (t0 + (t1 - t0) * i / n), p0[1] + (p1[1] - p0[1]) * (t0 + (t1 - t0) * i / n)) for i in range(n + 1)]


def mid(p0, p1, t=.5): return (p0[0] + (p1[0] - p0[0]) * t, p0[1] + (p1[1] - p0[1]) * t)


def up(p, h=7): return (p[0], p[1] - h)


def spark(s, x, y, ramp='steel', r=4, a=1.):
    R = RAMP[ramp]
    s.line([(x - r, y), (x + r, y)], R[1], a, 1, True); s.line([(x, y - r), (x, y + r)], R[1], a, 1, True)
    s.line([(x - r * .5, y - r * .5), (x + r * .5, y + r * .5)], R[2], a * .8, 1, True); s.line([(x - r * .5, y + r * .5), (x + r * .5, y - r * .5)], R[2], a * .8, 1, True)
    s.px(x, y, R[0], a); s.glow(x, y, r * 2.2, R[2], .5 * a)


Scene.spark = spark


def dart(s, x, y, ang, L=6, w=1.6, ramp='ice', a=1.):
    """Slim pointed thing flying towards ang (icicle, needle, arrow, spear of light)."""
    R = RAMP[ramp]; c, sn = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    tip, tail = (x + c * L, y + sn * L), (x - c * L, y - sn * L); l, r = (x - sn * w, y + c * w), (x + sn * w, y - c * w)
    s.poly([tail, l, tip, r], R[2], a); s.line([tail, tip], R[1], a); s.px(tip[0], tip[1], R[0], a); s.glow(x, y, L * 1.4, R[2], .3 * a)


def wavy(p0, p1, amp=6, waves=3, n=30):
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]; L = math.hypot(dx, dy) or 1; nx, ny = -dy / L, dx / L
    return [(p0[0] + dx * i / n + nx * math.sin(i / n * waves * math.tau) * amp, p0[1] + dy * i / n + ny * math.sin(i / n * waves * math.tau) * amp) for i in range(n + 1)]


def moth(s, x, y, ramp='dark', r=5):
    R = RAMP[ramp]; s.glow(x, y, r * 2.4, R[3], .9)
    s.poly([(x, y), (x - r, y - r * .9), (x - r * 1.1, y + r * .4)], R[2]); s.poly([(x, y), (x + r, y - r * .9), (x + r * 1.1, y + r * .4)], R[2])
    s.poly([(x, y), (x - r * .6, y + r * .9), (x - r * .1, y + r * .5)], R[3]); s.poly([(x, y), (x + r * .6, y + r * .9), (x + r * .1, y + r * .5)], R[3])
    s.line([(x, y - r * .5), (x, y + r * .6)], R[0]); s.px(x - r * .6, y - r * .3, R[0]); s.px(x + r * .6, y - r * .3, R[0])


def glowline(s, pts, ramp, w=1, a=1.):
    R = RAMP[ramp]; s.line(pts, R[3], .5 * a, w + 2, True); s.line(pts, R[2], .7 * a, w + 1, True); s.line(pts, R[1], a, w)


def fly(s, pts, t, ramp, head='orb', r=3, n=2):
    """Something that has flown along pts up to t: faint path, swarm behind it, the head. Returns the head position."""
    k = max(1, int(round((len(pts) - 1) * t))); done = pts[:k + 1]
    s.line(done, RAMP[ramp][3], .45, 1, True); s.trail(done[max(0, k - 9):], ramp, n, 1.6)
    p = done[-1]; q = done[-2] if len(done) > 1 else p; ang = math.degrees(math.atan2(p[1] - q[1], p[0] - q[0]))
    if head == 'orb': s.orb(p[0], p[1], r, ramp)
    elif head == 'dart': dart(s, p[0], p[1], ang, r * 2, 1.6, ramp)
    elif head == 'blade': s.blade(p[0], p[1], ang, r * 2, ramp)
    elif head == 'rock': s.rock(p[0], p[1] + r * .5, r, ramp, sh=False)
    elif head == 'crescent': s.crescent(p[0], p[1], r * 2.4, ang, ramp)
    return p


Scene.dart, Scene.moth, Scene.glowline, Scene.fly = dart, moth, glowline, fly


def saw(s, x, y, r=7, ramp='steel'):
    R = RAMP[ramp]; s.glow(x, y, r * 2, R[2], .3)
    for k in range(10):
        ang = math.tau * k / 10; s.px(x + math.cos(ang) * (r + 1), y + math.sin(ang) * (r + 1), R[1], 1, 2)
    s.disc(x, y, r, R[3], 1, 1); s.disc(x, y, r - 1.5, R[2], 1, 1); s.disc(x, y, r * .35, R[3], 1, 1); s.px(x - r * .4, y - r * .5, R[0])


def hand(s, x, y, ramp='dark', h=10):
    R = RAMP[ramp]; s.glow(x, y - h * .5, h, R[3], .8)
    s.line([(x, y), (x, y - h * .6)], R[3], 1, 3); s.line([(x, y), (x, y - h * .6)], R[2], 1)
    for dx in (-3, 0, 3): s.line([(x + dx * .4, y - h * .6), (x + dx, y - h)], R[2], 1); s.px(x + dx, y - h, R[1])


def bat(s, x, y, ramp='dark', r=3):
    R = RAMP[ramp]; s.line([(x - r, y - r * .7), (x - r * .4, y), (x, y - r * .4), (x + r * .4, y), (x + r, y - r * .7)], R[2]); s.px(x, y, R[0]); s.glow(x, y, r * 2, R[3], .7)


def wall(s, p0, p1, h=12, ramp='earth', n=7, lean=0.):
    R = RAMP[ramp]
    for k in range(n):
        p = (p0[0] + (p1[0] - p0[0]) * (k + .5) / n, p0[1] + (p1[1] - p0[1]) * (k + .5) / n); w = math.hypot(p1[0] - p0[0], p1[1] - p0[1]) / n * .55 + 1
        hh = h * (.85 + .3 * ((k * 7) % 3) / 2)
        s.poly([(p[0] - w, p[1] + 2), (p[0] - w + lean, p[1] - hh), (p[0] + w + lean, p[1] - hh), (p[0] + w, p[1] + 2)], R[2])
        s.poly([(p[0] - w + lean, p[1] - hh), (p[0] + w + lean, p[1] - hh), (p[0] + w + lean - 2, p[1] - hh + 3), (p[0] - w + lean + 2, p[1] - hh + 3)], R[1])
        s.line([(p[0] - w, p[1] + 2), (p[0] - w + lean, p[1] - hh), (p[0] + w + lean, p[1] - hh), (p[0] + w, p[1] + 2)], INK, .8)
        s.line([(p[0] - w + 1, p[1] + 2), (p[0] + w - 1, p[1] + 2)], R[3])


def fan(o, ang, spread, r, n, sq=.8):
    return [(o[0] + math.cos(math.radians(ang - spread / 2 + spread * i / (n - 1))) * r, o[1] + math.sin(math.radians(ang - spread / 2 + spread * i / (n - 1))) * r * sq) for i in range(n)]


Scene.saw, Scene.hand, Scene.bat, Scene.wall = saw, hand, bat, wall


def sunk(s, x, y, rows=6, st='', big=False):
    """A foe that has sunk into the ground: only its upper part shows."""
    src = BIG if big else FOE
    s.sprite(src[:rows], x + 1, y, tint=RAMP['dark'][3] if 'c' in st else None, tk=.35 if 'c' in st else 0.)


def radial(c, r, n, a0=0., sq=SQ):
    return [(c[0] + math.cos(math.radians(a0 + 360 * i / n)) * r, c[1] + math.sin(math.radians(a0 + 360 * i / n)) * r * sq) for i in range(n)]


def wander(s, x, y, k=0):
    """Small looping arrow over a foe that has lost its way."""
    a0 = 40 + k * 90
    s.arrow([(x + math.cos(math.radians(a0 + t)) * 11, y - 8 + math.sin(math.radians(a0 + t)) * 7) for t in range(0, 260, 40)], WHITE, .75, 3)


Scene.sunk, Scene.wander = sunk, wander


# ---------- spirit animals (concept silhouettes; the real figures come from Codex) ----------
def _pad(rows):
    w = max(len(r) for r in rows); return [r.ljust(w, '.') for r in rows]


BIRD = _pad(["......33", ".....3223", "....32223", "...322223", "4.3222222333", "43222222221e23", ".4332222222211", "...433222333", ".....4433"])
RAVEN = _pad(["..33", ".3223", "3222e31", ".4333"])
OWL = _pad([".3.....3.", ".33...33.", "322333223", "32e232e23", "322212223", "322222223", ".3222223.", ".4322234.", "..43334..", "..1...1.."])
BEAR = _pad(["..33....33", ".3223333223", ".3222222223", ".32e2222e23", ".3222112223", "..32222223", ".3322222233", "332222222233", "322222222223",
             "322322223223", ".33222222233", "..32222223", "..3223.3223", "..4334.4334"])
BEAST = _pad(["..........3.3", ".........32223", "4........32e21", "43..3333332233", ".4333222222234", "..322222222234", "..3233...3323", "..34.4...34.4"])
STAG = _pad(["........3.3.3", ".........333", "..........3", ".........322", ".........32e21", "........3222", "4.33333322", "4322222222", ".322222223",
             ".322333323", ".32.....32", ".32.....32", ".44.....44"])
HORSE = STAG[3:]
GOLEM = _pad(["....33333", "...3222223", "...32e2e23", "...3222223", ".33322222333", "3222322232223", "3223322233223", "3223222223223", "322.32223.223",
              "333.32223.333", "333.32323.333", "....323.323", "....323.323", "...4444.4444"])
TURTLE = _pad([".....333333", "...3322222233", "..322232232223", ".32223222232223", ".322222222222233", "3333333333333e21", ".322.......322", ".322.......322",
               ".444.......444"])
WORM = _pad(["..41114", ".4133314", ".4333334", ".3222223", ".3222223", ".3232323", ".3222223", ".3222223", ".3232323", ".3222223", ".3222223"])
LION = _pad(["..........3333", ".........322223", "........32222223", "4.......3222e221", "43......32222233", ".433333332222233", "..3222222222223", "..322222222233",
             "..3223....3223", "..3443....3443"])
CRANE = _pad(["......33", ".....3e21", ".....33", ".....3", "....33", "..33223", ".3222223", "32222223", ".3322233", "...3.3", "...3.3", "...3.3", "..33.33"])
WHALE = _pad(["..................33", ".......33333333...323", "....33322222222333.3223", "..3322222222222222333223", ".32e22222222222222222223",
               "322222222222222222223223", ".3222222222222222233.33", "..33322222222223333", ".....3333333333"])
TOAD = _pad(["..33...33", ".3e23.32e3", "32222322223", "32222222223", "32212222123", ".322222223", "33.33333.33"])
SPIDER = _pad(["3..3...3..3", ".3..3.3..3", "..3.333.3", "...32e23", "33322223333", "...32223", "..3.333.3", ".3..3.3..3", "3..3...3..3"])


def beast(s, rows, x, y, ramp='steel', flip=False, a=1., glow=.5, sh=True, air=0, z=1):
    """Animal made of its element: ramp tones with a dark outline; air lifts it off its shadow; z enlarges it in whole pixels."""
    if z > 1: rows = [''.join(ch * z for ch in r) for r in rows for _ in range(z)]
    R = RAMP[ramp]; h, w = len(rows), len(rows[0]); x0 = int(round(x * K - w / 2)); y0 = int(round((y - air) * K - h + 1))
    pal = {'1': R[0], '2': R[1], '3': R[2], '4': R[3], 'e': WHITE}
    if sh: s.dark(x, y + 1, w * .55 / K, .5 if not air else .35)
    cells = {(w - 1 - i if flip else i, j): ch for j, row in enumerate(rows) for i, ch in enumerate(row) if ch != '.'}
    for (i, j) in cells:
        for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (i + di, j + dj) not in cells: s.px(x0 + i + di, y0 + j + dj, INK, .85 * a, raw=True)
    for (i, j), ch in cells.items(): s.px(x0 + i, y0 + j, pal[ch], a, raw=True)
    if glow: s.glow(x, y - air - h / K * .5, max(w, h) / K * .9, R[2], glow * a)


Scene.beast = beast


# ---------- passive forms: small companions and helpers around the hero ----------
LIZARD = _pad(["........33", "4.33333322e1", ".4322222233", "..3.3..3.3"])
WEASEL = _pad(["..........33", "43.......32e1", ".433333332233", "..3222222223", "..3.3....3.3"])
SNAIL = _pad(["....333....1.1", "..3322233..3.3", ".322122223.333", ".3212212232e23", "433333333322223"])
BEETLE = _pad(["1.....1", ".3.333.3", "..32223", "332212233", "..32223", ".3.333.3"])
CAT = _pad(["4.........3.3", "4........32223", ".4.......32e21", ".4333333332233", "..3222222223", "..3.3....3.3"])
IMP = _pad(["3.....3", ".33333", ".3e3e3", ".32223", "33222233", ".32223", ".3...3"])
RED = C(255, 100, 100)


def cast(s, groups, hero=None, **kw):
    """Foes (lists of points with one state each) and the hero in depth order."""
    L = sorted([(p, st) for pts, st in groups for p in pts], key=lambda q: q[0][1]); done = hero is None
    for p, st in L:
        if not done and p[1] > hero[1]: s.hero(*hero, **kw); done = True
        s.foe(p[0], p[1], st)
    if not done: s.hero(*hero, **kw)


def bubble(s, x, y, r=14, ramp='steel', a=1., a0=0, a1=360):
    """Shield around the hero: an upright oval."""
    R = RAMP[ramp]; cy = y - 8
    s.disc(x, cy, r, R[2], .16 * a, 1.1, True); s.ring(x, cy, r, R[3], .7 * a, 3, 1.1, True, a0, a1); s.ring(x, cy, r, R[1], a, 1, 1.1, False, a0, a1)
    s.ring(x, cy, r - 2, R[0], .9 * a, 1, 1.1, False, 200, 290); s.glow(x, cy, r * 1.6, R[2], .35 * a)


def shieldlet(s, x, y, ramp='steel', k=1.):
    R = RAMP[ramp]; P = [(x - 4 * k, y - 5 * k), (x + 4 * k, y - 5 * k), (x + 4 * k, y + 1 * k), (x, y + 6 * k), (x - 4 * k, y + 1 * k)]
    s.poly(P, R[2]); s.line(P + [P[0]], INK, .9); s.line([(x - 2 * k, y - 3 * k), (x - 2 * k, y + 1 * k)], R[0]); s.glow(x, y, 9 * k, R[2], .3)


def roll(s, a, b, h=10, ghost=True, hero=True):
    """Dodge roll from a to b: a faint hero where it began, a dashed hop, the hero where it ended."""
    if ghost: s.sprite(HERO, a[0] + 1, a[1], a=.3, tint=WHITE, tk=.5)
    s.dash(Scene.lob(up(a, 6), up(b, 6), h, 14), WHITE, .7)
    if hero: s.hero(*b)


def statue(s, x, y, ramp, a=.9):
    """The hero as a figure of an element (an image left behind, a double)."""
    s.shadow(x, y, 9); s.sprite(HERO, x + 1, y, a=a, tint=RAMP[ramp][1], tk=.8); s.glow(x, y - 8, 14, RAMP[ramp][2], .5)


def hit(s, x, y):
    """An enemy blow landing here."""
    s.line([(x - 4, y - 4), (x + 4, y + 4)], RED, 1, 2); s.line([(x - 4, y + 4), (x + 4, y - 4)], RED, 1, 2); s.glow(x, y, 8, C(255, 60, 60), .5)


def shot(s, p0, p1, t=.7):
    """An enemy projectile on its way from p0 to p1; returns where it is."""
    pts = seg(p0, p1, 12); k = int(round(12 * t)); s.dash(pts[:k + 1], RED, .7, 2, 2); q = pts[k]
    s.disc(q[0], q[1], 2.2, RED, 1, 1); s.glow(q[0], q[1], 6, C(255, 60, 60), .6); return q
