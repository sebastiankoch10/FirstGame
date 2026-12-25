"""New materials of the temple's terraces (Claude, 25.12.2026, world rule WR5): glazed roof tiles, hewn blocks, the
carved frieze, ivy, the stone that glows, water that falls and water that stands. The older materials of the temple
are painted in materialien_gemalt.py.

  "C:/Program Files/Python310/python.exe" FirstGame_ArtPack/world3d/tempel/quellen/materialien_terrassen.py [NAME ...]
"""
import importlib.util
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('mat_wald', ROOT.parent / 'level1/quellen/materialien_wald_gemalt.py')
f = importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)
mb = f.mb
mb.OUT = ROOT / 'materialien'
S, XX, YY = f.S, mb.XX, mb.YY
fbm, smooth, save, mix = mb.fbm, mb.smooth, mb.save, mb.mix


def tempelquader():
    """Large blocks of honey-coloured limestone: worn arrises, rain streaks, moss where water stands in a joint."""
    sid, lx, ly, sw, sh, n = mb.courses(301, 92, 126, 140, 250)
    cols = mb.tone((172, 154, 122), 13, 0, 303, n)
    big, mid, fine = fbm(4, 5, 305), fbm(22, 4, 306), fbm(130, 2, 307)
    wob = (fbm(26, 3, 308) - .5) * 9
    dist = np.minimum(np.minimum(lx, sw - lx), np.minimum(ly, sh - ly)) + wob
    h = smooth(0, 13, dist) * 8 + mid * 7 + fine * 1.6 - smooth(.62, .74, fbm(46, 3, 309)) * 4
    base = cols[sid] * (.78 + .4 * big)[..., None]
    base = base * mb.relief(h, .55)[..., None]
    streak = smooth(.52, .8, fbm(40, 2, 310) * .5 + mb.stretched(5, 70, 311, 1) * .55)
    base = mix(base, (108, 104, 96), streak * .35)
    base = mix(base, (66, 58, 50), (1 - smooth(1.5, 5.0, dist)) * .85)
    moss = smooth(.56, .7, fbm(5, 4, 312)) * (1 - smooth(4, 26, dist)) + smooth(.68, .76, fbm(9, 5, 313)) * .7
    base = mix(base, np.stack([86 + 46 * mid, 104 + 50 * mid, 52 + 20 * mid], -1), np.clip(moss, 0, .85))
    save('tempelquader', base)


def dachziegel():
    """Glazed barrel tiles, turquoise and sea green, a few baked darker; v runs down the roof."""
    cols, rows = 16, 14
    w, r = S / cols, S / rows
    col, row = np.floor(XX / w), np.floor(YY / r)
    lx, ly = (XX - col * w) / w, (YY - row * r) / r
    tint = mb.tone((44, 104, 100), 13, 0, 321, cols * rows)[(row * cols + col).astype(np.int32)]
    rng = np.random.default_rng(322)
    odd = rng.random(cols * rows)[(row * cols + col).astype(np.int32)]
    tint = np.where((odd < .07)[..., None], tint * .62 + np.array((34, 26, 20)), tint)
    x = (lx - .5) * 2
    round_ = np.sqrt(np.clip(1 - x * x, 0, 1))
    v = .42 + .72 * round_
    lip = smooth(.8, .97, ly)
    v = v * (.8 + .32 * ly) + .26 * lip * round_
    v = v * (1 - .55 * (1 - smooth(0, .10, ly)))
    base = tint * v[..., None]
    shine = np.exp(-((x + .34) / .13) ** 2) * (.35 + .65 * smooth(.35, .7, fbm(12, 3, 323)))
    base = base + np.array((110, 128, 116)) * (shine * .4)[..., None]
    base = mix(base, (16, 40, 42), 1 - smooth(.02, .09, np.minimum(lx, 1 - lx)))
    moss = smooth(.62, .74, fbm(6, 5, 324)) * .75
    base = mix(base, np.stack([78 + 50 * fbm(60, 2, 325), 100 + 50 * fbm(60, 2, 325), 48 + 20 * fbm(60, 2, 326)], -1), moss)
    save('dachziegel', base)


