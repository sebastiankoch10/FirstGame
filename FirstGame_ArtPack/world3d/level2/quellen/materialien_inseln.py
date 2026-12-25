"""Materials of the islands of the sunken temple (Claude, 25.12.2026, world rule WR5): sand, worn paving and turf of the
islands, pale stone and copper roofs of the drowned city, coral trees, reeds, water lilies, glass that glows.

  "C:/Program Files/Python310/python.exe" FirstGame_ArtPack/world3d/level2/quellen/materialien_inseln.py [NAME ...]
"""
import importlib.util
import math
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('mat_wald', ROOT.parent / 'level1/quellen/materialien_wald_gemalt.py')
f = importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)
mb = f.mb
mb.OUT = ROOT / 'materialien'
S, XX, YY = f.S, mb.XX, mb.YY
fbm, smooth, save, mix = mb.fbm, mb.smooth, mb.save, mb.mix


def ripple(waves, seed, bend):
    ph = YY / S * waves + (fbm(3, 3, seed) - .5) * bend + (fbm(9, 2, seed + 1) - .5) * bend * .22
    return .5 + .5 * np.sin(math.tau * ph)


def shells(base, seed, n, sizes=(4, 9)):
    """Small shells and pebbles strewn over a ground."""
    rng = np.random.default_rng(seed)
    for _ in range(n):
        x, y, r = rng.uniform(0, S), rng.uniform(0, S), rng.uniform(*sizes)
        dx, dy = (XX - x + S / 2) % S - S / 2, (YY - y + S / 2) % S - S / 2
        a, k = rng.uniform(0, math.tau), rng.uniform(.55, .95)
        u, v = dx * math.cos(a) + dy * math.sin(a), (-dx * math.sin(a) + dy * math.cos(a)) / k
        d = np.sqrt(u * u + v * v) / r
        c = np.array([(238, 226, 206), (222, 178, 160), (150, 146, 138), (196, 188, 172)][int(rng.integers(4))], np.float32)
        shade = 1.06 - .32 * np.clip((u + v) / r, -1, 1)
        base = mix(base, (70, 62, 52), np.clip(1 - np.sqrt((u - 2) ** 2 + (v - 3) ** 2) / r, 0, 1) * .5)
        base = mix(base, c * shade[..., None], (1 - smooth(.85, 1.0, d)))
    return base


def inselsand():
    """Pale sand with calm ripples, damp hollows, a few shells: the shores and the ground of the shallows."""
    r, g = ripple(15, 401, 3.2), fbm(4, 5, 403)
    base = np.stack([c * (.86 + .22 * g + .05 * (fbm(170, 2, 404) - .5)) for c in (206, 188, 152)], -1)
    base = base * mb.relief(r * 5 + fbm(40, 3, 405) * 3, .55)[..., None]
    base = mix(base, (142, 132, 110), smooth(.6, .78, fbm(5, 4, 406)) * .5)
    save('inselsand', shells(base, 407, 46))


def inselpflaster():
    """Paving of the ways: pale worn slabs, sand and moss in the joints, some sunk."""
    sid, lx, ly, sw, sh, n = mb.courses(411, 96, 132, 96, 210)
    cols = mb.tone((186, 182, 164), 15, 0, 412, n)
    big, mid = fbm(5, 5, 413), fbm(24, 4, 414)
    dist = np.minimum(np.minimum(lx, sw - lx), np.minimum(ly, sh - ly)) + (fbm(30, 3, 415) - .5) * 14
    h = smooth(0, 11, dist) * 8 + mid * 6 + fbm(120, 2, 416) * 1.6
    sunk = np.random.default_rng(417).random(n)[sid]
    base = cols[sid] * (.8 + .36 * big)[..., None] * np.where(sunk < .16, .82, 1.0)[..., None]
    base = base * mb.relief(h, .55)[..., None]
    base = mix(base, (150, 134, 104), (1 - smooth(1.5, 6, dist)) * .9)
    base = mix(base, (176, 158, 124), smooth(.6, .74, fbm(6, 4, 418)) * .75)
    base = mix(base, np.stack([92 + 40 * mid, 116 + 44 * mid, 70 + 22 * mid], -1), smooth(.58, .7, fbm(7, 4, 419)) * (1 - smooth(3, 22, dist)) * .9)
    save('inselpflaster', base)


