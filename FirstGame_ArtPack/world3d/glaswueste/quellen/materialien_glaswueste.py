"""Materials of the desert level "Die Wüste aus Glas" (Claude, 24.12.2026; place D of the user).

A thunderstorm has burnt the desert to glass: black glass with turquoise edges, molten glass that glows under it, frozen
waves, rows of spikes, dark ruins, dunes only at the edge. Every texture is computed and tiles without a seam; the
helpers are those of the castle and of the golden city.

  python FirstGame_ArtPack/world3d/glaswueste/quellen/materialien_glaswueste.py [--only NAME ...]

Writes materialien/<name>/<name>_farbe.png (RGBA where the alpha cuts the shape) and, for what glows, <name>_leuchten.png.
Three pictures are data for the glass ground of the game (godot/shaders/glass_ground.gdshader), not colours:
  glas_platten  red: tone of a plate, green: seams between plates, blue: streaks and bubbles
  glas_adern    red: thin glowing cracks, green: the glow round them, blue: a finer net of cracks
  glas_tiefe    red: pools of molten glass far below, green: clouds of turquoise in the glass, blue: slow large noise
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
SPEC = importlib.util.spec_from_file_location('material_goldstadt', ROOT.parent / 'goldstadt/quellen/materialien_goldstadt.py')
g = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(g)
m = g.m
m.OUT = ROOT / 'materialien'
S, XX, YY = m.S, m.XX, m.YY
fbm, mix, smooth, relief, grain, tone, save, flat = m.fbm, m.mix, m.smooth, m.relief, m.grain, m.tone, m.save, g.flat

SAND, SAND_DARK, SAND_LIGHT = (150, 104, 68), (104, 68, 52), (188, 140, 92)
GLASS, GLASS_LIGHT, TURQUOISE = (20, 32, 40), (70, 96, 108), (62, 170, 176)
EMBER, EMBER_HOT = (255, 122, 34), (255, 214, 120)
VIOLET, FLASH = (126, 86, 190), (242, 236, 255)


def cells(n, seed, warp, rounds=1):
    """Distance to the edge between the cells of n points on the torus (texels) and their index."""
    rng = np.random.default_rng(seed)
    pts = m.relax(rng.random((n, 2)).astype(np.float32) * S, rounds)
    idx, d1, d2 = m.voronoi(pts, warp=warp, seed=seed)
    return idx, d2 - d1


# ------------------------------------------------------------------ ground
def glas_platten():
    """The surface of the glass ground (8 m a tile): plates of about 2.5 m, a thin light seam between them, streaks."""
    idx, edge = cells(11, 301, 34, 2)
    shade = np.random.default_rng(303).random(16)[idx].astype(np.float32)
    red = .25 + .5 * shade + .25 * fbm(5, 3, 305)
    seam = 1 - smooth(1.0, 3.4, edge)
    chip = (1 - smooth(4, 22, edge)) * smooth(.52, .7, fbm(22, 3, 307))                # chipped edges catch light
    green = np.clip(seam + chip * .55, 0, 1)
    streak = smooth(.62, .95, m.stretched(3, 70, 309, 2)) * smooth(.35, .7, fbm(4, 3, 311))
    rng = np.random.default_rng(313)
    dots = (rng.random((S, S)) > .9994).astype(np.float32)
    bubble = np.clip(ndimage.gaussian_filter(dots, 1.6, mode='wrap') * 16, 0, 1)
    blue = np.clip(streak * .6 + bubble, 0, 1)
    save('glas_platten', np.dstack([red, green, blue]) * 255)


def glas_adern():
    """Cracks under the surface through which the molten glass glows (12 m a tile)."""
    _, e1 = cells(9, 321, 150)
    _, e2 = cells(26, 323, 110)
    _, e3 = cells(70, 325, 60)
    keep1 = smooth(.34, .56, fbm(3, 3, 327))
    keep2 = smooth(.46, .66, fbm(4, 3, 329))
    wide = .7 + 1.6 * fbm(7, 2, 331)
    line = np.maximum((1 - smooth(1.2 * wide, 4.6 * wide, e1)) * keep1, (1 - smooth(.8, 3.0, e2)) * keep2 * .85)
    glow = np.maximum(np.exp(-e1 / 30) * keep1, np.exp(-e2 / 15) * keep2 * .7)
    fine = (1 - smooth(.6, 2.2, e3)) * smooth(.5, .7, fbm(5, 3, 333))
    save('glas_adern', np.dstack([line, np.clip(glow, 0, 1), fine]) * 255)


def glas_tiefe():
    """What lies deep in the glass (24 m a tile): pools of molten glass, turquoise clouds, a slow noise."""
    pool = smooth(.52, .74, fbm(3, 4, 341)) * (.6 + .4 * fbm(14, 3, 343))
    crust, edge = cells(40, 345, 60)
    pool = pool * (.45 + .55 * (1 - smooth(4, 26, edge)))
    cloud = smooth(.4, .8, fbm(4, 4, 347))
    slow = fbm(2, 3, 349)
    slow = (slow - slow.min()) / (slow.max() - slow.min())
    save('glas_tiefe', np.dstack([pool, cloud, slow]) * 255)


def boden_sand():
    """The sand of this desert, burnt darker by the storm: calm wind ripples (8 m a tile)."""
    h = g.ripples(21, 351) * 2.6 + fbm(4, 3, 353) * 6 + fbm(40, 2, 354) * .6
    base = mix(flat(SAND_DARK), SAND_LIGHT, .3 + .42 * fbm(3, 4, 355) + .14 * g.ripples(21, 351))
    spark = (np.random.default_rng(357).random((S, S)) > .9985).astype(np.float32)          # grains that melted to glass
    base = base + grain(358, .4)[..., None]
    base = base * relief(h, .5)[..., None]
    save('boden_sand', mix(base, FLASH, ndimage.gaussian_filter(spark, .7, mode='wrap') * .9))


# ------------------------------------------------------------------ glass of the pieces: u round the body, v from foot to tip
def glass(name, deep, light, seed, streaks=26, arcs=.5):
    """Streaks that run from the foot to the tip, curved marks of broken glass, thin bright lines."""
    run = m.stretched(3, streaks, seed, 1)
    fine = m.stretched(4, streaks * 3, seed + 1, 1)
    warp = fbm(4, 3, seed + 2)
    shell = np.abs(np.sin((np.hypot((XX - S * .3) / S, (YY - S * .2) / S) * 26 + warp * 9)))
    body = .22 + .4 * run + .2 * fine + arcs * .25 * (1 - smooth(.0, .22, shell)) * smooth(.4, .7, fbm(3, 3, seed + 3))
    line = smooth(.86, .97, fine) * .7
    base = mix(mix(flat(deep), light, np.clip(body, 0, 1)), FLASH, line * .5)
    save(name, base + grain(seed + 5, .15)[..., None])


def mauer_dunkel():
    """The dark masonry of the ruins: burnt sandstone, joints that melted shut and shine a little."""
    sid, lx, ly, sw, sh, n = m.courses(371, 46, 60, 84, 150)
    cols = tone((74, 62, 66), 7, 0, 373, n, hue_k=.08)
    base = cols[sid] + grain(375, .8)[..., None] + (fbm(7, 3, 377)[..., None] - .5) * 22
    dist = np.minimum(np.minimum(lx, sw - lx), np.minimum(ly, sh - ly)) + (fbm(20, 2, 379) - .5) * 6
    h = smooth(0, 15, dist) * 5 + fbm(26, 3, 381) * 2.4
    base = base * relief(h, .75)[..., None]
    base = mix(base, (26, 22, 30), (1 - smooth(1.5, 4.5, dist)) * .92)
    base = mix(base, (40, 54, 62), smooth(.6, .8, fbm(5, 4, 383)) * .55)                     # glazed patches
    save('mauer_dunkel', base)


def fels_dunkel():
    """Burnt rock and slag: the crust round molten glass, the feet of spikes."""
    _, edge = cells(46, 391, 46)
    base = mix(flat((38, 32, 38)), (78, 64, 66), fbm(6, 4, 393)) + grain(395, .8)[..., None]
    h = smooth(0, 26, edge) * 5 + fbm(22, 3, 397) * 3
    base = base * relief(h, .8)[..., None]
    save('fels_dunkel', mix(base, (14, 12, 18), (1 - smooth(1, 6, edge)) * .85))


def schmelz():
    """Stone that ran and set again: dark glaze in long drops, embers in its cracks (v upward)."""
    run = m.stretched(4, 34, 401, 1)
    base = mix(flat((30, 30, 38)), (92, 82, 84), run * .7 + .3 * fbm(6, 3, 403)) + grain(405, .4)[..., None]
    base = base * relief(run * 6, .8)[..., None]
    _, edge = cells(16, 407, 90)
    crack = (1 - smooth(1.0, 4.0, edge)) * smooth(.42, .62, fbm(4, 3, 409))
    halo = np.exp(-edge / 16) * smooth(.42, .62, fbm(4, 3, 409))
    base = mix(base, EMBER, crack)
    save('schmelz', base, glow=mix(flat((0, 0, 0)), EMBER, np.clip(crack + halo * .3, 0, 1)))


def eisen():
    """Old iron of the lightning rods: brown black, rust in the hollows, scale marks of the strikes."""
    base = mix(flat((40, 34, 36)), (84, 70, 66), fbm(9, 3, 411))
    base = mix(base, (120, 66, 40), smooth(.56, .8, fbm(8, 4, 413)) * .6) + grain(415, .5)[..., None]
    save('eisen', base * relief(fbm(44, 2, 417) * 2.2, .5)[..., None])


def glut():
    """Molten glass (the game moves it, glass_melt.gdshader): crust that drifts on orange."""
    _, edge = cells(34, 421, 70)
    hot = 1 - smooth(4, 34, edge)
    base = mix(mix(flat((96, 24, 14)), EMBER, smooth(.1, .8, hot + .4 * fbm(6, 3, 423) - .2)), EMBER_HOT, smooth(.6, 1, hot))
    save('glut', base, glow=base * (.35 + .65 * hot)[..., None])


# ------------------------------------------------------------------ flat things
def decal_sand():
    """Sand that drifted over the glass: ripples, a thin ragged rim."""
    r = np.hypot((XX - S / 2) / (S * .47), (YY - S / 2) / (S * .38))
    edge = r + (fbm(5, 3, 431) - .5) * .6 + (fbm(18, 2, 433) - .5) * .2
    alpha = (1 - smooth(.5, 1.0, edge)) * (.8 + .2 * fbm(40, 2, 435))
    h = g.ripples(7, 437, .7)
    base = mix(flat(SAND_DARK), SAND_LIGHT, smooth(.1, .95, h) * .8) * relief(h * 2.2, .5)[..., None] + grain(439, .5)[..., None]
    save('decal_sand', base, alpha=alpha * 255)


def branches(seed, arms, steps, width, turn=.45, fork=.24, reach=.47):
    rng = np.random.default_rng(seed)
    im = Image.new('L', (S, S), 0)
    d = ImageDraw.Draw(im)

    def grow(x, y, a, n, w):
        for _ in range(n):
            a += rng.normal(0, turn)
            nx, ny = x + math.cos(a) * 30, y + math.sin(a) * 30
            if math.hypot(nx - S / 2, ny - S / 2) > S * reach:
                return
            d.line([(x, y), (nx, ny)], fill=255, width=max(2, int(w)))
            if w > 2 and rng.random() < fork:
                grow(nx, ny, a + rng.choice((-1, 1)) * rng.uniform(.5, 1.1), int(n * .7), w * .62)
            x, y, w = nx, ny, w * .95

    for k in range(arms):
        grow(S / 2, S / 2, k * math.tau / arms + rng.normal(0, .2), steps, width)
    return np.asarray(im.filter(ImageFilter.GaussianBlur(1.3)), np.float32) / 255


def decal_einschlag():
    """Where lightning struck: a star of fine branches burnt into the glass, white and violet, it still glows a little."""
    b = branches(441, 9, 18, 9)
    halo = ndimage.gaussian_filter(b, 12)
    r = np.hypot(XX - S / 2, YY - S / 2) / (S * .5)
    core = np.exp(-(r / .1) ** 2)
    base = mix(mix(flat(VIOLET), TURQUOISE, smooth(.2, .9, r)), FLASH, np.clip(b + core, 0, 1))
    alpha = np.clip(b * 1.1 + halo * 1.3 + core * .6, 0, 1) * (1 - smooth(.78, .98, r))
    save('decal_einschlag', base, alpha=alpha * 235, glow=base * np.clip(b * .8 + halo + core, 0, 1)[..., None])


def decal_glutriss():
    """An open crack of the ground: molten glass between dark lips."""
    b = branches(451, 5, 15, 15, .5, .3)
    wide = ndimage.gaussian_filter(b, 5)
    halo = ndimage.gaussian_filter(b, 22)
    base = mix(flat((14, 12, 16)), mix(flat(EMBER), EMBER_HOT, smooth(.6, 1, b)), smooth(.35, .7, b))
    alpha = np.clip(smooth(.12, .5, wide) + b, 0, 1)
    save('decal_glutriss', base, alpha=alpha * 245, glow=mix(flat((0, 0, 0)), EMBER, np.clip(b * 1.1 + halo * .3, 0, 1)))


JOBS = {
    'glas_platten': glas_platten, 'glas_adern': glas_adern, 'glas_tiefe': glas_tiefe, 'boden_sand': boden_sand,
    'glas_schwarz': lambda: glass('glas_schwarz', (12, 18, 24), (92, 120, 134), 361),
    'glas_welle': lambda: glass('glas_welle', (10, 30, 38), (74, 150, 156), 363, 34, .2),
    'glas_violett': lambda: glass('glas_violett', (34, 22, 58), (164, 128, 218), 365, 18),
    'glas_klar': lambda: glass('glas_klar', (44, 78, 92), (176, 224, 230), 367, 14),
    'mauer_dunkel': mauer_dunkel, 'fels_dunkel': fels_dunkel, 'schmelz': schmelz, 'eisen': eisen, 'glut': glut,
    'decal_sand': decal_sand, 'decal_einschlag': decal_einschlag, 'decal_glutriss': decal_glutriss,
    'holz_dunkel': lambda: m.wood('holz_dunkel', (44, 34, 34), (84, 66, 58), 471),
    'tuch_violett': lambda: m.cloth('tuch_violett', (52, 34, 76), (98, 70, 128), 473),
}


def main():
    only = sys.argv[sys.argv.index('--only') + 1:] if '--only' in sys.argv else list(JOBS)
    for k in only:
        JOBS[k]()


if __name__ == '__main__':
    main()