def fries():
    """Four carved bands of 4 m x 1 m: birds in flight, waves, stars of the seal, the spiral of the water."""
    big = Image.new('L', (S * 2, S * 2), 0)
    dr = ImageDraw.Draw(big)
    B = S // 2                                               # height of a band at double size

    def line(pts, wd):
        dr.line(pts, fill=255, width=wd, joint='curve')
        for p in (pts[0], pts[-1]):
            dr.ellipse([p[0] - wd / 2, p[1] - wd / 2, p[0] + wd / 2, p[1] + wd / 2], fill=255)
    for i in range(4):                                        # birds: a drop of a body, two wings of feathers, a tail
        cx, cy = B * (i + .5), B * .52
        dr.ellipse([cx - 34, cy - 92, cx + 34, cy + 96], fill=255)
        dr.ellipse([cx - 24, cy - 134, cx + 24, cy - 78], fill=255)
        dr.polygon([(cx + 16, cy - 118), (cx + 52, cy - 104), (cx + 16, cy - 96)], fill=255)
        for s in (-1, 1):
            for k in range(6):
                a = -.62 + k * .24
                line([(cx + s * 30, cy - 50 + k * 14), (cx + s * (30 + (212 - k * 20) * math.cos(a)), cy - 50 + k * 14 + (212 - k * 20) * math.sin(a) * .8)], 20 - k)
        for k in (-1, 0, 1):
            line([(cx, cy + 84), (cx + k * 36, cy + 168)], 18)
    for i in range(8):                                        # waves that roll
        x0, y0 = i * B / 2, B * 1.5
        pts = []
        for t in range(26):
            a = math.pi * 1.05 - t * .27
            q = 92 * (1 - t / 31)
            pts.append((x0 + B * .27 + q * math.cos(a), y0 + 8 - q * math.sin(a)))
        for off in (-S * 2, 0, S * 2):
            line([(p[0] + off, p[1]) for p in pts], 20)
            line([(x0 + off - 6, y0 + 122), (x0 + off + B / 2 + 6, y0 + 122)], 18)
            line([(x0 + off - 6, y0 - 140), (x0 + off + B / 2 + 6, y0 - 140)], 14)
    for i in range(4):                                        # the star of the seal in its rings
        cx, cy = B * (i + .5), B * 2.5
        for q, wd in ((206, 14), (170, 9)):
            dr.arc([cx - q, cy - q, cx + q, cy + q], 20, 160, fill=255, width=wd)
            dr.arc([cx - q, cy - q, cx + q, cy + q], 200, 340, fill=255, width=wd)
        pts = [(cx + (168 if k % 2 == 0 else 50) * (1.0 if k % 4 == 0 else .82) * math.sin(k * math.pi / 4),
                cy - (168 if k % 2 == 0 else 50) * math.cos(k * math.pi / 4)) for k in range(8)]
        dr.polygon(pts, fill=255)
        dr.polygon([(cx + (p[0] - cx) * .5, cy + (p[1] - cy) * .5) for p in pts], fill=90)
    for i in range(8):                                        # a square meander
        x0, y0, q = i * B / 2, B * 3.5, B / 2
        P = [(0, 110), (0, -110), (.8, -110), (.8, 60), (.3, 60), (.3, -30), (.55, -30)]
        line([(x0 + q * a, y0 + b) for a, b in P], 24)
        line([(x0 - 4, y0 + 110), (x0 + 4, y0 + 110)], 24)
        line([(x0, y0 + 160), (x0 + q, y0 + 160)], 16)
        line([(x0, y0 - 160), (x0 + q, y0 - 160)], 16)
    h = np.asarray(big.filter(ImageFilter.GaussianBlur(4)).resize((S, S), Image.Resampling.LANCZOS)).astype(np.float32) / 255
    worn = smooth(.6, .74, fbm(10, 4, 331)) * .75
    h = h * (1 - worn)
    g = fbm(5, 5, 332)
    base = np.stack([c * (.74 + .3 * g + .1 * (fbm(110, 2, 333) - .5)) for c in (164, 146, 116)], -1)
    base = mix(base, (92, 84, 74), (1 - h) * .5)
    base = base * mb.relief(h * 9 + fbm(28, 3, 334) * 4, .8)[..., None]
    inlay = h * smooth(.44, .66, fbm(7, 3, 335)) * .55                 # what is left of the turquoise paint
    base = mix(base, (62, 132, 126), inlay)
    base = mix(base, (96, 112, 60), smooth(.64, .76, fbm(6, 5, 336)) * .55)
    save('fries', base)