def inselgras():
    """Low turf by the sea: short blades in soft tussocks, clover, a few white and pink flowers."""
    rng = np.random.default_rng(421)
    im, dr = f.sheet()
    D = S * 2
    g = fbm(5, 4, 422)
    cols = [(56, 88, 52), (78, 114, 58), (108, 142, 70), (146, 170, 92)]
    items = sorted(((rng.uniform(0, D), rng.uniform(0, D)) for _ in range(15000)), key=lambda e: e[1])
    for x, y in items:
        k = g[int(y / 2) % S, int(x / 2) % S] * 3.6 + rng.normal(0, .5)
        c = tuple(int(v) for v in np.array(cols[int(min(3, max(0, k)))]) * rng.uniform(.88, 1.1))
        a, l = -math.pi / 2 + rng.normal(0, .5), rng.uniform(26, 52)
        for ox in (0, -D, D) if x < 60 or x > D - 60 else (0,):
            for oy in (0, D) if y < 60 else (0,):
                dr.line([(x + ox, y + oy), (x + ox + math.cos(a) * l, y + oy + math.sin(a) * l)], fill=c + (255,), width=7)
    for _ in range(70):
        x, y = rng.uniform(40, D - 40), rng.uniform(40, D - 40)
        c = (238, 232, 220) if rng.random() < .6 else (232, 164, 176)
        for q in range(5):
            f.leaf(dr, x + 8 * math.cos(q * 1.257), y + 8 * math.sin(q * 1.257), q * 1.257, 15, 13, c)
    from PIL import Image
    a = np.asarray(im.resize((S, S), Image.Resampling.LANCZOS)).astype(np.float32)
    t = a[..., 3:] / 255
    save('inselgras', a[..., :3] * t + np.array((50, 74, 44), np.float32) * (1 - t))


def muschelkies():
    """Where the sea washes: pebbles and broken shells in wet sand."""
    g = fbm(6, 4, 431)
    base = np.stack([c * (.8 + .3 * g) for c in (172, 158, 130)], -1) * mb.relief(fbm(60, 3, 432) * 7, .6)[..., None]
    save('muschelkies', shells(shells(base, 433, 300, (6, 15)), 434, 180, (4, 9)))


def inselstein():
    """Blocks of the drowned city: pale limestone, green and rust where the sea stood on it."""
    sid, lx, ly, sw, sh, n = mb.courses(441, 100, 132, 150, 260)
    cols = mb.tone((190, 186, 170), 13, 0, 442, n)
    big, mid = fbm(4, 5, 443), fbm(22, 4, 444)
    dist = np.minimum(np.minimum(lx, sw - lx), np.minimum(ly, sh - ly)) + (fbm(26, 3, 445) - .5) * 10
    h = smooth(0, 13, dist) * 8 + mid * 7 + fbm(130, 2, 446) * 1.6 - smooth(.62, .74, fbm(46, 3, 447)) * 4
    base = cols[sid] * (.78 + .38 * big)[..., None] * mb.relief(h, .55)[..., None]
    base = mix(base, (104, 132, 122), smooth(.5, .74, fbm(36, 2, 448) * .5 + mb.stretched(5, 60, 449, 1) * .55) * .5)
    base = mix(base, (150, 112, 82), smooth(.66, .78, fbm(8, 4, 450)) * .4)
    base = mix(base, (74, 76, 70), (1 - smooth(1.5, 5, dist)) * .8)
    save('inselstein', base)


def riffstein():
    """The flanks of the islands: layered rock full of holes, coral crusts in rose and ochre."""
    a, b = mb.stretched(6, 26, 461, 0), fbm(9, 5, 462)
    lay = np.abs(((YY / S * 9 + (b - .5) * 1.4) % 1) - .5) * 2
    pit = smooth(.62, .72, fbm(30, 3, 463))
    h = lay * 9 + a * 10 + b * 10 - pit * 8
    base = np.stack([c * (.7 + .36 * b + .16 * a) for c in (142, 136, 122)], -1) * mb.relief(h, .6)[..., None]
    base = mix(base, (52, 60, 60), pit * .6)
    for c, s in (((186, 112, 116), 464), ((176, 146, 84), 465), ((84, 122, 104), 466)):
        base = mix(base, np.array(c) * (.8 + .4 * fbm(70, 2, s + 9))[..., None], smooth(.62, .72, fbm(7, 4, s)) * .7)
    save('riffstein', base)


