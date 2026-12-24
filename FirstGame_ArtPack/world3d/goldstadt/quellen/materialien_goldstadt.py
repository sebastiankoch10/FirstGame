"""Materials of the desert level "Die Pyramide über der goldenen Stadt" (Claude, 24.12.2026; places C and F of the user).

Every texture is computed and tiles without a seam; the helpers are those of the castle
(nebelgrat/quellen/materialien_nebelgrat.py). Colours of the template: sand ochre, sandstone gold, dull gold, a cool dark
abyss, turquoise for everything magic. Floors stay calm and of low contrast so that figures and warnings read on them.

  python FirstGame_ArtPack/world3d/goldstadt/quellen/materialien_goldstadt.py [--only NAME ...]

Writes materialien/<name>/<name>_farbe.png (RGBA where the alpha cuts the shape) and, for what glows,
<name>_leuchten.png. The ground materials repeat every 8 m (1024 texels), the materials of the pieces carry 96 texels
a metre.
"""
from __future__ import annotations

import importlib.util
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location('werkbank_material', ROOT.parent / 'nebelgrat/quellen/materialien_nebelgrat.py')
m = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(m)
m.OUT = ROOT / 'materialien'
S, XX, YY = m.S, m.XX, m.YY
fbm, mix, smooth, relief, grain, tone, save = m.fbm, m.mix, m.smooth, m.relief, m.grain, m.tone, m.save

SAND, SAND_DARK, SAND_LIGHT = (201, 160, 92), (168, 124, 70), (226, 190, 122)
STONE, STONE_DARK = (198, 164, 100), (112, 84, 54)
GOLD, GOLD_DARK, GOLD_LIGHT = (206, 162, 58), (104, 72, 28), (246, 214, 120)
TURQUOISE = (64, 226, 204)


def flat(colour):
    return np.zeros((S, S, 3), np.float32) + np.array(colour, np.float32)


# ------------------------------------------------------------------ ground (8 m a tile)
def ripples(waves, seed, bend=1.0):
    """Wind ripples of sand as a height field in [0, 1]: crests that run across the tile, fork and die away. The
    phase grows by whole numbers over the tile, so it wraps."""
    warp = (fbm(3, 3, seed) - .5) * 5.5 * bend + (fbm(9, 2, seed + 1) - .5) * 1.2 * bend
    t = (XX * 1 + YY * waves) / S + warp
    fr = t - np.floor(t)
    crest = np.where(fr < .68, fr / .68, (1 - fr) / .32)          # a long windward slope, a short lee face
    return crest * (.55 + .45 * fbm(5, 3, seed + 2))


def boden_sand():
    """Dune sand with wind ripples of about 0.35 m, calm; a few darker damp hollows, no stones."""
    h = ripples(23, 11) * 2.4 + fbm(4, 3, 13) * 6 + fbm(40, 2, 14) * .6
    base = mix(flat(SAND_DARK), SAND_LIGHT, .34 + .4 * fbm(3, 4, 15) + .1 * ripples(23, 11))
    base = base + grain(16, .4)[..., None]
    base = base * relief(h, .45)[..., None]     # weak ripples: enemies and warnings must read on it
    save('boden_sand', base)


def boden_pflaster():
    """Golden paving of the city: square slabs of 1 m in a straight bond, worn joints filled with sand, every few slabs
    an engraved rosette, low contrast."""
    n = 8
    w = S / n
    col, row = np.floor(XX / w), np.floor(YY / w)
    lx, ly = XX - col * w, YY - row * w
    sid = (row * n + col).astype(np.int32)
    cols = tone(STONE, 7, 0, 21, n * n, hue_k=.06)
    wob = (fbm(18, 3, 23) - .5) * 5
    dist = np.minimum(np.minimum(lx, w - lx), np.minimum(ly, w - ly)) + wob
    base = cols[sid] + grain(22, .6)[..., None] + (fbm(7, 3, 25)[..., None] - .5) * 16
    h = smooth(0, 16, dist) * 3 + fbm(24, 3, 27) * 1.8
    # rosettes: two rings and eight petals, carved a little into some slabs
    rng = np.random.default_rng(29)
    pick = rng.random(n * n) < .1
    cx, cy = lx - w / 2, ly - w / 2
    r, a = np.hypot(cx, cy), np.arctan2(cy, cx)
    petal = np.abs(np.sin(a * 4)) * 26 + 14
    carve = ((np.abs(r - 44) < 1.6) | (np.abs(r - 12) < 1.6) | ((np.abs(r - petal) < 1.5) & (r < 42))) & pick[sid]
    carve = ndimage.gaussian_filter(carve.astype(np.float32), .8, mode='wrap')
    h = h - carve * 1.5
    base = base * relief(h, .6)[..., None]
    base = mix(base, STONE_DARK, carve * .45)
    joint = 1 - smooth(1.4, 4.2, dist)
    sand = mix(flat(SAND_DARK), SAND, fbm(14, 2, 31))
    base = mix(base, sand * .82, joint * .95)
    drift = smooth(.55, .8, fbm(5, 4, 33))                           # sand blown into the corners
    base = mix(base, sand, drift * .55)
    save('boden_pflaster', base)


