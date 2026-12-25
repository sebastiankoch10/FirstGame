"""The materials of the forest painted anew without coarse pixels (Claude, 25.12.2026; user 24.12.: no pixel art).

Leaves, ferns, flowers, bark, mushrooms and ground: soft painted shapes with light from the upper left, drawn at twice
the size and reduced. They replace the pixel pictures under the same names, so every tree of the kit takes them.

  "C:/Program Files/Python310/python.exe" FirstGame_ArtPack/world3d/level1/quellen/materialien_wald_gemalt.py [NAME ...]
"""
import importlib.util
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('mat_burg', ROOT.parent / 'nebelgrat/quellen/materialien_nebelgrat.py')
mb = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mb)
mb.OUT = ROOT / 'materialien'
S = 1024
fbm, smooth, save = mb.fbm, mb.smooth, mb.save

TEAL = [(38, 92, 84), (52, 112, 92), (74, 136, 98), (104, 158, 104)]
OAK = [(46, 88, 62), (70, 116, 66), (104, 146, 74), (148, 176, 90)]
OLD = [(34, 80, 82), (46, 104, 96), (70, 134, 112), (110, 168, 128)]
PINE = [(28, 74, 74), (36, 92, 86), (52, 114, 98), (78, 140, 112)]
MAPLE = [(124, 38, 46), (158, 50, 50), (188, 72, 56), (214, 108, 72)]
GOLD = [(150, 88, 34), (190, 122, 42), (222, 160, 62), (244, 198, 98)]


def leaf(dr, x, y, a, l, w, c, lobes=0):
    """One leaf: a dark body, a lit half towards the light, a fine midrib."""
    ca, sa = math.cos(a), math.sin(a)

    def at(u, v):
        return x + ca * u - sa * v, y + sa * u + ca * v
    n = 7
    if lobes:                                             # a leaf with points (maple)
        pts = []
        for i in range(lobes * 2):
            t = math.tau * i / (lobes * 2) + math.pi / (lobes * 2)
            r = l * (.55 if i % 2 == 0 else .24)
            pts.append(at(r * math.cos(t), r * math.sin(t)))
        up = pts[:lobes + 1]
    else:
        prof = [w * math.sin(math.pi * (i / n)) ** .8 * .5 for i in range(n + 1)]
        us = [-l / 2 + l * i / n for i in range(n + 1)]
        side1 = [at(u, -p) for u, p in zip(us, prof)]
        side2 = [at(u, p) for u, p in zip(us, prof)]
        pts = side1 + side2[::-1]
        up = side1 if ca * .6 - sa * -.8 > 0 else side2
        up = up + [at(l / 2, 0), at(-l / 2, 0)]
    f = lambda k: tuple(int(max(0, min(255, v * k))) for v in c) + (255,)
    dr.polygon(pts, fill=f(.82))
    dr.polygon(up, fill=f(1.12))
    if l > 26:
        dr.line([at(-l / 2, 0), at(l * .42, 0)], fill=f(.62), width=max(1, int(l / 26)))