def kupferdach():
    """Roofs of the temple: rows of scales of old copper, green, brown at their edges; v runs down the roof."""
    cols, rows = 12, 16
    w, r = S / cols, S / rows
    row = np.floor(YY / r)
    x = XX + (row % 2) * w / 2
    col = np.floor(x / w) % cols
    lx, ly = (x % w) / w - .5, (YY % r) / r
    edge = ly - (.62 + .36 * np.sqrt(np.clip(1 - (lx * 2) ** 2, 0, 1)))
    under = edge > 0                                                      # the scale of the next row shows below the rounded end
    i = ((row * cols + col) + under * 7).astype(np.int32) % (cols * rows)
    tint = mb.tone((98, 142, 126), 15, 0, 471, cols * rows)[i]
    v = np.where(under, .62 + .2 * ly, .84 + .3 * ly) + .12 * (1 - np.abs(lx) * 2)
    base = tint * v[..., None] * (.84 + .3 * fbm(6, 4, 472))[..., None]
    base = mix(base, (120, 82, 54), np.exp(-(edge / .06) ** 2) * .55 + smooth(.62, .76, fbm(9, 4, 473)) * .6)
    base = mix(base, (30, 44, 42), np.exp(-((edge - .05) / .04) ** 2) * .6)
    save('kupferdach', base)