def boden_block():
    """Top of the floating blocks and of the bridges: a few very large weathered sandstone slabs, cracks with sand."""
    rng = np.random.default_rng(41)
    pts = m.relax(rng.random((14, 2)).astype(np.float32) * S, 2)
    idx, d1, d2 = m.voronoi(pts, warp=40, seed=41)
    edge = d2 - d1
    cols = tone((190, 154, 94), 6, 0, 43, len(pts), hue_k=.05)
    strata = m.stretched(4, 60, 45, 2)
    base = cols[idx] + grain(24, .7)[..., None] + (strata[..., None] - .5) * 14 + (fbm(6, 3, 47)[..., None] - .5) * 14
    h = smooth(1, 30, edge) * 3.5 + fbm(18, 3, 49) * 2.4 + strata * 1.2
    base = base * relief(h, .5)[..., None]
    crack = 1 - smooth(1.2, 5.5, edge)
    base = mix(base, (112, 84, 56), crack * .7)
    save('boden_block', base)


def boden_decke():
    """The painted ceiling one fights on inside the pyramid: deep blue plaster with rows of golden five pointed stars
    (as in old tombs), worn, a little cracked."""
    base = mix(flat((50, 68, 116)), (72, 96, 146), fbm(5, 4, 51)) + grain(26, .5)[..., None]
    im = Image.new('L', (S, S), 0)
    d = ImageDraw.Draw(im)
    n = 16
    for r in range(n):
        for c in range(n):
            cx, cy = (c + .5 + (r % 2) * .5) * S / n, (r + .5) * S / n
            pts = []
            for k in range(10):
                rad = 15 if k % 2 == 0 else 5
                ang = -math.pi / 2 + k * math.pi / 5
                pts.append((cx + rad * math.cos(ang), cy + rad * math.sin(ang)))
            for ox in (-S, 0, S):
                d.polygon([(x + ox, y) for x, y in pts], fill=255)
    star = np.asarray(im.filter(ImageFilter.GaussianBlur(.7)), np.float32) / 255
    worn = smooth(.25, .6, fbm(12, 4, 53))
    base = mix(base, mix(flat(GOLD), GOLD_LIGHT, fbm(20, 2, 55)), star * (.45 + .55 * worn))
    rng = np.random.default_rng(57)
    pts = rng.random((22, 2)).astype(np.float32) * S
    _, d1, d2 = m.voronoi(pts, warp=60, seed=57)
    crack = (1 - smooth(.6, 2.6, d2 - d1)) * smooth(.4, .7, fbm(4, 3, 59))
    base = mix(base, (14, 18, 34), crack * .8)
    save('boden_decke', base)


# ------------------------------------------------------------------ pieces (96 texels a metre)
def sandstein_mauer():
    """Coursed ashlar of golden sandstone: rows of half a metre, darker joints, wind worn faces."""
    sid, lx, ly, sw, sh, n = m.courses(61, 44, 56, 78, 140)
    cols = tone(STONE, 9, 0, 63, n, hue_k=.07)
    base = cols[sid] + grain(27, .7)[..., None] + (fbm(8, 3, 65)[..., None] - .5) * 16
    wob = (fbm(22, 2, 67) - .5) * 4
    dist = np.minimum(np.minimum(lx, sw - lx), np.minimum(ly, sh - ly)) + wob
    h = smooth(0, 14, dist) * 5 + m.stretched(6, 120, 69, 0) * 2.2 + fbm(30, 2, 71) * 1.6
    base = base * relief(h, .65)[..., None]
    base = mix(base, STONE_DARK, (1 - smooth(1.4, 3.6, dist)) * .9)
    save('sandstein_mauer', base)


def sandstein_quader():
    """Large dressed blocks, paler: the floating blocks, obelisks, the pyramid. Fine horizontal layers of the stone."""
    sid, lx, ly, sw, sh, n = m.courses(73, 120, 136, 190, 260)
    cols = tone((212, 178, 112), 6, 0, 75, n, hue_k=.05)
    layers = m.stretched(4, 90, 77, 0)
    base = cols[sid] + grain(28, .6)[..., None] + (layers[..., None] - .5) * 16 + (fbm(5, 3, 79)[..., None] - .5) * 12
    dist = np.minimum(np.minimum(lx, sw - lx), np.minimum(ly, sh - ly)) + (fbm(20, 2, 81) - .5) * 5
    h = smooth(0, 20, dist) * 5 + layers * 2 + fbm(26, 2, 83) * 1.4
    base = base * relief(h, .6)[..., None]
    base = mix(base, STONE_DARK, (1 - smooth(1.6, 4.4, dist)) * .9)
    save('sandstein_quader', base)