def efeu_blatt():
    """A curtain of ivy that hangs over an edge: thick above, single strands below."""
    rng = np.random.default_rng(341)
    im, dr = f.sheet()
    D = S * 2
    cols = [(38, 74, 42), (56, 100, 50), (82, 130, 60), (122, 160, 76)]
    items = []
    for _ in range(26):
        x, l = rng.uniform(.06, .94) * D, D * rng.uniform(.3, .97)
        y, dx = 0.0, rng.normal(0, .12)
        pts = [(x, y)]
        while y < l:
            y += 20
            x += dx * 20 + rng.normal(0, 3)
            pts.append((x, y))
            for s in (-1, 1):
                if rng.random() < .8:
                    items.append((y + rng.normal(0, 30), x + s * rng.uniform(14, 46), 1 - y / l))
        dr.line(pts, fill=(62, 50, 34, 255), width=8)
    items.sort(key=lambda e: -e[0])
    for y, x, k in items:
        c = np.array(cols[int(min(3, max(0, rng.normal(1.7, .9))))], np.float32)
        f.leaf(dr, x, y, rng.normal(math.pi / 2, .7), rng.uniform(46, 74) * (.7 + .4 * k), 50, c, 0)
    f.done('efeu_blatt', im)


def grashalme():
    """A tuft of long grass with a few white blossoms, for the joints and the edges of the terraces."""
    rng = np.random.default_rng(345)
    im, dr = f.sheet()
    D = S * 2
    cols = [(52, 78, 36), (78, 108, 44), (112, 142, 58), (154, 172, 84)]
    for i in range(150):
        x, k = D * (.5 + rng.normal(0, .11)), i / 150
        a, l = -math.pi / 2 + (x / D - .5) * 2.6 + rng.normal(0, .16), D * rng.uniform(.4, .92) * (1 - .3 * k)
        c = tuple(int(v * rng.uniform(.85, 1.1)) for v in cols[min(3, int(k * 4 * rng.uniform(.5, 1.1)))])
        pts, w = [(x, D)], rng.uniform(13, 22)
        for _ in range(12):
            pts.append((pts[-1][0] + math.cos(a) * l / 12, pts[-1][1] + math.sin(a) * l / 12))
            a += (1 if a > -math.pi / 2 else -1) * rng.uniform(.02, .07)
        for j in range(12):
            dr.line([pts[j], pts[j + 1]], fill=c + (255,), width=max(3, int(w * (1 - j / 12.5))))
        if i > 130:
            for q in range(5):
                f.leaf(dr, pts[-1][0] + 15 * math.cos(q * 1.257), pts[-1][1] + 15 * math.sin(q * 1.257), q * 1.257, 34, 26, (236, 232, 210))
    f.done('grashalme', im)


def leuchtstein():
    """Turquoise stone of the old signs: dull in the day, its veins glow."""
    a, b = fbm(5, 4, 351), fbm(9, 4, 352)
    vein = np.clip(1 - np.abs(a - .5) * 14, 0, 1) + np.clip(1 - np.abs(b - .5) * 18, 0, 1) * .6
    base = np.stack([40 + 30 * b, 120 + 60 * a, 122 + 50 * a], -1)
    glow = np.stack([60 * vein + 14, 215 * vein + 80, 200 * vein + 78], -1)
    save('leuchtstein', base, glow=np.clip(glow, 0, 255))


def wasser():
    """Only a mean colour: temple_water.gdshader paints what falls and what stands."""
    g = fbm(6, 4, 361)
    for name in ('wasserfall', 'wasserspiegel'):
        save(name, np.stack([120 + 60 * g, 180 + 40 * g, 190 + 40 * g], -1))


if __name__ == '__main__':
    todo = sys.argv[1:] or ['tempelquader', 'dachziegel', 'fries', 'efeu_blatt', 'grashalme', 'leuchtstein', 'wasser']
    for t in todo:
        globals()[t]()
        print(t)