def korallenlaub():
    """A bough of a coral tree: fine forked twigs in rose, tips almost white."""
    rng = np.random.default_rng(481)
    im, dr = f.sheet()
    D = S * 2
    cols = [(150, 62, 86), (196, 92, 108), (228, 134, 138), (250, 196, 186)]

    def grow(x, y, a, l, w, k):
        if k > 6 or l < 14:
            f.leaf(dr, x, y, a, 26, 20, cols[3])
            return
        n = 5
        for _ in range(n):
            x1, y1 = x + math.cos(a) * l / n, y + math.sin(a) * l / n
            dr.line([(x, y), (x1, y1)], fill=tuple(int(v * rng.uniform(.92, 1.08)) for v in cols[min(3, k // 2)]) + (255,), width=max(5, int(w)))
            x, y, a = x1, y1, a + rng.normal(0, .10)
        for s in (-1, 1):
            grow(x, y, a + s * rng.uniform(.28, .62), l * rng.uniform(.68, .86), w * .72, k + 1)
        if k < 4 and rng.random() < .6:
            grow(x, y, a + rng.normal(0, .2), l * .7, w * .7, k + 1)
    for q in range(11):
        a = math.tau * q / 11 + rng.uniform(-.2, .2)
        grow(D / 2, D / 2, a, D * .135, 26, 0)
    f.done('korallenlaub', im)


def korallenrinde():
    """Trunk of a coral tree: pale rose, ringed, full of small cups."""
    d1 = mb.voronoi(mb.relax(np.random.default_rng(485).uniform(0, S, (520, 2)), 2), warp=6, seed=486)[1]
    cup = smooth(11, 4, d1)
    ring = .5 + .5 * np.sin(math.tau * (YY / S * 14 + (fbm(5, 3, 487) - .5) * 1.6))
    g = fbm(6, 4, 488)
    base = np.stack([c * (.74 + .32 * g + .1 * ring) for c in (206, 158, 150)], -1) * mb.relief(ring * 5 - cup * 6, .7)[..., None]
    save('korallenrinde', mix(base, (128, 66, 80), cup * .75))


def halme(name, seed, cols, n, wide, high, w, heads=None):
    rng = np.random.default_rng(seed)
    im, dr = f.sheet()
    D = S * 2
    for i in range(n):
        k = i / n
        x = D * (.5 + rng.normal(0, wide))
        a, l = -math.pi / 2 + (x / D - .5) * 1.5 + rng.normal(0, .09), D * rng.uniform(*high)
        c = np.array(cols[min(len(cols) - 1, int(k * len(cols) * rng.uniform(.5, 1.1)))]) * rng.uniform(.86, 1.1)
        pts, ww = [(x, D)], w * rng.uniform(.7, 1.2)
        for _ in range(12):
            pts.append((pts[-1][0] + math.cos(a) * l / 12, pts[-1][1] + math.sin(a) * l / 12))
            a += (1 if a > -math.pi / 2 else -1) * rng.uniform(0, .05)
        for j in range(12):
            dr.line([pts[j], pts[j + 1]], fill=tuple(int(v) for v in c) + (255,), width=max(4, int(ww * (1 - j / 13))))
        if heads and rng.random() < .3:
            for q in range(9):
                p = pts[9 + q // 3]
                f.leaf(dr, p[0], p[1] - q * 9, -math.pi / 2 + (-1) ** q * .5, 44, 20, np.array(heads) * rng.uniform(.85, 1.1))
    f.done(name, im)


def schilfhalme():
    """Reeds with pale plumes."""
    halme('schilfhalme', 491, [(56, 78, 48), (84, 108, 58), (124, 142, 76), (170, 172, 106)], 90, .14, (.6, .96), 26, (226, 206, 168))


def strandgras_blatt():
    """A tuft of grey-green beach grass."""
    halme('strandgras_blatt', 495, [(74, 96, 74), (106, 130, 92), (144, 160, 110), (188, 188, 138)], 120, .10, (.35, .8), 15)


def seetang_blatt():
    """Long bands of kelp that stand up from the ground of the sea."""
    halme('seetang_blatt', 498, [(30, 62, 48), (48, 90, 58), (84, 116, 60), (130, 136, 66)], 34, .17, (.6, .97), 62)


def seerose_blatt():
    """A round leaf of a water lily, its rim turned up, veins from the notch, a rose blossom beside the middle."""
    rng = np.random.default_rng(501)
    im, dr = f.sheet()
    D = S * 2
    R = D * .47
    n = 90
    out = [(D / 2, D / 2)] + [(D / 2 + R * (1 + .012 * math.sin(k * .9)) * math.cos(a), D / 2 + R * (1 + .012 * math.sin(k * .9)) * math.sin(a))
                              for k, a in ((k, .16 + (math.tau - .32) * k / n) for k in range(n + 1))]
    dr.polygon(out, fill=(150, 104, 92, 255))
    dr.polygon([(D / 2 + (x - D / 2) * .955, D / 2 + (y - D / 2) * .955) for x, y in out], fill=(66, 112, 70, 255))
    for k in range(17):
        a = .3 + (math.tau - .6) * k / 16
        x, y = D / 2, D / 2
        for j in range(10):
            x1, y1 = x + math.cos(a) * R * .092, y + math.sin(a) * R * .092
            dr.line([(x, y), (x1, y1)], fill=(120, 158, 98, 255), width=int(15 - j * 1.1))
            x, y, a = x1, y1, a + rng.normal(0, .035)
    for ring, (r, c) in enumerate(((150, (214, 112, 142)), (112, (236, 156, 172)), (72, (252, 214, 212)))):
        for q in range(9):
            a = math.tau * (q + ring * .5) / 9
            f.leaf(dr, D * .40 + math.cos(a) * r * .35, D * .60 + math.sin(a) * r * .35, a, r * .95, r * .52, c)
    dr.ellipse([D * .40 - 34, D * .60 - 34, D * .40 + 34, D * .60 + 34], fill=(250, 214, 108, 255))
    f.done('seerose_blatt', im)


def glas(name, dark, light, seed):
    a = fbm(5, 4, seed)
    lead = np.minimum(np.abs((XX / S * 4) % 1 - .5), np.abs((YY / S * 4) % 1 - .5))
    k = smooth(.0, .05, lead)
    base = np.stack([d + (l - d) * a for d, l in zip(dark, light)], -1) * (.35 + .65 * k)[..., None]
    save(name, base, glow=base * (.7 + .5 * a)[..., None])


def laternenglas():
    """Glass of the shell lanterns: warm."""
    glas('laternenglas', (216, 132, 62), (255, 214, 142), 511)


def fensterglut():
    """Windows of the drowned city: a cool light nobody lit."""
    glas('fensterglut', (56, 168, 176), (190, 255, 232), 515)


if __name__ == '__main__':
    for t in sys.argv[1:] or ['inselsand', 'inselpflaster', 'inselgras', 'muschelkies', 'inselstein', 'riffstein', 'kupferdach', 'korallenlaub', 'korallenrinde',
                              'schilfhalme', 'strandgras_blatt', 'seetang_blatt', 'seerose_blatt', 'laternenglas', 'fensterglut']:
        globals()[t]()
        print(t)