def sandstein_fels():
    """The walls of the crack: red brown and ochre strata, broken ledges, darker downwards is left to the light."""
    warp = fbm(3, 4, 85) * 1.4 + fbm(12, 2, 86) * .12
    t = YY / S * 9 + warp
    fr = t - np.floor(t)
    band = np.random.default_rng(87).random(64)[(np.floor(t).astype(np.int32)) % 9]
    base = mix(flat((132, 86, 58)), (198, 150, 96), band[..., None] * .7 + fbm(6, 3, 89)[..., None] * .3)
    h = np.where(fr < .85, fr / .85, (1 - fr) / .15) * 8 + fbm(20, 3, 91) * 3
    rng = np.random.default_rng(93)
    pts = rng.random((40, 2)).astype(np.float32) * S
    _, d1, d2 = m.voronoi(pts, warp=70, seed=93, sx=1.8)
    crack = 1 - smooth(1, 5, d2 - d1)
    base = base + grain(29, .8)[..., None]
    base = base * relief(h - crack * 3, .6)[..., None]
    base = mix(base, (70, 46, 34), crack * .7)
    save('sandstein_fels', base)


def gold():
    """Dull old gold of statues, roofs and trims: hammered, dark in the hollows, fine cracks, a soft baked sheen."""
    base = mix(flat(GOLD_DARK), GOLD, smooth(.15, .75, fbm(7, 4, 95)))
    sheen = smooth(.55, .9, m.stretched(3, 18, 97, 2) * .6 + fbm(5, 3, 99) * .4)
    base = mix(base, GOLD_LIGHT, sheen * .55) + grain(30, .35)[..., None]
    base = base * relief(fbm(44, 2, 101) * 2.4, .5)[..., None]
    rng = np.random.default_rng(103)
    pts = rng.random((70, 2)).astype(np.float32) * S
    _, d1, d2 = m.voronoi(pts, warp=50, seed=103)
    crack = (1 - smooth(.5, 2.2, d2 - d1)) * smooth(.35, .6, fbm(5, 3, 105))
    base = mix(base, (58, 38, 18), crack * .8)
    save('gold', base)


def putz():
    """Plaster of the houses: warm ochre, soft stains, darker and sandier towards the foot (v runs upward)."""
    base = mix(flat((196, 158, 100)), (226, 192, 132), fbm(5, 4, 107)) + grain(31, .5)[..., None]
    stain = smooth(.55, .8, fbm(9, 4, 109))
    base = mix(base, (158, 118, 76), stain * .4)
    rng = np.random.default_rng(111)
    pts = rng.random((16, 2)).astype(np.float32) * S
    _, d1, d2 = m.voronoi(pts, warp=80, seed=111)
    crack = (1 - smooth(.5, 2.4, d2 - d1)) * smooth(.45, .7, fbm(4, 3, 113))
    base = base * relief(fbm(30, 3, 115) * 1.6, .5)[..., None]
    base = mix(base, (112, 82, 54), crack * .7)
    save('putz', base)


def dach():
    """Flat roofs: packed clay, cooler and darker than the walls, hair cracks, sand in the corners."""
    base = mix(flat((132, 110, 90)), (166, 140, 110), fbm(6, 4, 117)) + grain(32, .6)[..., None]
    rng = np.random.default_rng(119)
    pts = m.relax(rng.random((90, 2)).astype(np.float32) * S, 1)
    _, d1, d2 = m.voronoi(pts, warp=30, seed=119)
    crack = 1 - smooth(.6, 2.6, d2 - d1)
    base = base * relief(fbm(28, 2, 121) * 1.5 - crack * 1.5, .5)[..., None]
    base = mix(base, (86, 68, 54), crack * .75)
    base = mix(base, SAND, smooth(.6, .85, fbm(5, 3, 123)) * .5)
    save('dach', base)


def bronze():
    """Aged bronze of bowls, collars and fittings: brown with green patina in the hollows."""
    base = mix(flat((98, 70, 40)), (156, 116, 62), fbm(10, 3, 125))
    pat = smooth(.58, .8, fbm(8, 4, 127))
    base = mix(base, (74, 132, 112), pat * .5) + grain(33, .4)[..., None]
    base = base * relief(fbm(46, 2, 129) * 2.2, .5)[..., None]
    save('bronze', base)


def glyphs(seed, cells=4, size=S, thick=11):
    """A sheet of cells x cells signs: each a few straight strokes on a small grid, like the signs on the blocks."""
    rng = np.random.default_rng(seed)
    im = Image.new('L', (size, size), 0)
    d = ImageDraw.Draw(im)
    c = size / cells
    for gy in range(cells):
        for gx in range(cells):
            nodes = [(gx * c + c * (.24 + .26 * i), gy * c + c * (.2 + .2 * j)) for j in range(4) for i in range(3)]
            at = int(rng.integers(0, 12))
            for _ in range(int(rng.integers(4, 7))):
                i, j = at % 3, at // 3
                step = [(1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, 1)][int(rng.integers(0, 6))]
                ni, nj = min(2, max(0, i + step[0])), min(3, max(0, j + step[1]))
                to = nj * 3 + ni
                if to != at:
                    d.line([nodes[at], nodes[to]], fill=255, width=thick)
                    d.ellipse((nodes[to][0] - thick / 2, nodes[to][1] - thick / 2, nodes[to][0] + thick / 2, nodes[to][1] + thick / 2), fill=255)
                at = to if rng.random() < .8 else int(rng.integers(0, 12))
    return np.asarray(im.filter(ImageFilter.GaussianBlur(1.0)), np.float32) / 255


