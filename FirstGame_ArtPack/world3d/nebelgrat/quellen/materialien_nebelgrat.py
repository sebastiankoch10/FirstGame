"""Materials of the castle Nebelgrat (Claude, 08.12.2026, from the selection boards of Codex: auswahl/README.md).

Every texture is computed (numpy, scipy, Pillow) and tiles without a seam. Colour and structure follow the chosen
floors E1, E2, E4, F1, G1 and G4 of the floor board and style B: blue-grey slate, ash wood, browned iron, aged brass,
indigo cloth with the sign of the mountain, little warm amber. Floors stay calm and of low contrast, so the pixel
figures and the warnings of the bosses read on them (Leitbild G5).

  python FirstGame_ArtPack/world3d/nebelgrat/quellen/materialien_nebelgrat.py [--only NAME ...]

Writes materialien/<name>/<name>_farbe.png (RGB, or RGBA where the alpha cuts the shape: leaves, grass, decals) and,
for what glows, <name>_leuchten.png. Scales: the five ground materials repeat every 8 m (1024 texels, 128 a metre,
GROUND_TILE_M of build_kit.py); the materials of the pieces carry 96 texels a metre (axis projection of the kit).
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'materialien'
S = 1024
YY, XX = np.mgrid[0:S, 0:S].astype(np.float32)


# ------------------------------------------------------------------ periodic helpers
def noise(cells: int, seed: int, size: int = S) -> np.ndarray:
    """Periodic value noise in [0, 1]: a random grid of cells x cells, interpolated cubically with wrap."""
    g = np.random.default_rng(seed).random((cells, cells)).astype(np.float32)
    z = ndimage.zoom(g, size / cells, order=3, mode='grid-wrap', grid_mode=True)
    z -= z.min()
    return z / max(1e-6, z.max())


def fbm(base: int, octaves: int, seed: int, gain: float = .5, size: int = S) -> np.ndarray:
    out, amp, tot = np.zeros((size, size), np.float32), 1.0, 0.0
    for o in range(octaves):
        c = base * 2 ** o
        if c > size // 2:
            break
        out += amp * noise(c, seed + 101 * o, size)
        tot += amp
        amp *= gain
    return out / tot


def wrapdist(a: np.ndarray, b: float, size: int = S) -> np.ndarray:
    d = np.abs(a - b)
    return np.minimum(d, size - d)


def voronoi(points: np.ndarray, size: int = S, warp: float = 0.0, seed: int = 0, sx: float = 1.0):
    """Cell index, nearest and second nearest distance on the torus (points in texels). warp bends the joints
    (a periodic offset field, so the tile still wraps); sx < 1 stretches the cells along x."""
    d1 = np.full((size, size), 1e9, np.float32)
    d2 = np.full((size, size), 1e9, np.float32)
    idx = np.zeros((size, size), np.int32)
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    if warp:
        xx = (xx + (fbm(6, 3, seed + 1, size=size) - .5) * warp) % size
        yy = (yy + (fbm(6, 3, seed + 2, size=size) - .5) * warp) % size
    for i, (px, py) in enumerate(points):
        if sx != 1.0:
            d = np.hypot(wrapdist(xx, px, size) * sx, wrapdist(yy, py, size))
            closer = d < d1
            d2 = np.where(closer, d1, np.minimum(d2, d))
            idx = np.where(closer, i, idx)
            d1 = np.where(closer, d, d1)
            continue
        d = np.hypot(wrapdist(xx, px, size), wrapdist(yy, py, size))
        closer = d < d1
        d2 = np.where(closer, d1, np.minimum(d2, d))
        idx = np.where(closer, i, idx)
        d1 = np.where(closer, d, d1)
    return idx, d1, d2


def relax(points: np.ndarray, rounds: int, size: int = S) -> np.ndarray:
    """Lloyd relaxation on the torus: stones of a more even size."""
    small = 256
    k = size / small
    p = points / k
    for _ in range(rounds):
        idx, _, _ = voronoi(p, small)
        yy, xx = np.mgrid[0:small, 0:small].astype(np.float32)
        new = []
        for i, (px, py) in enumerate(p):
            m = idx == i
            if not m.any():
                new.append((px, py)); continue
            # circular mean around the old point keeps the wrap
            dx = ((xx[m] - px + small / 2) % small) - small / 2
            dy = ((yy[m] - py + small / 2) % small) - small / 2
            new.append(((px + dx.mean()) % small, (py + dy.mean()) % small))
        p = np.array(new, np.float32)
    return p * k


def tone(base, var, cells, seed, n, hue_k=.12):
    """A colour per cell: base with a random shift of brightness and very little of hue (the board keeps one hue)."""
    rng = np.random.default_rng(seed)
    b = np.array(base, np.float32)
    shift = rng.normal(0, 1, (n, 1)).astype(np.float32) * var
    hue = rng.normal(0, 1, (n, 3)).astype(np.float32) * var * hue_k
    return np.clip(b[None, :] + shift + hue, 0, 255)


def relief(h: np.ndarray, k: float = 1.0, light=(-1.0, -1.0, 1.3)) -> np.ndarray:
    """Baked micro relief: Lambert light of the height field h (in texels of height), from the upper left as on
    the boards. Returns a brightness factor around 1, flat ground stays exactly 1."""
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * .5
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * .5
    n = np.dstack([-gx, -gy, np.ones_like(h)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    l = np.array(light, np.float32)
    l /= np.linalg.norm(l)
    flat = l[2]
    return 1 + k * ((n @ l) - flat) / flat


def stretched(cells_long: int, cells_short: int, seed: int, orient: int, size: int = S) -> np.ndarray:
    """Periodic noise stretched along one of four directions (0: x, 1: y, 2: diagonal, 3: other diagonal), for
    the cleft lines of slate. Diagonals use u = x + y, v = x - y, which keeps the period."""
    g = np.random.default_rng(seed).random((cells_short, cells_long)).astype(np.float32)
    z = ndimage.zoom(g, (size / cells_short, size / cells_long), order=3, mode='grid-wrap', grid_mode=True)
    if orient == 0:
        out = z
    elif orient == 1:
        out = z.T
    else:
        u = (XX + YY) % size
        v = (XX - YY) % size
        out = ndimage.map_coordinates(z, [v if orient == 2 else u, u if orient == 2 else v], order=1, mode='grid-wrap')
    out = out - out.min()
    return out / max(1e-6, out.max())


def cleft(idx: np.ndarray, n: int, seed: int) -> np.ndarray:
    """Cleft of split slate: every stone gets one of four directions of thin terraced layers."""
    rng = np.random.default_rng(seed)
    fields = [stretched(6, 70, seed + o, o) + .5 * stretched(12, 140, seed + 10 + o, o) for o in range(4)]
    pick = rng.integers(0, 4, n)[idx]
    out = np.zeros_like(fields[0])
    for o in range(4):
        out = np.where(pick == o, fields[o], out)
    return out / 1.5


def mix(a, b, t):
    t = np.asarray(t, np.float32)
    if t.ndim == 2:
        t = t[..., None]
    return a * (1 - t) + np.asarray(b, np.float32) * t


def smooth(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


def save(name: str, rgb: np.ndarray, alpha: np.ndarray | None = None, glow: np.ndarray | None = None):
    folder = OUT / name
    folder.mkdir(parents=True, exist_ok=True)
    rgb = np.clip(rgb, 0, 255).astype(np.uint8)
    if alpha is not None:
        im = Image.fromarray(np.dstack([rgb, np.clip(alpha, 0, 255).astype(np.uint8)]), 'RGBA')
    else:
        im = Image.fromarray(rgb, 'RGB')
    im.save(folder / f'{name}_farbe.png', compress_level=7)
    if glow is not None:
        Image.fromarray(np.clip(glow, 0, 255).astype(np.uint8), 'RGB').save(folder / f'{name}_leuchten.png', compress_level=7)
    print('geschrieben', name, im.size, im.mode, '+ leuchten' if glow is not None else '')


def grain(seed: int, amount=1.0, size=S):
    """Fine stone grain: two octaves of noise and a sprinkle of specks."""
    g = fbm(64, 3, seed, size=size) - .5
    rng = np.random.default_rng(seed + 7)
    sp = (rng.random((size, size)) > .985).astype(np.float32) * rng.normal(0, 1, (size, size)).astype(np.float32)
    sp = ndimage.uniform_filter(sp, 2, mode='wrap')
    return (g * 26 + sp * 30) * amount


# ------------------------------------------------------------------ ground (8 m a tile)
def boden_schieferplatten():
    """E1: irregular polygonal flagstones of split slate (about 0.7 m, 08.12.: half the size of the first ones, which
    looked twice the height of a figure), dark fine joints, faint moss in some corners."""
    rng = np.random.default_rng(81201)
    pts = relax(rng.random((128, 2)).astype(np.float32) * S, 3)
    idx, d1, d2 = voronoi(pts, warp=16, seed=81201)
    edge = d2 - d1
    n = len(pts)
    cols = tone((100, 105, 114), 6, 0, 3, n)
    base = cols[idx] + (fbm(10, 3, 5)[..., None] - .5) * 16 + grain(11, .7)[..., None]
    cl = cleft(idx, n, 7)
    # height: a flat slab with a worn, rounded rim and soft cleft ridges on top
    h = smooth(1.5, 24, edge) * 5 + cl * 2.2 + fbm(32, 2, 9) * 1.2
    base = base * relief(h, .55)[..., None]
    base = base * (1 + (cl[..., None] - .5) * .12)
    joint = 1 - smooth(2.2, 4.6, edge)
    base = mix(base, (44, 48, 54), joint * .94)
    moss = smooth(.62, .7, fbm(6, 3, 21)) * (1 - smooth(2, 9, edge))
    base = mix(base, (86, 96, 68), moss * .65)
    save('boden_schieferplatten', base)


def boden_kopfstein():
    """E2: small rounded cobbles in loose rows, weathered grey, sandy joints."""
    rng = np.random.default_rng(81202)
    rows, pts = 40, []
    for r in range(rows):
        y = (r + .5) * S / rows
        x = rng.random() * 30
        while x < S - 8:
            w = rng.uniform(30, 44)
            pts.append(((x + w / 2) % S, (y + rng.normal(0, 1.5)) % S))
            x += w
    pts = np.array(pts, np.float32)
    idx, d1, d2 = voronoi(pts, warp=5, seed=81202, sx=.62)
    edge = d2 - d1
    cols = tone((102, 102, 106), 10, 0, 5, len(pts))
    base = cols[idx] + grain(12, .6)[..., None]
    # rounded cobbles: a circular profile toward the joint, a flat worn crown
    e = np.clip(edge / 9, 0, 1)
    h = np.sqrt(1 - (1 - e) ** 2) * 6 + fbm(48, 2, 13) * 1.0
    base = base * relief(h, .7)[..., None]
    joint = 1 - smooth(1.6, 4.0, edge)
    sand = mix(np.zeros_like(base) + (56, 54, 52), (72, 68, 62), fbm(16, 2, 9))
    base = mix(base, sand, joint)
    save('boden_kopfstein', base)


def boden_quader():
    """E4: very large pale blue-grey blocks in staggered bond, worn corners, broad calm faces (1.6 x 0.8 m)."""
    rng = np.random.default_rng(81203)
    bw, bh = S / 5, S / 10
    row = np.floor(YY / bh)
    off = (row % 2) * bw / 2 + (row % 3) * 7
    xx = (XX + off) % S
    col = np.floor(xx / bw)
    bid = (row * 5 + col).astype(np.int32)
    cols = tone((116, 120, 128), 5, 0, 7, 50)
    base = cols[bid % 50]
    lx = xx - col * bw
    ly = YY - row * bh
    # the rim of every block wobbles a little: worn, not sawn
    wob = (fbm(16, 3, 37) - .5) * 7
    dist = np.minimum(np.minimum(lx, bw - lx), np.minimum(ly, bh - ly)) + wob
    base = base + grain(13, .7)[..., None] + (fbm(6, 3, 31)[..., None] - .5) * 18
    h = smooth(0, 30, dist) * 4 + fbm(20, 3, 39) * 2.5
    base = base * relief(h, .55)[..., None]
    joint = 1 - smooth(2.0, 4.2, dist)
    base = mix(base, (52, 56, 62), joint * .92)
    save('boden_quader', base)


def boden_fliesen():
    """F1: squared dark grey slate tiles (0.67 m) with an even grid of fine joints, matte, low pattern contrast."""
    n = 12
    t = S / n
    gx, gy = np.floor(XX / t), np.floor(YY / t)
    tid = (gy * n + gx).astype(np.int32)
    cols = tone((88, 92, 100), 5, 0, 41, n * n)
    base = cols[tid]
    lx, ly = XX - gx * t, YY - gy * t
    dist = np.minimum(np.minimum(lx, t - lx), np.minimum(ly, t - ly))
    base = base + grain(14, .5)[..., None] + (fbm(8, 3, 43)[..., None] - .5) * 12
    h = smooth(0, 12, dist) * 2.5 + fbm(24, 3, 45) * 1.6
    base = base * relief(h, .5)[..., None]
    base = mix(base, (48, 51, 57), 1 - smooth(1.4, 3.0, dist))
    save('boden_fliesen', base)


def boden_grasnarbe():
    """G1: flat brown earth with sparse, distinct tufts of pale grey-green wind-battered grass, small pebbles, moss."""
    earth = mix(np.zeros((S, S, 3), np.float32) + (88, 80, 68), (110, 100, 86), fbm(8, 4, 51))
    earth = earth + grain(15, .7)[..., None]
    moss = smooth(.6, .78, fbm(10, 3, 53))
    earth = mix(earth, (84, 92, 66), moss * .45)
    h = fbm(24, 3, 58) * 3
    earth = earth * relief(h, .5)[..., None]
    im = Image.fromarray(np.clip(earth, 0, 255).astype(np.uint8), 'RGB')
    big = Image.new('RGB', (S * 3, S * 3))
    for i in range(3):
        for j in range(3):
            big.paste(im, (i * S, j * S))
    dr = ImageDraw.Draw(big)
    rng = np.random.default_rng(57)

    def everywhere(fn, x, y):
        for di in (0, S, 2 * S):
            for dj in (0, S, 2 * S):
                fn(x + di, y + dj)

    for _ in range(300):                                     # pebbles
        x, y, r = rng.random() * S, rng.random() * S, rng.uniform(2, 5)
        c = tuple(int(v) for v in np.clip(np.array((104, 104, 106)) + rng.normal(0, 12), 0, 255))
        everywhere(lambda a, b: (dr.ellipse([a - r, b - r * .7 + 1, a + r, b + r * .7 + 1], fill=(56, 50, 44)),
                                 dr.ellipse([a - r, b - r * .7, a + r, b + r * .7], fill=c)), x, y)
    dens = fbm(5, 2, 55)
    tufts = 0
    while tufts < 260:
        x, y = rng.random() * S, rng.random() * S
        if dens[int(y), int(x)] < .35:
            continue
        tufts += 1
        size = rng.uniform(.7, 1.3)
        blades = []
        for k in range(rng.integers(9, 16)):
            a = -math.pi / 2 + rng.normal(0, .55) + .25           # fanned, bent a little toward the east
            ln = rng.uniform(10, 22) * size
            light = rng.random()
            c = np.array((96, 104, 70)) * (1 - light) + np.array((168, 172, 120)) * light
            blades.append((a, ln, tuple(int(v) for v in c)))
        blades.sort(key=lambda b: b[2][0])                    # dark blades first, pale tips on top
        def tuft(a0, b0):
            dr.ellipse([a0 - 6 * size, b0 - 2, a0 + 6 * size, b0 + 3], fill=(60, 56, 44))
            for a, ln, c in blades:
                mx, my = a0 + math.cos(a) * ln * .55 + .25 * ln * .2, b0 + math.sin(a) * ln * .55
                dr.line([(a0, b0), (mx, my), (a0 + math.cos(a) * ln + ln * .15, b0 + math.sin(a) * ln)], fill=c, width=2)
        everywhere(tuft, x, y)
    out = np.asarray(big.crop((S, S, 2 * S, 2 * S))).astype(np.float32)
    save('boden_grasnarbe', out)


# ------------------------------------------------------------------ pieces (96 texels a metre)
def schiefer_fels():
    """G4: flat exposed slate bedrock, broad natural grain layers, scattered lichen in fissures (rocks and cliffs)."""
    # terraced plates along a diagonal: t grows by whole numbers across the tile, so frac(t) wraps
    # broken plates: cells of a bent Voronoi pattern shift the layers against each other
    rng = np.random.default_rng(60)
    pts = rng.random((26, 2)).astype(np.float32) * S
    cell, _, _ = voronoi(pts, warp=90, seed=60)
    shift = rng.random(len(pts)).astype(np.float32)[cell] * .8
    warp = fbm(3, 4, 61) * 1.2 + fbm(10, 2, 62) * .15
    t = (XX * 1 + YY * 2) / S * 7 + warp + shift
    fr = t - np.floor(t)
    # every plate rises slowly and breaks off over a short, steep face (shadow side, lit from the upper left)
    h = np.where(fr < .9, fr / .9, (1 - fr) / .1) * 7 + fbm(32, 2, 66) * 1.6
    h = ndimage.uniform_filter(h, 3, mode='wrap')
    base = mix(np.zeros((S, S, 3), np.float32) + (88, 92, 102), (118, 122, 132), fbm(6, 3, 63))
    base = base + grain(16, .8)[..., None] + (stretched(5, 60, 68, 2)[..., None] - .5) * 12
    base = base * relief(h, .55)[..., None]
    base = base * (.9 + .14 * fr[..., None])                   # the upper edge of a plate is a little paler
    lichen = smooth(.64, .72, fbm(14, 4, 65))
    base = mix(base, (172, 174, 162), lichen * .45)
    core = smooth(.68, .74, fbm(14, 4, 65)) * smooth(.4, .7, fbm(40, 2, 69))
    base = mix(base, (146, 150, 90), core * .5)
    save('schiefer_fels', base)


def courses(seed, hmin, hmax, wmin, wmax, size=S):
    """Rows of stones: row index, stone id, local x/y and size of every stone (a masonry bond that wraps)."""
    rng = np.random.default_rng(seed)
    hs = []
    while sum(hs) < size:
        hs.append(rng.uniform(hmin, hmax))
    hs = np.array(hs) * size / sum(hs)
    ys = np.concatenate([[0], np.cumsum(hs)])
    sid = np.zeros((size, size), np.int32)
    lx = np.zeros((size, size), np.float32)
    ly = np.zeros((size, size), np.float32)
    sw = np.zeros((size, size), np.float32)
    sh = np.zeros((size, size), np.float32)
    n = 0
    for r in range(len(hs)):
        ws = []
        while sum(ws) < size:
            ws.append(rng.uniform(wmin, wmax))
        ws = np.array(ws) * size / sum(ws)
        xs = np.concatenate([[0], np.cumsum(ws)]) + rng.random() * size
        y0, y1 = int(round(ys[r])), int(round(ys[r + 1]))
        xcol = np.arange(size, dtype=np.float32)
        for k in range(len(ws)):
            a = xs[k]
            rel_x = (xcol - a) % size
            m = rel_x < ws[k]
            sid[y0:y1, m] = n + k
            lx[y0:y1, m] = rel_x[m]
            sw[y0:y1, m] = ws[k]
        ly[y0:y1, :] = np.arange(y1 - y0, dtype=np.float32)[:, None]
        sh[y0:y1, :] = y1 - y0
        n += len(ws)
    return sid, lx, ly, sw, sh, n


def schiefer_mauer():
    """Coursed rubble of flat slate stones for the walls: thin courses, dark recessed joints, a few rusty stones."""
    sid, lx, ly, sw, sh, n = courses(71, 24, 40, 34, 82)
    cols = tone((94, 99, 112), 8, 0, 73, n)
    rng = np.random.default_rng(75)
    rust = rng.random(n) < .05
    cols[rust] = cols[rust] * .75 + np.array((112, 98, 86)) * .25
    base = cols[sid] + grain(17, .6)[..., None] + (fbm(8, 3, 77)[..., None] - .5) * 14
    wob = (fbm(24, 2, 79) - .5) * 3
    dist = np.minimum(np.minimum(lx, sw - lx), np.minimum(ly, sh - ly)) + wob
    h = smooth(0, 12, dist) * 5 + stretched(8, 160, 78, 0) * 1.5 + fbm(32, 2, 76) * 2
    base = base * relief(h, .7)[..., None]
    base = mix(base, (36, 39, 45), 1 - smooth(1.6, 3.4, dist))
    save('schiefer_mauer', base)


def schiefer_quader():
    """Dressed corner and trim stones: larger, paler blocks with fine tooling, for piers, arches, copings and the well."""
    sid, lx, ly, sw, sh, n = courses(81, 44, 52, 70, 110)
    cols = tone((112, 117, 126), 7, 0, 83, n)
    base = cols[sid]
    dist = np.minimum(np.minimum(lx, sw - lx), np.minimum(ly, sh - ly))
    tool = np.sin(XX * .9 + YY * .9) * 2.5
    base = base + grain(18, .7)[..., None] + tool[..., None]
    base = base * (1 - .1 * (1 - smooth(1, 9, dist))[..., None])
    base = mix(base, (60, 63, 70), 1 - smooth(.9, 2.4, dist))
    save('schiefer_quader', base)


def schiefer_dach():
    """Roof slates: overlapping rows of narrow slates, a dark shadow under each row, some moss."""
    rows, w = 48, S / 40
    row = np.floor(YY / (S / rows))
    off = (row % 2) * w / 2
    col = np.floor(((XX + off) % S) / w)
    sid = (row * 40 + col).astype(np.int32)
    cols = tone((70, 76, 90), 8, 0, 91, rows * 40)
    base = cols[sid]
    ly = YY - row * S / rows
    lx = ((XX + off) % S) - col * w
    base = base * (.78 + .26 * smooth(0, S / rows, ly)[..., None])     # darker under the row above
    base = mix(base, (34, 37, 44), 1 - smooth(.6, 1.8, np.minimum(lx, w - lx)))
    base = mix(base, (34, 37, 44), 1 - smooth(.5, 1.6, ly))
    base = base + grain(19, .5)[..., None]
    moss = smooth(.66, .76, fbm(12, 3, 93))
    base = mix(base, (86, 96, 70), moss * .5)
    save('schiefer_dach', base)


def wood(name, dark, light, seed, planks=0, knots=14):
    """Wood with grain along u; planks > 0: seams every S/planks texels across v."""
    rng = np.random.default_rng(seed)
    warp = fbm(3, 3, seed) * 60 + fbm(16, 2, seed + 1) * 6
    g = np.sin((YY + warp) * 2 * math.pi * 26 / S) * .5 + .5
    g2 = np.sin((YY + warp * 1.7) * 2 * math.pi * 71 / S) * .5 + .5
    t = .55 * g + .25 * g2 + .2 * fbm(32, 2, seed + 2)
    base = mix(np.zeros((S, S, 3), np.float32) + dark, light, t)
    base = base + (stretched(5, 320, seed + 4, 0)[..., None] - .5) * 16      # fine fibres along the grain
    for _ in range(knots):
        kx, ky = rng.random() * S, rng.random() * S
        d = np.hypot(wrapdist(XX, kx) * .35, wrapdist(YY, ky))
        k = 1 - smooth(3, 14, d)
        base = mix(base, np.array(dark) * .7, k * .8)
    if planks:
        p = S / planks
        ly = YY % p
        pid = np.floor(YY / p).astype(np.int32)
        shift = np.random.default_rng(seed + 3).normal(0, 7, planks)[pid]
        base = base + shift[..., None]
        seam = 1 - smooth(.8, 2.2, np.minimum(ly, p - ly))
        base = mix(base, np.array(dark) * .45, seam)
    save(name, base)


def eisen():
    """Browned iron: dark, hammered, rust in patches."""
    base = mix(np.zeros((S, S, 3), np.float32) + (46, 44, 44), (70, 64, 60), fbm(16, 3, 101))
    rust = smooth(.6, .8, fbm(10, 4, 103))
    base = mix(base, (98, 66, 48), rust * .38) + grain(20, .5)[..., None]
    base = base * relief(fbm(48, 2, 105) * 2.5, .5)[..., None]          # hammered
    save('eisen', base)


def messing():
    """Aged brass: warm ochre, darker patina in the hollows."""
    base = mix(np.zeros((S, S, 3), np.float32) + (124, 94, 48), (178, 142, 78), fbm(12, 3, 111))
    pat = smooth(.6, .8, fbm(8, 3, 113))
    base = mix(base, (92, 96, 70), pat * .45) + grain(21, .4)[..., None]
    save('messing', base)


def cloth(name, dark, light, seed):
    weave = (np.sin(XX * math.pi / 2) * np.sin(YY * math.pi / 2)) * 5
    folds = np.sin(XX * 2 * math.pi * 9 / S + fbm(4, 2, seed) * 5) * .5 + .5
    base = mix(np.zeros((S, S, 3), np.float32) + dark, light, folds * .6 + fbm(24, 2, seed + 1) * .4) + weave[..., None]
    save(name, base)


def indigo_banner():
    """Indigo cloth with the sign of the mountain in brass (keep, gatehouse): a whole banner on one texture
    (u across, v from top to bottom; 512 x 1024)."""
    w, h = 512, 1024
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    folds = np.sin(xx * 2 * math.pi * 3 / w + fbm(4, 2, 121, size=w)[:, :1].repeat(1, 1).mean() * 0 + np.sin(yy * .01) * .6) * .5 + .5
    base = mix(np.zeros((h, w, 3), np.float32) + (58, 58, 94), (92, 90, 134), folds * .7)
    base = base + (np.sin(xx * math.pi / 2) * np.sin(yy * math.pi / 2) * 4)[..., None]
    im = Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), 'RGB')
    dr = ImageDraw.Draw(im)
    gold, dark = (186, 146, 76), (120, 92, 46)
    dr.rectangle([18, 18, w - 19, h - 19], outline=gold, width=10)            # border
    dr.rectangle([38, 38, w - 39, h - 39], outline=dark, width=3)
    cx, cy = w / 2, 430
    dr.ellipse([cx - 52, cy - 210, cx + 52, cy - 106], outline=gold, width=12)   # sun over the ridge
    peaks = [(cx - 190, cy + 120), (cx - 70, cy - 70), (cx - 10, cy + 10), (cx + 60, cy - 120), (cx + 190, cy + 120)]
    dr.polygon(peaks, fill=gold)
    dr.polygon([(cx + 60, cy - 120), (cx + 20, cy - 50), (cx + 60, cy - 70), (cx + 95, cy - 55)], fill=(232, 222, 196))   # snow
    dr.polygon([(cx - 70, cy - 70), (cx - 100, cy - 20), (cx - 66, cy - 36), (cx - 40, cy - 24)], fill=(232, 222, 196))
    dr.rectangle([cx - 200, cy + 150, cx + 200, cy + 166], fill=gold)          # the line of the wall walk
    for k in range(5):
        x0 = cx - 200 + k * 90
        dr.rectangle([x0, cy + 128, x0 + 40, cy + 150], fill=gold)              # merlons
    # fringe at the bottom
    for x in range(30, w - 30, 22):
        dr.polygon([(x, h - 60), (x + 22, h - 60), (x + 11, h - 22)], fill=dark)
    out = np.asarray(im).astype(np.float32) * (.9 + .1 * folds[..., None])
    folder = OUT / 'indigo_banner'
    folder.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), 'RGB').save(folder / 'indigo_banner_farbe.png', compress_level=7)
    print('geschrieben indigo_banner', (w, h))


def birke_rinde():
    """Birch bark: white-grey with dark horizontal lenticels and black patches (u around the trunk, v up)."""
    base = mix(np.zeros((S, S, 3), np.float32) + (200, 198, 188), (226, 224, 214), fbm(16, 2, 131))
    rng = np.random.default_rng(133)
    marks = np.zeros((S, S), np.float32)
    for _ in range(420):
        x, y, ln, th = rng.random() * S, rng.random() * S, rng.uniform(12, 60), rng.uniform(2, 4.5)
        d = (wrapdist(YY, y) < th) & (wrapdist(XX, x) < ln / 2)
        marks = np.maximum(marks, d.astype(np.float32) * rng.uniform(.5, 1))
    # the dark "eyes" where branches fell: wide, flat, pointed at both ends
    eyes = np.zeros((S, S), np.float32)
    for _ in range(26):
        x, y, w, hh = rng.random() * S, rng.random() * S, rng.uniform(40, 90), rng.uniform(10, 18)
        dx, dy = wrapdist(XX, x) / (w / 2), wrapdist(YY, y) / (hh / 2)
        eyes = np.maximum(eyes, 1 - smooth(.8, 1.0, dx ** 1.2 + dy ** 2 * (1 + dx)))
    base = mix(base, (40, 38, 36), np.maximum(marks * .8, eyes * .92))
    save('birke_rinde', base)


def laub(name, cols, seed, leaf=(12, 18), count=13000, clumps=8, needle=False):
    """Leaves on a transparent ground (cut out by alpha): sprays of pointed leaves, the lower ones darker, every
    leaf with a pale upper half (light from above). Big enough to read as leaves at the distance of the camera.
    needle: short narrow needles for juniper."""
    big = Image.new('RGBA', (S * 3, S * 3), (0, 0, 0, 0))
    dr = ImageDraw.Draw(big)
    rng = np.random.default_rng(seed)
    dens = fbm(clumps, 2, seed + 1)
    items = []
    for _ in range(count):
        x, y = rng.random() * S, rng.random() * S
        dv = dens[int(y), int(x)]
        if dv < .42:
            continue
        a = rng.random() * math.pi * 2
        l = rng.uniform(*leaf)
        w = l * (rng.uniform(.18, .26) if needle else rng.uniform(.42, .55))
        c = np.array(cols[rng.integers(len(cols))], np.float32) * (.8 + .35 * smooth(.42, .8, dv))   # dense core brighter
        items.append((y, x, a, l, w, c))
    items.sort(key=lambda it: it[0])                      # back to front, so overlaps read
    for y, x, a, l, w, c in items:
        ca, sa = math.cos(a), math.sin(a)
        tip = (ca * l / 2, sa * l / 2)
        out = [(-ca * l / 2, -sa * l / 2), (-sa * w / 2 + ca * l * .05, ca * w / 2 + sa * l * .05), tip, (sa * w / 2 + ca * l * .05, -ca * w / 2 + sa * l * .05)]
        dark = tuple(int(np.clip(v * .62, 0, 255)) for v in c) + (255,)
        lit = tuple(int(np.clip(v + rng.normal(0, 8), 0, 255)) for v in c) + (255,)
        hi = tuple(int(np.clip(v * 1.18 + 12, 0, 255)) for v in c) + (255,)
        for di in (0, S, 2 * S):
            for dj in (0, S, 2 * S):
                pts = [(x + di + px, y + dj + py) for px, py in out]
                dr.polygon(pts, fill=dark)
                inner = [(x + di + px * .82, y + dj + py * .82 - .8) for px, py in out]
                dr.polygon(inner, fill=lit)
                if not needle:
                    dr.polygon([inner[0], inner[1], inner[2]], fill=hi)    # the upper half catches the sky
    crop = np.asarray(big.crop((S, S, 2 * S, 2 * S))).astype(np.float32)
    save(name, crop[..., :3], alpha=np.where(crop[..., 3] > 127, 255, 0))


def gras_buschel():
    """Grass blades for tufts (cut out by alpha): u across, v up; blades rise from the bottom edge."""
    w, h = 512, 512
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    dr = ImageDraw.Draw(im)
    rng = np.random.default_rng(141)
    for _ in range(170):
        x = rng.uniform(10, w - 10)
        ln = rng.uniform(.45, .95) * h
        bend = rng.normal(0, 40) + 30
        c = tuple(int(v) for v in np.clip(np.array((116, 124, 86)) + rng.normal(0, 14, 3), 0, 255)) + (255,)
        pts = [(x + bend * (t ** 2), h - 1 - ln * t) for t in np.linspace(0, 1, 9)]
        for k in range(len(pts) - 1):
            dr.line([pts[k], pts[k + 1]], fill=c, width=max(1, int(5 * (1 - k / 9))))
    a = np.asarray(im).astype(np.float32)
    folder = OUT / 'gras_buschel'
    folder.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.dstack([a[..., :3], np.where(a[..., 3] > 127, 255, 0)]).astype(np.uint8), 'RGBA').save(folder / 'gras_buschel_farbe.png', compress_level=7)
    print('geschrieben gras_buschel', (w, h))


def stroh():
    warp = fbm(6, 2, 151) * 30
    s = np.sin((YY + warp) * 2 * math.pi * 120 / S + fbm(40, 2, 153) * 3) * .5 + .5
    base = mix(np.zeros((S, S, 3), np.float32) + (150, 124, 70), (204, 176, 108), s * .7 + fbm(24, 2, 155) * .3)
    save('stroh', base)


def leinen():
    weave = (np.sin(XX * math.pi / 1.5) + np.sin(YY * math.pi / 1.5)) * 3
    base = mix(np.zeros((S, S, 3), np.float32) + (170, 162, 146), (204, 196, 178), fbm(12, 3, 161)) + weave[..., None]
    save('leinen', base)


def glut():
    """Coals in the fire basket and the hearth: black with glowing cracks; the glow texture carries the cracks."""
    rng = np.random.default_rng(171)
    pts = rng.random((260, 2)).astype(np.float32) * S
    idx, d1, d2 = voronoi(pts)
    edge = d2 - d1
    crack = 1 - smooth(1.5, 7, edge)
    heat = fbm(10, 3, 173)
    base = mix(np.zeros((S, S, 3), np.float32) + (30, 26, 24), (60, 46, 38), heat)
    hot = crack * smooth(.3, .7, heat)
    base = mix(base, (226, 110, 40), hot)
    glow = np.zeros((S, S, 3), np.float32) + np.array((255, 128, 40)) * hot[..., None] * 1.1
    save('glut', base, glow=glow)


def fenster():
    """A small lit window: leaded panes of warm amber (the whole window on one texture, mullions dark)."""
    w = h = 256
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    lit = mix(np.zeros((h, w, 3), np.float32) + (196, 128, 52), (255, 196, 110), smooth(0, 1, 1 - np.hypot(xx - w / 2, yy - h / 2) / 180))
    lead = ((np.abs(((xx + yy) % 48) - 24) < 2) | (np.abs(((xx - yy) % 48) - 24) < 2))
    frame = (xx < 18) | (xx > w - 19) | (yy < 18) | (yy > h - 19) | (np.abs(xx - w / 2) < 7)
    base = np.where(lead[..., None], (60, 44, 30), lit)
    base = np.where(frame[..., None], (52, 40, 30), base)
    glow = np.where((lead | frame)[..., None], 0, lit * .9)
    folder = OUT / 'fenster'
    folder.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), 'RGB').save(folder / 'fenster_farbe.png', compress_level=7)
    Image.fromarray(np.clip(glow, 0, 255).astype(np.uint8), 'RGB').save(folder / 'fenster_leuchten.png', compress_level=7)
    print('geschrieben fenster', (w, h), '+ leuchten')


def wasser():
    """Still dark water of well, trough and barrels: deep blue-grey with the faint pale sky in soft streaks."""
    base = mix(np.zeros((S, S, 3), np.float32) + (32, 44, 54), (58, 74, 86), fbm(4, 4, 181))
    sheen = smooth(.62, .8, stretched(4, 24, 183, 0) * .6 + fbm(8, 3, 185) * .4)
    base = mix(base, (118, 134, 146), sheen * .35)
    save('wasser', base)


def buecher():
    """Book spines on shelves: rows of 0.33 m, muted indigo, rust, ochre, green and brown, some lying."""
    rng = np.random.default_rng(191)
    base = np.zeros((S, S, 3), np.float32) + (40, 30, 24)
    pal = [(58, 66, 110), (120, 60, 46), (156, 120, 64), (70, 88, 62), (96, 70, 50), (130, 118, 96)]
    rh = S / 32 * 1.0
    for r in range(32):
        x = 0
        y0 = r * rh
        while x < S:
            w = rng.uniform(9, 20)
            hgt = rh * rng.uniform(.7, .95)
            c = np.array(pal[rng.integers(len(pal))]) + rng.normal(0, 8, 3)
            base[int(y0 + rh - hgt):int(y0 + rh), int(x):int(min(S, x + w - 1))] = c
            base[int(y0 + rh - hgt * .75):int(y0 + rh - hgt * .7), int(x):int(min(S, x + w - 1))] = (176, 146, 84)
            x += w
    save('buecher', base + grain(22, .3)[..., None])


def keramik():
    base = mix(np.zeros((S, S, 3), np.float32) + (128, 86, 62), (162, 114, 82), fbm(10, 4, 201))
    glaze = fbm(6, 4, 203)
    base = mix(base, (120, 104, 84), smooth(.45, .8, glaze) * .3) + grain(23, .3)[..., None]
    save('keramik', base)


def seil():
    s = np.sin((XX + YY) * 2 * math.pi * 64 / S) * .5 + .5
    base = mix(np.zeros((S, S, 3), np.float32) + (118, 96, 64), (176, 150, 104), s * .8 + fbm(32, 2, 211) * .2)
    save('seil', base)


def kerze():
    base = mix(np.zeros((S, S, 3), np.float32) + (200, 186, 150), (226, 214, 182), fbm(8, 2, 221))
    save('kerze', base)


def nebelmeer():
    """The sea of mist in the valley below the cliffs: soft, bright billows, seen from far above."""
    c = fbm(3, 5, 231, gain=.55)
    b = smooth(.3, .8, c)
    base = mix(np.zeros((S, S, 3), np.float32) + (150, 160, 174), (226, 232, 238), b)
    save('nebelmeer', base)


def decal(name, seed, kind):
    """Flat cover for the floor (blended by alpha): moss, cracks, straw, leaves of the birches, soot, slate chips."""
    a = np.zeros((S, S), np.float32)
    rgb = np.zeros((S, S, 3), np.float32)
    rng = np.random.default_rng(seed)
    if kind == 'moos':
        d = np.hypot(XX - S / 2, YY - S / 2) / (S / 2)
        m = smooth(.35, .7, fbm(8, 4, seed) * .6 + (1 - d) * .55)
        a = m * 220
        rgb = mix(np.zeros((S, S, 3)) + (66, 82, 52), (104, 118, 72), fbm(30, 2, seed + 1))
    elif kind == 'risse':
        im = Image.new('L', (S, S), 0)
        dr = ImageDraw.Draw(im)
        for _ in range(9):
            x, y, ang = rng.random() * S * .6 + S * .2, rng.random() * S * .6 + S * .2, rng.random() * 6.3
            wd = rng.uniform(4, 7)
            for _ in range(24):
                nx, ny = x + math.cos(ang) * 16, y + math.sin(ang) * 16
                dr.line([(x, y), (nx, ny)], fill=255, width=max(2, int(wd)))
                if rng.random() < .12:                       # a short branch
                    b = ang + rng.choice([-1, 1]) * rng.uniform(.6, 1.1)
                    dr.line([(x, y), (x + math.cos(b) * 40, y + math.sin(b) * 40)], fill=255, width=max(2, int(wd * .6)))
                x, y, ang, wd = nx, ny, ang + rng.normal(0, .45), wd * .96
        a = np.asarray(im.filter(ImageFilter.GaussianBlur(1.0))).astype(np.float32) * .9
        rgb = np.zeros((S, S, 3)) + (36, 38, 44)
    elif kind == 'stroh':
        im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        dr = ImageDraw.Draw(im)
        for _ in range(1800):
            r = abs(rng.normal(0, S * .22))
            t = rng.random() * 6.3
            x, y = S / 2 + math.cos(t) * r, S / 2 + math.sin(t) * r * .8
            ang, ln = rng.random() * 6.3, rng.uniform(10, 30)
            c = tuple(int(v) for v in np.clip(np.array((190, 160, 96)) + rng.normal(0, 16, 3), 0, 255)) + (255,)
            dr.line([(x, y), (x + math.cos(ang) * ln, y + math.sin(ang) * ln)], fill=c, width=2)
        arr = np.asarray(im).astype(np.float32)
        rgb, a = arr[..., :3], arr[..., 3]
    elif kind == 'laub':
        im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        dr = ImageDraw.Draw(im)
        for _ in range(700):
            r = abs(rng.normal(0, S * .24))
            t = rng.random() * 6.3
            x, y = S / 2 + math.cos(t) * r, S / 2 + math.sin(t) * r
            l = rng.uniform(6, 11)
            c = [(176, 150, 64), (148, 140, 70), (186, 120, 52), (120, 120, 64)][rng.integers(4)]
            c = tuple(int(np.clip(v + rng.normal(0, 10), 0, 255)) for v in c) + (255,)
            ang = rng.random() * 6.3
            dr.ellipse([x - l, y - l * .55, x + l, y + l * .55], fill=c)
        arr = np.asarray(im.rotate(0)).astype(np.float32)
        rgb, a = arr[..., :3], arr[..., 3]
    elif kind == 'russ':
        d = np.hypot(XX - S / 2, YY - S / 2) / (S / 2)
        a = (1 - smooth(.2, 1, d + (fbm(6, 3, seed) - .5) * .5)) * 200
        rgb = np.zeros((S, S, 3)) + (24, 22, 22)
    elif kind == 'splitt':
        im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        dr = ImageDraw.Draw(im)
        for _ in range(900):
            r = abs(rng.normal(0, S * .2))
            t = rng.random() * 6.3
            x, y = S / 2 + math.cos(t) * r, S / 2 + math.sin(t) * r
            s = rng.uniform(4, 12)
            pts = [(x + math.cos(k * 2.1 + rng.random()) * s, y + math.sin(k * 2.1 + rng.random()) * s * .6) for k in range(3)]
            c = tuple(int(v) for v in np.clip(np.array((96, 102, 114)) + rng.normal(0, 14, 3), 0, 255)) + (255,)
            dr.polygon(pts, fill=c)
        arr = np.asarray(im).astype(np.float32)
        rgb, a = arr[..., :3], arr[..., 3]
    # the edge of every decal fades out, so its square never shows
    d = np.maximum(np.abs(XX - S / 2), np.abs(YY - S / 2)) / (S / 2)
    a = a * (1 - smooth(.8, .98, d))
    save('decal_' + kind, rgb, alpha=a)


JOBS = {
    'boden_schieferplatten': boden_schieferplatten, 'boden_kopfstein': boden_kopfstein, 'boden_quader': boden_quader,
    'boden_fliesen': boden_fliesen, 'boden_grasnarbe': boden_grasnarbe, 'schiefer_fels': schiefer_fels,
    'schiefer_mauer': schiefer_mauer, 'schiefer_quader': schiefer_quader, 'schiefer_dach': schiefer_dach,
    'esche_holz': lambda: wood('esche_holz', (84, 72, 64), (134, 120, 106), 241),
    'esche_bretter': lambda: wood('esche_bretter', (80, 68, 60), (128, 114, 100), 243, planks=12),
    'holz_dunkel': lambda: wood('holz_dunkel', (52, 40, 32), (88, 70, 54), 245),
    'eisen': eisen, 'messing': messing,
    'indigo_stoff': lambda: cloth('indigo_stoff', (58, 58, 94), (96, 94, 138), 251), 'indigo_banner': indigo_banner,
    'birke_rinde': birke_rinde,
    'birke_laub': lambda: laub('birke_laub', [(146, 146, 70), (164, 156, 74), (120, 130, 64), (180, 164, 78), (104, 118, 60)], 261),
    'wacholder': lambda: laub('wacholder', [(66, 92, 76), (80, 106, 84), (58, 78, 68)], 263, leaf=(9, 14), count=26000, clumps=12, needle=True),
    'gras_buschel': gras_buschel, 'stroh': stroh, 'leinen': leinen, 'glut': glut, 'fenster': fenster, 'wasser': wasser,
    'buecher': buecher, 'keramik': keramik, 'seil': seil, 'kerze': kerze, 'nebelmeer': nebelmeer,
    'decal_moos': lambda: decal('moos', 301, 'moos'), 'decal_risse': lambda: decal('risse', 303, 'risse'),
    'decal_stroh': lambda: decal('stroh', 305, 'stroh'), 'decal_laub': lambda: decal('laub', 307, 'laub'),
    'decal_russ': lambda: decal('russ', 309, 'russ'), 'decal_splitt': lambda: decal('splitt', 311, 'splitt'),
}


def main():
    only = sys.argv[sys.argv.index('--only') + 1:] if '--only' in sys.argv else list(JOBS)
    for k in only:
        JOBS[k]()


if __name__ == '__main__':
    main()