def sheet(size=S):
    im = Image.new('RGBA', (size * 2, size * 2), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def done(name, im):
    """Reduce, carry the colour of the edge outward under the transparent part, save."""
    a = np.asarray(im.resize((S, S), Image.Resampling.LANCZOS)).astype(np.float32)
    al = a[..., 3]
    idx = ndimage.distance_transform_edt(al < 128, return_distances=False, return_indices=True)
    rgb = np.where((al < 200)[..., None], a[..., :3][tuple(idx)], a[..., :3])
    save(name, rgb, alpha=al)


def clump(dr, cx, cy, r, cols, rng, size, lobes=0, n=None, back=.5):
    """A cushion of leaves: dark inside and below, bright where the light falls (upper left)."""
    n = n or int(r * r / (size * size) * 9)
    items = []
    for _ in range(n):
        t, q = rng.random() * math.tau, math.sqrt(rng.random())
        items.append((q, t))
    items.sort(key=lambda it: -it[0])
    for i, (q, t) in enumerate(items):
        x, y = cx + r * q * math.cos(t), cy + r * .86 * q * math.sin(t)
        lit = .5 - .42 * (math.cos(t) * .55 + math.sin(t) * .83) * q + .12 * (1 - q)
        k = max(0.0, min(.999, lit * .92 + rng.normal(0, .1)))
        c = np.array(cols[int(k * len(cols))], np.float32) * (back + (1 - back) * (.55 + .45 * i / len(items)) + .15 * (lit - .5))
        a = t + rng.normal(0, .55)
        l = size * rng.uniform(.75, 1.25)
        leaf(dr, x, y, a, l, l * .52, c, lobes)


def tree_card(name, cols, seed, size=62, lobes=0, needle=False):
    """A bough of leaves with a ragged outline: what the cards of a crown show."""
    rng = np.random.default_rng(seed)
    im, dr = sheet()
    c = S
    for _ in range(9):                                    # twigs behind the leaves
        t = rng.random() * math.tau
        dr.line([(c, c), (c + math.cos(t) * S * .8, c + math.sin(t) * S * .74)], fill=(64, 46, 38, 255), width=10)
    spots = [(rng.random() * math.tau, .28 + .4 * math.sqrt(rng.random()), rng.uniform(.27, .42)) for _ in range(17)]
    spots.sort(key=lambda s: s[1] * math.sin(s[0]), reverse=True)
    spots += [(0, 0, .5)]
    for t, q, r in spots:
        clump(dr, c + math.cos(t) * q * S, c + math.sin(t) * q * S * .92, r * S, cols, rng, size * (.5 if needle else 1), lobes)
    done(name, im)


def leaves_tile(name, cols, seed, size=30, lobes=0):
    """Leaves without a gap, tileable: the body of a crown under its cards."""
    rng = np.random.default_rng(seed)
    big = Image.new('RGBA', (S * 3, S * 3), tuple(int(v * .62) for v in cols[0]) + (255,))
    dr = ImageDraw.Draw(big)
    dens = fbm(6, 3, seed + 1)
    items = sorted(((rng.random() * S, rng.random() * S) for _ in range(5200)), key=lambda p: dens[int(p[1]), int(p[0])])
    for x, y in items:
        d = dens[int(y), int(x)]
        k = max(0.0, min(.999, (d - .22) * 1.7 + rng.normal(0, .08)))
        c = np.array(cols[int(k * len(cols))], np.float32) * (.82 + .24 * smooth(.25, .75, d))
        a, l = rng.random() * math.tau, size * rng.uniform(.8, 1.3)
        for di in (0, S, 2 * S):
            for dj in (0, S, 2 * S):
                leaf(dr, x + di, y + dj, a, l, l * .5, c, lobes)
    a = np.asarray(big.crop((S, S, 2 * S, 2 * S)).filter(ImageFilter.GaussianBlur(.6))).astype(np.float32)
    save(name, a[..., :3])


def frond(dr, x, y, a, l, cols, rng, bend):
    """A frond of a fern: a curved rib with leaflets that shorten towards its tip."""
    n = 26
    px, py, t = x, y, a
    for i in range(n):
        q = i / n
        nx, ny = px + math.cos(t) * l / n, py + math.sin(t) * l / n
        dr.line([(px, py), (nx, ny)], fill=(70, 92, 48, 255), width=max(2, int(9 * (1 - q))))
        s = l * .17 * math.sin(math.pi * min(1, q * 1.05 + .1)) ** .7
        for side in (-1, 1):
            b = t + side * (1.15 - .35 * q)
            c = np.array(cols[min(len(cols) - 1, int((1 + side * -.45 + q * 1.3 + rng.uniform(0, .5))))], np.float32)
            leaf(dr, nx + math.cos(b) * s * .5, ny + math.sin(b) * s * .5, b, s, s * .3, c * (.75 + .35 * q))
        px, py, t = nx, ny, t + bend / n


def farn_blatt():
    rng = np.random.default_rng(4)
    im, dr = sheet()
    cols = [(34, 84, 60), (58, 116, 66), (96, 150, 76), (146, 186, 96)]
    base = (S, S * 1.93)
    for i, (a, l, b) in enumerate(((-1.95, 1.0, -1.7), (-1.2, 1.0, 1.7), (-1.85, 1.2, -1.15), (-1.3, 1.2, 1.15), (-1.72, 1.35, -.6), (-1.42, 1.35, .6), (-1.57, 1.45, .12))):
        frond(dr, base[0] + rng.uniform(-30, 30), base[1], a, l * S * 1.12, cols, rng, b)
    clump(dr, S * .72, S * 1.84, S * .16, cols, rng, 44)
    clump(dr, S * 1.3, S * 1.86, S * .14, cols, rng, 44)
    done('farn_blatt', im)


def bush(name, cols, seed, flowers=None, lobes=0, petals=5, size=74):
    rng = np.random.default_rng(seed)
    im, dr = sheet()
    for i in range(8):
        a = -math.pi / 2 + rng.uniform(-.9, .9)
        dr.line([(S, S * 1.95), (S + math.cos(a) * S, S * 1.95 + math.sin(a) * S * 1.3)], fill=(70, 56, 40, 255), width=9)
    for x, y, r in ((.62, 1.6, .3), (1.4, 1.62, .3), (.72, 1.12, .27), (1.32, 1.05, .28), (1.0, .72, .25), (1.0, 1.4, .4)):
        clump(dr, x * S, y * S, r * S, cols, rng, size, lobes)
    if flowers:
        for _ in range(15):
            t, q = rng.random() * math.tau, math.sqrt(rng.random())
            x, y = S + math.cos(t) * q * S * .68, S * 1.18 + math.sin(t) * q * S * .68
            r = rng.uniform(38, 62)
            for k in range(petals):
                b = math.tau * k / petals + t
                leaf(dr, x + math.cos(b) * r * .62, y + math.sin(b) * r * .62, b, r * 1.25, r * .85, np.array(flowers[k % len(flowers)], np.float32))
            dr.ellipse([x - r * .26, y - r * .26, x + r * .26, y + r * .26], fill=(255, 226, 140, 255))
    done(name, im)


def laub_decal():
    """Fallen leaves on the ground: single leaves that thin out to the rim."""
    rng = np.random.default_rng(9)
    im, dr = sheet()
    for _ in range(150):
        t, q = rng.random() * math.tau, abs(rng.normal(0, .42))
        if q > .92:
            continue
        cols = MAPLE if rng.random() < .55 else GOLD
        l = rng.uniform(56, 92)
        x, y = S + math.cos(t) * q * S, S + math.sin(t) * q * S
        leaf(dr, x + 7, y + 9, t * 3, l, l * .5, np.array((16, 16, 20), np.float32), 5 if cols is MAPLE else 0)
        leaf(dr, x, y, t * 3, l, l * .5, np.array(cols[rng.integers(1, 4)], np.float32) * rng.uniform(.62, .92), 5 if cols is MAPLE else 0)
    done('laub_decal', im)


def decal_moos():
    rng = np.random.default_rng(12)
    d = np.hypot(mb.XX - S / 2, mb.YY - S / 2) / (S / 2)
    n = fbm(5, 5, 13)
    mask = smooth(.0, .3, (1.02 - d) * .9 + (n - .5) * 1.5 - .22)
    tuft = fbm(90, 2, 14)
    shade = fbm(24, 3, 15)
    rgb = np.stack([56 + 52 * shade + 40 * (tuft - .5), 80 + 56 * shade + 50 * (tuft - .5), 52 + 30 * shade + 24 * (tuft - .5)], -1)
    save('decal_moos', rgb, alpha=255 * mask * (.72 + .28 * smooth(.35, .6, tuft)))


def rinde():
    """Bark: long plates with deep furrows, moss in some of them; it runs up the trunk (V)."""
    warp = (fbm(4, 4, 31) - .5) * 90
    x = (mb.XX + warp) / S
    plates = np.zeros((S, S), np.float32)
    f = 11
    cell = x * f + (fbm(3, 3, 32) - .5) * 1.4
    fur = np.abs(cell - np.round(cell)) * 2                       # 0 in the middle of a plate, 1 at a furrow
    cross = fbm(9, 3, 33)
    h = 1 - smooth(.55, .98, fur + (cross - .5) * .5)
    fibre = mb.stretched(8, 160, 34, 1) if hasattr(mb, 'stretched') else fbm(60, 2, 34)
    h = h * (.75 + .5 * (fibre - fibre.min()) / max(1e-6, np.ptp(fibre)))
    lit = mb.relief(ndimage.gaussian_filter(h, 1.6, mode='wrap'), 2.6)
    lit = lit / max(1e-6, float(np.mean(lit)))
    base = np.stack([74 + 40 * h, 60 + 32 * h, 50 + 24 * h], -1) * (.5 + .5 * lit)[..., None]
    base *= (.42 + .72 * smooth(.05, .7, h))[..., None]
    moss = smooth(.55, .7, .6 * fbm(5, 4, 36) + .4 * fbm(48, 3, 37)) * .8
    m = np.stack([74 + 40 * cross, 108 + 50 * cross, 56 + 20 * cross], -1) * (.45 + .6 * h)[..., None]
    save('rinde', mb.mix(base, m, moss[..., None]))
    # the upper side of fallen trunks: cushions of moss with soft edges, bark between them
    tuft, cush = fbm(110, 2, 38), fbm(14, 3, 39)
    mask = smooth(.44, .56, .7 * fbm(3, 4, 40) + .3 * fbm(30, 3, 41))
    green = np.stack([56 + 60 * cush + 46 * (tuft - .5), 82 + 66 * cush + 58 * (tuft - .5), 54 + 34 * cush + 28 * (tuft - .5)], -1)
    edge = 1 - .45 * mask * (1 - mask) * 4
    save('rinde_moos', mb.mix(base * edge[..., None], green, mask[..., None]))


def stone():
    """Hewn stone of the ruins (ruinenstein) and the old slabs (pflaster): worn, spotted with lichen, no weave."""
    for name, seed, tone in (('ruinenstein', 71, (128, 134, 136)), ('pflaster', 72, (112, 116, 118))):
        big, mid, fine = fbm(3, 5, seed), fbm(18, 4, seed + 10), fbm(120, 2, seed + 20)
        pits = smooth(.62, .74, fbm(60, 3, seed + 30))
        v = .72 + .34 * big + .22 * mid + .16 * (fine - .5) - .3 * pits
        rgb = np.stack([c * v for c in tone], -1)
        lichen = smooth(.6, .68, fbm(9, 5, seed + 40)) * .55
        moss = smooth(.58, .72, fbm(5, 5, seed + 50)) * .7
        rgb = mb.mix(rgb, np.array([168, 176, 150], np.float32) * (.8 + .3 * fine)[..., None], lichen[..., None])
        rgb = mb.mix(rgb, np.stack([70 + 40 * mid, 96 + 50 * mid, 62 + 26 * mid], -1), moss[..., None])
        save(name, rgb)


def flat_decals():
    """What lies flat on the ground: bare earth, roots that surface, a puddle."""
    d = np.hypot(mb.XX - S / 2, mb.YY - S / 2) / (S / 2)
    n, f = fbm(5, 5, 81), fbm(70, 2, 82)
    save('decal_erde', np.stack([74 + 44 * n + 16 * (f - .5), 60 + 36 * n + 14 * (f - .5), 52 + 28 * n + 12 * (f - .5)], -1), alpha=235 * smooth(.0, .4, (1 - d) * 1.1 + (n - .5) * 1.2 - .12))
    save('decal_pfuetze', np.stack([22 + 26 * n, 44 + 40 * n, 56 + 48 * n], -1), alpha=225 * smooth(.0, .12, (1 - d) * 1.1 + (n - .5) * 1.3 - .3))
    rng = np.random.default_rng(83)
    im, dr = sheet()

    def root(x, y, a, w, left):
        while left > 0 and w > 2:
            nx, ny = x + math.cos(a) * 26, y + math.sin(a) * 26
            dr.line([(x + 5, y + 8), (nx + 5, ny + 8)], fill=(20, 18, 20, 150), width=int(w * 1.2))
            dr.line([(x, y), (nx, ny)], fill=(82, 66, 52, 255), width=int(w))
            dr.line([(x - w * .2, y - w * .2), (nx - w * .2, ny - w * .2)], fill=(122, 102, 78, 255), width=max(1, int(w * .35)))
            if rng.random() < .13 and w > 6:
                root(nx, ny, a + rng.choice([-1, 1]) * rng.uniform(.5, .9), w * .66, left * .7)
            x, y, a, w, left = nx, ny, a + rng.normal(0, .16), w * .965, left - 1
    for i in range(6):
        root(S, S, math.tau * i / 6 + rng.uniform(-.3, .3), rng.uniform(26, 40), 34)
    done('decal_wurzeln', im)


def pilz():
    d = fbm(4, 4, 41)
    rgb = np.stack([44 + 40 * d, 92 + 70 * d, 140 + 80 * d], -1)
    rng = np.random.default_rng(42)
    spots = np.zeros((S, S), np.float32)
    for _ in range(58):
        cx, cy, r = rng.random() * S, rng.random() * S, rng.uniform(16, 46)
        dx, dy = np.abs(mb.XX - cx), np.abs(mb.YY - cy)
        dd = np.hypot(np.minimum(dx, S - dx), np.minimum(dy, S - dy))
        spots = np.maximum(spots, 1 - smooth(r * .7, r, dd))
    save('pilzhaut', mb.mix(rgb, np.array([186, 232, 226], np.float32), (spots * .85)[..., None]))
    st = fbm(70, 2, 44)
    sh = fbm(5, 3, 45)
    save('pilzstiel', np.stack([176 + 40 * sh + 26 * (st - .5), 186 + 36 * sh + 26 * (st - .5), 170 + 34 * sh + 20 * (st - .5)], -1))


def ground():
    """The floor of the forest: warm earth, moss in cushions, leaves, worn slabs with moss in their joints; lighter and
    richer than the first ones, so the ground reads in the moonlight."""
    big, mid, fine = fbm(3, 5, 51), fbm(14, 4, 52), fbm(90, 2, 53)
    v = .62 * big + .28 * mid + .22 * fine
    earth = np.stack([70 + 62 * v, 62 + 50 * v, 58 + 38 * v], -1)
    im = Image.fromarray(np.clip(earth, 0, 255).astype(np.uint8), 'RGB').convert('RGBA')
    dr = ImageDraw.Draw(im)
    rng = np.random.default_rng(54)
    for _ in range(420):                                     # crumbs and small stones
        x, y, r = rng.random() * S, rng.random() * S, rng.uniform(1.5, 5)
        g = rng.uniform(.8, 1.25)
        dr.ellipse([x - r + 1.5, y - r * .7 + 2, x + r + 1.5, y + r * .7 + 2], fill=(44, 40, 40, 255))
        dr.ellipse([x - r, y - r * .7, x + r, y + r * .7], fill=(int(112 * g), int(104 * g), int(98 * g), 255))
    earth = np.asarray(im.filter(ImageFilter.GaussianBlur(.7)).convert('RGB')).astype(np.float32)
    save('waldboden_erde', earth)
    tuft = fbm(110, 2, 55)
    cush = fbm(16, 3, 56)
    moss = np.stack([56 + 60 * cush + 46 * (tuft - .5), 80 + 66 * cush + 58 * (tuft - .5), 54 + 34 * cush + 28 * (tuft - .5)], -1)
    lit = mb.relief(ndimage.gaussian_filter(cush, 5, mode='wrap'), 9.0)
    save('waldboden_moos', moss * (.55 + .45 * lit / float(np.mean(lit)))[..., None])
    big = Image.fromarray(np.clip(np.tile(earth, (3, 3, 1)), 0, 255).astype(np.uint8), 'RGB').convert('RGBA')
    dr = ImageDraw.Draw(big)
    for _ in range(620):
        x, y, a, l = rng.random() * S, rng.random() * S, rng.random() * math.tau, rng.uniform(15, 27)
        cols = [GOLD, MAPLE, OAK][int(rng.choice(3, p=[.5, .25, .25]))]
        c = np.array(cols[rng.integers(0, 4)], np.float32) * rng.uniform(.6, .85)
        for di in (0, S, 2 * S):
            for dj in (0, S, 2 * S):
                leaf(dr, x + di + 2, y + dj + 3, a, l, l * .5, np.array((38, 34, 34), np.float32))
                leaf(dr, x + di, y + dj, a, l, l * .5, c)
    # the rock of the ravine: broken layers, moss on every ledge
    ly = fbm(3, 4, 61) * 260 + mb.YY * 1.0
    band = (ly / 74.0) % 1.0
    led = np.floor(ly / 74.0)
    crack = smooth(.0, .16, band) * smooth(1.0, .9, band)
    tone = .8 + .4 * np.random.default_rng(62).random(64)[(led.astype(int)) % 64]
    rough = fbm(26, 4, 63)
    rock = np.stack([84 + 60 * rough, 92 + 60 * rough, 90 + 52 * rough], -1) * (tone * (.38 + .62 * crack))[..., None]
    ledge = smooth(.5, .1, band) * smooth(.4, .6, fbm(10, 4, 64))
    save('fels_schlucht', mb.mix(rock, moss * .8, (ledge * .85)[..., None]))
    save('waldboden_laub', np.asarray(big.crop((S, S, 2 * S, 2 * S)).convert('RGB')).astype(np.float32))
    rng = np.random.default_rng(57)
    pts = np.stack([rng.random(64) * S, rng.random(64) * S], -1).astype(np.float32)
    pts = mb.relax(pts, 5)
    got = mb.voronoi(pts, warp=16.0, seed=58)
    idx, edge = got[0], got[2] - got[1]
    tone = rng.uniform(.84, 1.14, 64)[idx]
    joint = 1 - smooth(5, 15, edge)
    slab = np.stack([116 + 34 * mid, 118 + 32 * mid, 116 + 26 * mid], -1) * tone[..., None] * (.86 + .28 * fine)[..., None]
    rim = smooth(12, 34, edge)
    slab *= (.72 + .28 * rim)[..., None]
    save('weg_platten', mb.mix(slab, moss * .72, np.clip(joint + smooth(.6, .8, cush) * .4, 0, 1)[..., None]))


JOBS = {
    'eiche_blatt': lambda: tree_card('eiche_blatt', OAK, 1), 'ahorn_blatt': lambda: tree_card('ahorn_blatt', MAPLE, 2, 70, 5),
    'urbaum_blatt': lambda: tree_card('urbaum_blatt', OLD, 3, 66), 'kiefer_blatt': lambda: tree_card('kiefer_blatt', PINE, 5, 84, needle=True),
    'laub_eiche': lambda: leaves_tile('laub_eiche', OAK, 21), 'laub_ahorn': lambda: leaves_tile('laub_ahorn', MAPLE, 22, 34, 5),
    'laub_urbaum': lambda: leaves_tile('laub_urbaum', OLD, 23), 'laub_kiefer': lambda: leaves_tile('laub_kiefer', PINE, 24, 24),
    'farn_blatt': farn_blatt, 'strauch_blatt': lambda: bush('strauch_blatt', TEAL, 6, [(224, 72, 78), (240, 104, 92)]),
    'busch_blatt': lambda: bush('busch_blatt', GOLD, 7, lobes=5, size=96), 'blumen_blatt': lambda: bush('blumen_blatt', TEAL, 8, [(132, 158, 250), (170, 190, 255)]),
    'laub_decal': laub_decal, 'decal_moos': decal_moos, 'rinde': rinde, 'pilz': pilz, 'boden': ground, 'stein': stone, 'flach': flat_decals,
}
if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor
    import os
    if len(sys.argv) > 1:
        for k in sys.argv[1:]:
            JOBS[k]()
    else:
        import subprocess
        names = list(JOBS)
        ps = [subprocess.Popen([sys.executable, __file__] + names[i::4]) for i in range(4)]
        sys.exit(max(p.wait() for p in ps))