def zeichen():
    """Sixteen carved signs on dressed sandstone (4 x 4 on one sheet, a piece shows one cell); the glow texture carries
    the turquoise light in the carving."""
    g = glyphs(131, thick=19)
    base = mix(flat((204, 170, 106)), (184, 150, 92), fbm(6, 3, 133)) + grain(34, .6)[..., None]
    wide = ndimage.gaussian_filter(g, 5)
    base = base * relief(-g * 4 + fbm(26, 2, 135) * 1.2, .6)[..., None]
    base = mix(base, (40, 96, 92), g * .85)
    base = mix(base, TURQUOISE, np.clip(wide - g, 0, 1) * .25)
    glow = np.zeros((S, S, 3), np.float32) + np.array(TURQUOISE, np.float32) * np.clip(g * 1.0 + wide * .35, 0, 1)[..., None]
    save('zeichen', base, glow=glow)


def decal_zeichen():
    """The same sixteen signs for the floor: only the carving and its turquoise halo, the paving shows through."""
    g = glyphs(131, thick=19)
    wide = ndimage.gaussian_filter(g, 5)
    far = ndimage.gaussian_filter(g, 20)
    base = mix(flat((34, 84, 84)), TURQUOISE, np.clip(wide * 1.3 - g, 0, 1) * .7)
    glow = np.zeros((S, S, 3), np.float32) + np.array(TURQUOISE, np.float32) * np.clip(g * 1.0 + wide * .4, 0, 1)[..., None]
    save('decal_zeichen', base, alpha=np.clip(g * 1.1 + wide * .7 + far * .5, 0, 1) * 245, glow=glow)


def fenster():
    """A lit window of the city: a pointed opening with a golden lattice, warm light behind it."""
    w = h = 256
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    arch = (np.abs(xx - w / 2) < 78) & ((yy > 96) | (np.hypot(xx - w / 2, yy - 96) < 78))
    lit = mix(np.zeros((h, w, 3), np.float32) + (214, 132, 44), (255, 214, 130), smooth(0, 1, 1 - np.hypot(xx - w / 2, yy - 150) / 170))
    lattice = (np.abs(((xx + yy) % 40) - 20) < 2.2) | (np.abs(((xx - yy) % 40) - 20) < 2.2)
    wall = mix(np.zeros((h, w, 3), np.float32) + (196, 158, 100), (170, 132, 82), fbm(6, 3, 137, size=256))
    rim = ndimage.binary_dilation(arch, iterations=9) & ~arch
    base = np.where(arch[..., None], np.where(lattice[..., None], (96, 66, 26), lit), wall)
    base = np.where(rim[..., None], (212, 170, 70), base)
    glow = np.where((arch & ~lattice)[..., None], lit * .95, 0)
    folder = m.OUT / 'fenster'
    folder.mkdir(parents=True, exist_ok=True)
    Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), 'RGB').save(folder / 'fenster_farbe.png', compress_level=7)
    Image.fromarray(np.clip(glow, 0, 255).astype(np.uint8), 'RGB').save(folder / 'fenster_leuchten.png', compress_level=7)
    print('geschrieben fenster', (w, h), '+ leuchten')


def sandfall():
    """A sheet of falling sand: long streaks along v, thin at the edges (alpha); the game lets it run."""
    streak = m.stretched(4, 90, 139, 1) * .6 + m.stretched(9, 200, 141, 1) * .4
    base = mix(flat(SAND_DARK), SAND_LIGHT, smooth(.2, .8, streak)) + grain(35, .4)[..., None]
    side = np.minimum(XX, S - 1 - XX) / (S * .5)
    alpha = smooth(0, .5, side) * (.55 + .45 * smooth(.25, .7, streak)) * 255
    save('sandfall', base, alpha=alpha)


def sandstrom():
    """The stream of sand that flows upward: brighter, with turquoise sparks in the glow texture."""
    streak = m.stretched(3, 70, 143, 1) * .6 + m.stretched(8, 180, 145, 1) * .4
    base = mix(flat(SAND_DARK), (232, 200, 136), smooth(.25, .85, streak))
    side = np.minimum(XX, S - 1 - XX) / (S * .5)
    alpha = smooth(0, .5, side) * (.58 + .42 * smooth(.2, .7, streak)) * 255     # a full body, frayed only at its sides
    sparks = smooth(.86, .95, fbm(70, 2, 147)) * smooth(.4, .8, streak)
    glow = np.zeros((S, S, 3), np.float32) + np.array(TURQUOISE, np.float32) * sparks[..., None] + np.array((120, 96, 40), np.float32) * smooth(.5, .9, streak)[..., None]
    save('sandstrom', base, alpha=alpha, glow=glow)


def tiefe():
    """What fills the crack far below: cool blue haze with faint warm lights of the city under it."""
    base = mix(flat((20, 26, 48)), (40, 52, 84), fbm(4, 4, 149))
    lights = smooth(.8, .92, fbm(60, 2, 151)) * smooth(.45, .7, fbm(5, 3, 153))
    base = mix(base, (236, 170, 84), lights * .7)
    glow = np.zeros((S, S, 3), np.float32) + np.array((255, 178, 90), np.float32) * lights[..., None] * .8
    save('tiefe', base, glow=glow)


# ------------------------------------------------------------------ the city in the depth: its light is in the pictures
WARM = (255, 176, 84)


def haus_tief():
    """Walls of the city below, 10.7 m a tile with the street at the foot: rows of pointed windows, many of them lit,
    warm light of the street on the lowest three metres."""
    rng = np.random.default_rng(301)
    base = mix(flat((172, 136, 96)), (142, 110, 82), fbm(6, 3, 303)) + grain(38, .5)[..., None]
    lit, dark = np.zeros((S, S), np.float32), np.zeros((S, S), np.float32)
    nx, ny = 8, 5
    w, h = S / nx, S / ny
    for j in range(ny):
        for i in range(nx):
            if rng.random() < .14:
                continue
            cx, foot = (i + .5) * w, S - (j + .24) * h
            hw, hh = 21, 74 if rng.random() < .7 else 52
            top = foot - hh
            inside = (np.abs(XX - cx) < hw) & (YY < foot) & ((YY > top + hw) | (np.hypot(XX - cx, YY - top - hw) < hw))
            (lit if rng.random() < .62 else dark)[inside] = 1
    halo = ndimage.gaussian_filter(lit, 16, mode='wrap')
    street = smooth(.62, 1.0, YY / S) ** 1.6
    base = mix(base, (44, 34, 40), dark * .8)
    base = mix(base, (255, 214, 130), lit)
    base = mix(base, (214, 140, 72), np.clip(halo * .5 + street * .35, 0, 1) * (1 - lit))
    glow = np.array(WARM, np.float32) * np.clip(lit * 1.0 + halo * .32 * (1 - lit) + street * .3, 0, 1)[..., None]
    save('haus_tief', base, glow=glow)


def dach_tief():
    """Flat roofs of the city below, seen from above: pale terraces with seams, here and there a lit lattice, a lamp."""
    rng = np.random.default_rng(311)
    base = mix(flat((184, 146, 98)), (150, 116, 84), fbm(5, 3, 313)) + grain(39, .5)[..., None]
    seam = (np.minimum(XX % 171, 171 - XX % 171) < 2.4) | (np.minimum(YY % 171, 171 - YY % 171) < 2.4)
    base = mix(base, (104, 80, 64), ndimage.gaussian_filter(seam.astype(np.float32), 1.2) * .6)
    lit, lamp = np.zeros((S, S), np.float32), np.zeros((S, S), np.float32)
    for _ in range(9):
        cx, cy = rng.uniform(60, S - 60, 2)
        if rng.random() < .5:
            lit[(np.abs(XX - cx) < 34) & (np.abs(YY - cy) < 34)] = 1
        else:
            lamp += np.exp(-(((XX - cx) ** 2 + (YY - cy) ** 2) / (2 * 34 ** 2)))
    lattice = ((XX + YY) % 22 < 4) | ((XX - YY) % 22 < 4)
    lit = lit * np.where(lattice, .25, 1)
    halo = ndimage.gaussian_filter(lit, 20, mode='wrap')
    base = mix(base, (255, 206, 122), np.clip(lit + lamp * .5, 0, 1))
    glow = np.array(WARM, np.float32) * np.clip(lit * .95 + halo * .4 + lamp * .55, 0, 1)[..., None]
    save('dach_tief', base, glow=glow)


def gasse_tief():
    """Streets of the city below: dark paving and pools of warm light under the lamps, a bright point in each."""
    rng = np.random.default_rng(321)
    base = mix(flat((116, 88, 70)), (86, 68, 66), fbm(7, 3, 323)) + grain(40, .5)[..., None]
    pool, point = np.zeros((S, S), np.float32), np.zeros((S, S), np.float32)
    n = 4
    for j in range(n):
        for i in range(n):
            cx, cy = (i + .5) * S / n + rng.uniform(-40, 40), (j + .5) * S / n + rng.uniform(-40, 40)
            dx = np.minimum(np.abs(XX - cx), S - np.abs(XX - cx))
            dy = np.minimum(np.abs(YY - cy), S - np.abs(YY - cy))
            r2 = dx ** 2 + dy ** 2
            pool += np.exp(-r2 / (2 * 78 ** 2)) * rng.uniform(.6, 1)
            point += np.exp(-r2 / (2 * 11 ** 2))
    base = mix(base, (232, 164, 88), np.clip(pool * .7, 0, 1))
    glow = np.array(WARM, np.float32) * np.clip(pool * .55 + point, 0, 1)[..., None]
    save('gasse_tief', base, glow=glow)


def kanal_tief():
    """Canals and basins of the city below: turquoise water that shines, calm streaks."""
    streak = m.stretched(12, 5, 331, 2)
    base = mix(flat((18, 96, 104)), (74, 206, 196), smooth(.35, .8, streak))
    glow = np.array(TURQUOISE, np.float32) * (.3 + .5 * smooth(.4, .85, streak))[..., None]
    save('kanal_tief', base, glow=glow)


def decal_sand():
    """A drift of sand that lies on the paving: thick in the middle with wind ripples, thin and broken at its rim."""
    r = np.hypot((XX - S / 2) / (S * .46), (YY - S / 2) / (S * .40))
    edge = r + (fbm(5, 3, 161) - .5) * .5 + (fbm(18, 2, 163) - .5) * .16
    alpha = (1 - smooth(.52, 1.0, edge)) * (.82 + .18 * fbm(40, 2, 165))
    h = ripples(7, 167, .7)
    base = mix(flat(SAND_DARK), SAND_LIGHT, smooth(.1, .95, h)) * relief(h * 2.2, .5)[..., None] + grain(37, .5)[..., None]
    save('decal_sand', base, alpha=alpha * 255)


def decal_riss():
    """Cracks in the paving: a few dark branching lines, sand in the widest of them."""
    rng = np.random.default_rng(171)
    im = Image.new('L', (S, S), 0)
    d = ImageDraw.Draw(im)

    def crack(x, y, a, n, w):
        for _ in range(n):
            a += rng.normal(0, .45)
            nx, ny = x + math.cos(a) * 34, y + math.sin(a) * 34
            if math.hypot(nx - S / 2, ny - S / 2) > S * .46:
                return
            d.line([(x, y), (nx, ny)], fill=255, width=max(2, int(w)))
            if w > 3 and rng.random() < .22:
                crack(nx, ny, a + rng.choice((-1, 1)) * rng.uniform(.6, 1.2), n // 2, w * .6)
            x, y, w = nx, ny, w * .97

    for k in range(5):
        crack(S / 2 + rng.normal(0, 30), S / 2 + rng.normal(0, 30), k * math.tau / 5 + rng.normal(0, .3), 16, 9)
    g = np.asarray(im.filter(ImageFilter.GaussianBlur(1.6)), np.float32) / 255
    wide = ndimage.gaussian_filter(g, 7)
    base = mix(flat((54, 40, 28)), SAND_DARK, np.clip(wide * 1.6 - g, 0, 1))
    save('decal_riss', base, alpha=np.clip(g * 1.25 + wide * .55, 0, 1) * 235)


def decal_glas():
    """The glass of the windows in the floor: nearly clear, a cool tint, slanting streaks of light, dust at its seams."""
    t = (XX + YY) / S * 2                                            # slanting: whole repeats, so it tiles
    streak = smooth(.62, .9, .5 + .5 * np.cos(t * math.tau + (fbm(3, 2, 401) - .5) * 1.6)) * (.5 + .5 * fbm(6, 3, 403))
    dust = smooth(.5, .85, fbm(6, 4, 405))
    base = mix(flat((120, 170, 178)), (226, 238, 224), streak)
    base = mix(base, SAND, dust * .5)
    save('decal_glas', base, alpha=np.clip(.05 + .15 * streak + .10 * dust, 0, 1) * 255)


def mosaic(name, seed, colour):
    """A round mosaic of small stones laid in rings; colour(ring 0 to 1, angle in turns) gives the picture. Stones are
    missing here and there, its rim is broken and sand lies on it."""
    rng = np.random.default_rng(seed)
    dx, dy = XX - S / 2, YY - S / 2
    rad, ang = np.hypot(dx, dy), (np.arctan2(dy, dx) / math.tau) % 1.0
    R, step = S * .485, 15.5
    ring = np.floor(rad / step).astype(np.int32)
    count = np.maximum(6, np.round(math.tau * (ring + .5) * step / (step * 1.12))).astype(np.int32)
    turn = (ang * count + (ring % 2) * .5) % count
    cell = np.floor(turn).astype(np.int32)
    fr, fa = rad / step - ring, turn - cell
    arc = (ring + .5) * step * math.tau / count
    seam = np.minimum(np.minimum(fr, 1 - fr) * step, np.minimum(fa, 1 - fa) * arc)
    sid = ring * 512 + cell
    noise = rng.random(int(sid.max()) + 1)[sid]
    base = colour((ring + .5) * step / R, ((cell + .5 - (ring % 2) * .5) / count) % 1.0) * (.82 + .32 * noise)[..., None]
    base = base + grain(41, .5)[..., None]
    base = base * relief(smooth(0, 4, seam) * 2.2, .5)[..., None]
    base = mix(base, (92, 70, 48), (1 - smooth(.8, 2.4, seam)) * .85)
    base = mix(base, mix(flat(SAND_DARK), SAND, fbm(14, 2, seed + 1)), smooth(.56, .78, fbm(5, 4, seed + 2)) * .75)
    gone = (rng.random(int(sid.max()) + 1)[sid] < .03 + .5 * smooth(.86, 1.0, rad / R))
    alpha = np.where((rad < R) & ~gone, 1.0, 0.0)
    alpha = ndimage.gaussian_filter(alpha.astype(np.float32), .9)
    save(name, base, alpha=alpha * 245)


LAPIS, NIGHT, CREAM, RUST, TEAL, INLAY = (52, 74, 128), (34, 44, 84), (222, 200, 156), (150, 74, 52), (66, 142, 138), (208, 164, 70)


def decal_mosaik_sonne():
    """The sun: a golden disc, long and short rays on lapis, a wave of teal, a rust red border."""
    def colour(r, a):
        c = flat(LAPIS)
        wave = np.abs((a * 16) % 1 - .5) * 2                         # 16 rays
        long = np.where((np.floor(a * 16) % 2) == 0, 1.0, .72)
        c[(r < .30 + .40 * long * wave) & (r > .24)] = INLAY
        c[r < .24] = CREAM
        c[r < .20] = INLAY
        c[r < .08] = RUST
        c[(r > .74) & (r < .78)] = CREAM
        c[(r >= .78) & (r < .90)] = TEAL
        c[(r >= .78) & (r < .78 + .12 * (.5 + .5 * np.sin(a * math.tau * 28)))] = NIGHT
        c[r >= .90] = RUST
        c[(r > .93) & (r < .96)] = CREAM
        return c
    mosaic('decal_mosaik_sonne', 411, colour)


def decal_mosaik_nacht():
    """The night: an eye in the middle, stars on dark blue, the phases of the moon in the border."""
    def colour(r, a):
        x, y = r * np.cos(a * math.tau), r * np.sin(a * math.tau)
        c = flat(NIGHT)
        eye = np.abs(y) < .24 * (1 - (x / .5) ** 2)
        c[(np.abs(y) < .30 * (1 - (x / .56) ** 2))] = INLAY
        c[eye] = CREAM
        c[np.hypot(x, y) < .17] = TEAL
        c[np.hypot(x, y) < .08] = NIGHT
        for k in range(10):                                          # stars between the eye and the border
            t = (k + .5) / 10 * math.tau
            q = np.hypot(x - .60 * math.cos(t), y - .60 * math.sin(t))
            w = np.arctan2(y - .60 * math.sin(t), x - .60 * math.cos(t))
            c[q < .05 + .035 * np.cos(w * 5)] = INLAY
        c[(r > .74) & (r < .77)] = INLAY
        c[(r >= .77) & (r < .93)] = LAPIS
        for k in range(12):
            t = k / 12 * math.tau
            q = np.hypot(x - .85 * math.cos(t), y - .85 * math.sin(t))
            q2 = np.hypot(x - (.85 + .05 * math.cos(k * 1.05)) * math.cos(t), y - (.85 + .05 * math.cos(k * 1.05)) * math.sin(t))
            c[(q < .06) & ((q2 > .055) | (k % 6 == 0))] = CREAM
        c[r >= .93] = INLAY
        return c
    mosaic('decal_mosaik_nacht', 421, colour)


def wasser_becken():
    """The water of the basins on the squares: deep teal, light that plays on it in a soft net, calm."""
    rng = np.random.default_rng(451)
    pts = m.relax(rng.random((46, 2)).astype(np.float32) * S, 1)
    _, d1, d2 = m.voronoi(pts, warp=70, seed=451)
    net = (1 - smooth(2, 26, d2 - d1)) * (.35 + .65 * fbm(5, 3, 453))
    base = mix(flat((16, 74, 84)), (34, 122, 122), fbm(4, 3, 455))
    base = mix(base, (150, 226, 210), net * .55)
    glow = np.array(TURQUOISE, np.float32) * (.10 + .45 * net)[..., None]
    save('wasser_becken', base, glow=glow)


def seerose():
    """Leaf of a water lily seen from above: round, a notch, veins, a paler rim."""
    dx, dy = (XX - S / 2) / (S * .47), (YY - S / 2) / (S * .47)
    r, a = np.hypot(dx, dy), np.arctan2(dy, dx)
    vein = np.abs(((a / math.tau * 14) % 1) - .5) * 2
    base = mix(flat((52, 92, 56)), (112, 142, 74), smooth(.2, 1.0, r) * .7 + .3 * fbm(6, 3, 461))
    base = mix(base, (156, 172, 104), smooth(.9, 1.0, vein) * .6 * smooth(.05, .3, r))
    alpha = np.where((r < .97 + .03 * np.sin(a * 9)) & ~((np.abs(a) < .16) & (r > .08)), 255.0, 0.0)
    save('seerose', base, alpha=ndimage.gaussian_filter(alpha.astype(np.float32), 1.0))


def palmblatt():
    """One frond of a palm along u: the rib in the middle, narrow leaves to both sides that point to its tip."""
    k = 2
    im = Image.new('L', (S * k, S * k), 0)
    lv = Image.new('L', (S * k, S * k), 0)
    d, dl = ImageDraw.Draw(im), ImageDraw.Draw(lv)
    rng = np.random.default_rng(431)
    n = 30
    for i in range(n):
        for side in (-1, 1):
            t = (i + .5 + rng.uniform(-.2, .2)) / n
            x0, y0 = (.03 + .93 * t) * S * k, S * k / 2
            long = (.47 * math.sin(math.pi * min(1, .16 + .84 * t)) ** .6 + .05) * S * k * rng.uniform(.86, 1.0)
            a = math.radians(62 - 34 * t + rng.uniform(-5, 5))
            x1, y1 = x0 + math.cos(a) * long, y0 + side * math.sin(a) * long
            x1 = min(x1, S * k - 6)
            w = 15 * k * (1 - .35 * t)
            nx, ny = -math.sin(a) * side, math.cos(a)
            mx, my = x0 + (x1 - x0) * .4, y0 + (y1 - y0) * .4
            pts = [(x0 - nx * w * .35, y0 - ny * w * .35), (mx - nx * w, my - ny * w), (x1, y1), (mx + nx * w, my + ny * w), (x0 + nx * w * .35, y0 + ny * w * .35)]
            d.polygon(pts, fill=255)
            dl.polygon(pts, fill=int(rng.uniform(70, 235)))
            dl.line([(x0, y0), (x1, y1)], fill=255, width=2 * k)
    d.line([(0, S * k / 2), (S * k * .985, S * k / 2)], fill=255, width=13 * k)
    dl.line([(0, S * k / 2), (S * k * .985, S * k / 2)], fill=250, width=8 * k)
    a = np.asarray(im.resize((S, S), Image.LANCZOS), np.float32)
    v = np.asarray(lv.resize((S, S), Image.LANCZOS), np.float32) / 255
    base = mix(flat((54, 76, 44)), (142, 156, 78), v) + grain(43, .5)[..., None]
    base = mix(base, (176, 148, 84), smooth(.82, 1.0, XX / S) * .5)
    save('palmblatt', base, alpha=a)


def palmrinde():
    """The trunk of a palm: rings of old leaf stubs, brown, lighter at their edges."""
    n = 14
    t = YY / S * n + (np.abs(((XX / S * 10) % 1) - .5) - .25) * .9 + (fbm(8, 2, 441) - .5) * .5
    fr = t - np.floor(t)
    base = mix(flat((86, 62, 40)), (164, 126, 80), smooth(.05, .9, fr) * .8 + fbm(20, 2, 443) * .2)
    base = base * relief(fr * 6, .6)[..., None] + grain(44, .6)[..., None]
    save('palmrinde', base)


JOBS = {
    'decal_glas': decal_glas, 'decal_mosaik_sonne': decal_mosaik_sonne, 'decal_mosaik_nacht': decal_mosaik_nacht,
    'wasser_becken': wasser_becken, 'seerose': seerose, 'palmblatt': palmblatt, 'palmrinde': palmrinde,
    'decal_sand': decal_sand, 'decal_riss': decal_riss, 'decal_zeichen': decal_zeichen,
    'boden_sand': boden_sand, 'boden_pflaster': boden_pflaster, 'boden_block': boden_block, 'boden_decke': boden_decke,
    'sandstein_mauer': sandstein_mauer, 'sandstein_quader': sandstein_quader, 'sandstein_fels': sandstein_fels,
    'gold': gold, 'putz': putz, 'dach': dach, 'bronze': bronze, 'zeichen': zeichen, 'fenster': fenster,
    'sandfall': sandfall, 'sandstrom': sandstrom, 'tiefe': tiefe,
    'haus_tief': haus_tief, 'dach_tief': dach_tief, 'gasse_tief': gasse_tief, 'kanal_tief': kanal_tief,
    'holz_dunkel': lambda: m.wood('holz_dunkel', (58, 40, 26), (104, 76, 48), 245),
    'tuch_rot': lambda: m.cloth('tuch_rot', (112, 40, 34), (166, 70, 52), 251),
    'tuch_blau': lambda: m.cloth('tuch_blau', (38, 46, 92), (66, 78, 136), 253),
    'keramik': lambda: save('keramik', mix(flat((150, 92, 58)), (196, 132, 84), fbm(8, 3, 255)) + grain(36, .5)[..., None]),
}


def main():
    only = sys.argv[sys.argv.index('--only') + 1:] if '--only' in sys.argv else list(JOBS)
    for k in only:
        JOBS[k]()


if __name__ == '__main__':
    main()
