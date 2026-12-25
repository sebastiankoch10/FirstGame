"""Painted materials of the temple and the bronze of the forest, with their heights (Claude, 25.12.2026; user: everything better).

They replace the sine patterns of materialien_tempel.py, materialien_bausatz_tempel.py and materialien_wald.py under the
same names, so no piece and no map changes; the mean colour of every material stays that of the picture it replaces
(figures and warnings must read as before). Heights: real surfaces (Poly Haven, CC0, ../../quellen_polyhaven/) for worn
and broken stone, computed ones for joints and metal. The colour is painted from the height, never the photograph.
The other materials of the forest: ../../level1/quellen/.

  python FirstGame_ArtPack/world3d/tempel/quellen/materialien_gemalt.py [--only NAME ...]

Writes <name>_farbe.png and <name>_hoehe.png (grey, 128 = middle, 8 steps a texel of height) into the material folder;
tests/tools/world3d/relief.py makes <name>_relief.png of it.
"""
from __future__ import annotations

import importlib.util
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

W3D = Path(__file__).resolve().parents[2]
SPEC = importlib.util.spec_from_file_location('werkbank_material', W3D / 'nebelgrat/quellen/materialien_nebelgrat.py')
m = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(m)
S, XX, YY = m.S, m.XX, m.YY
fbm, mix, smooth, relief, grain, cleft = m.fbm, m.mix, m.smooth, m.relief, m.grain, m.cleft
SCANS = W3D / 'quellen_polyhaven'
WALD, TEMPEL = W3D / 'level1/materialien', W3D / 'tempel/materialien'
STEPS = 8.0        # grey steps of _hoehe.png per texel of height


# ------------------------------------------------------------------ helpers
def blur(a, s):
    return ndimage.gaussian_filter(a, s, mode='wrap')


def scan(name, amount, low=60.0, soft=0.0, tiles=1):
    """Height of a scanned surface in texels: without its large swells (low), its spread brought to `amount`; tiles:
    how often it repeats across the picture (the pieces show few texels, a feature must be small to read as stone)."""
    f = next(SCANS.glob(name + '_disp.*'))
    h = np.asarray(Image.open(f).convert('L').resize((S // tiles, S // tiles), Image.LANCZOS)).astype(np.float32)
    h = np.tile(h, (tiles, tiles))
    if soft:
        h = blur(h, soft)
    h = h - blur(h, low)
    return h / max(1e-3, h.std()) * amount


def write(folder, name, rgb, h, mean, alpha=None):
    """The picture (its mean colour brought to `mean`) and its height."""
    out = folder / name
    out.mkdir(parents=True, exist_ok=True)
    keep = np.ones(rgb.shape[:2], bool) if alpha is None else alpha > 127
    if mean is not None:
        rgb = rgb * (np.array(mean, np.float32) / np.maximum(1.0, rgb[keep].mean(0)))
    rgb = np.clip(rgb, 0, 255).astype(np.uint8)
    im = Image.fromarray(rgb) if alpha is None else Image.fromarray(np.dstack([rgb, np.clip(alpha, 0, 255).astype(np.uint8)]))
    im.save(out / f'{name}_farbe.png', compress_level=7)
    if h is not None:
        Image.fromarray(np.clip(128 + h * STEPS, 0, 255).astype(np.uint8)).save(out / f'{name}_hoehe.png', compress_level=7)
    print('geschrieben', name, im.size, im.mode)


def painted(h, dark, mid, light, seed, contrast=1.0, blot=.35, micro=.45):
    """Colour from height: hollows dark, crowns light, wide patches of colour as a brush lays them, a baked trace of
    the relief (weak: the game lights the relief itself)."""
    cav = h - blur(h, 14)
    t = .5 + cav / max(1e-3, cav.std()) * .17 * contrast + (fbm(5, 4, seed) - .5) * blot
    t = np.clip(t, 0, 1)
    c = mix(np.zeros((S, S, 3), np.float32) + np.array(dark, np.float32), mid, smooth(0, .5, t))
    c = mix(c, light, smooth(.5, 1, t))
    warm = (fbm(3, 3, seed + 5) - .5)[..., None] * np.array([18, 4, -14], np.float32)
    return (c + warm) * relief(h, micro)[..., None] + grain(seed + 9, .28)[..., None]


def mossy(base, h, seed, amount=.4, col=(74, 86, 40), light=(112, 124, 58)):
    """Moss that sits in the hollows and spreads in patches."""
    f = fbm(6, 4, seed)
    low = smooth(.2, -1.2, h / max(1e-3, h.std()))
    k = smooth(1 - amount, 1 - amount + .22, f + low * .22)
    tuft = fbm(120, 2, seed + 3)
    return mix(base, mix(np.zeros_like(base) + np.array(col, np.float32), light, tuft), k * .85), h + k * (1.2 + tuft * 2.2)


def blocks(cw, ch, seed, gap=3.0, round_=12.0, uneven=1.6):
    """Dressed stones in rows (periodic): index, height (texels) and the joint 0..1."""
    row = np.floor(YY / ch).astype(int)
    u = (XX + (row % 2) * cw / 2) % S
    col = np.floor(u / cw).astype(int)
    n = S // cw
    idx = (row * n + col) % (n * (S // ch))
    wob = (fbm(26, 3, seed + 1) - .5) * 7
    ex = np.minimum(u % cw, cw - 1 - u % cw)
    ey = np.minimum(YY % ch, ch - 1 - YY % ch)
    e = np.minimum(ex, ey) + wob
    corner = np.minimum(np.hypot(np.maximum(0, round_ - ex), np.maximum(0, round_ - ey)), round_)
    e = np.minimum(e, round_ - corner + wob + 2)
    joint = 1 - smooth(gap * .4, gap + 1.5, e)
    rng = np.random.default_rng(seed)
    lift = rng.normal(0, 1, idx.max() + 1).astype(np.float32)[idx] * uneven
    tx, ty = rng.normal(0, 1, idx.max() + 1)[idx], rng.normal(0, 1, idx.max() + 1)[idx]
    tilt = (tx * (u % cw / cw - .5) + ty * (YY % ch / ch - .5)).astype(np.float32) * uneven
    h = (smooth(gap, gap + round_, e) * 6 + lift + tilt) * (1 - joint) - joint * 3
    return idx, h, joint


# ------------------------------------------------------------------ stone, wood, metal
def fels(seed, k):
    """The hewn face of a stone: chisel marks, pits, chipped places; no joints, the pieces have their own edges."""
    chip = scan('mossy_rock', 1.0, 24, .6, 2)
    pit = scan('rock_pitted_mossy', 1.0, 16, .5, 4)
    return k * (chip * 1.5 + pit * 1.0 + (m.stretched(9, 110, seed, 2) - .5) * 1.6 + (fbm(90, 2, seed + 1) - .5) * 2.2)


def metal(folder, name, mean, seed, dark, mid, light, patina=(70, 122, 100), size=30, patch=.22):
    h = (fbm(size, 2, seed) - .5) * 5.5 + (fbm(9, 2, seed + 2) - .5) * 3             # hammered
    c = painted(h, dark, mid, light, seed + 4, .38, .6, .3)
    k = smooth(1 - patch, 1 - patch + .2, fbm(7, 4, seed + 6) + smooth(.3, -1.4, h / h.std()) * .16)
    c = mix(c, patina, k * .5)
    write(folder, name, c, h, mean)


def kalkstein(name, mean, seed, dark, mid, light):
    """Weathered limestone of the temple."""
    h = fels(seed, .9)
    c = painted(h, dark, mid, light, seed + 2, .6, .4)
    c, h = mossy(c, h, seed + 6, .12)
    write(TEMPEL, name, c, h, mean)


def tempelboden(name, cw, ch, mean, seed, dark, mid, light, moss=.18, polish=1.0):
    idx, h, joint = blocks(cw, ch, seed, 3.2, 13, 1.5 / polish)
    h = h + scan('worn_rock_natural_01', .8 / polish, 20) + scan('mossy_rock', .7 / polish, 30, .8)
    rng = np.random.default_rng(seed + 1)
    ci, d1, d2 = m.voronoi((rng.random((26, 2)) * S).astype(np.float32), warp=40, seed=seed + 2)
    crack = (1 - smooth(.5, 2.0, d2 - d1)) * smooth(.55, .7, fbm(6, 3, seed + 3))
    h = h - crack * 2.5
    c = painted(h, dark, mid, light, seed + 4, .85, .3) + rng.normal(0, 5, idx.max() + 1)[idx][..., None]
    c = mix(mix(c, dark, joint * .8), dark, crack * .6)
    c, h = mossy(c, h, seed + 5, moss)
    write(TEMPEL, name, c, h, mean)


# ------------------------------------------------------------------ vine
def leaf_shape(kind, l, w):
    """Outline of a leaf along +x, its tip at l/2: 0 pointed, 1 lobed (oak), 2 star (maple); its upper half first."""
    if kind == 0:
        up = [(-.5, 0), (-.22, .42), (.1, .5), (.34, .28), (.5, 0)]
    elif kind == 1:
        up = [(-.5, 0), (-.36, .26), (-.26, .18), (-.12, .46), (.0, .28), (.16, .5), (.26, .28), (.4, .3), (.5, 0)]
    else:
        up = [(-.5, 0), (-.3, .3), (-.36, .62), (-.08, .44), (.02, .8), (.14, .34), (.34, .36), (.5, 0)]
    return [(x * l, -y * w) for x, y in up] + [(x * l, y * w) for x, y in reversed(up[1:-1])]


def tones(cols, k, rng):
    """Colour of a leaf by its light k 0..1 from the four tones shadow, body, light, glint, a little uneven."""
    f = np.clip(k + rng.normal(0, .10), 0, 1) * (len(cols) - 1)
    i = min(int(f), len(cols) - 2)
    a, b = np.array(cols[i], np.float32), np.array(cols[i + 1], np.float32)
    return np.clip((a + (b - a) * (f - i)) * rng.uniform(.93, 1.07), 0, 255)


def keep(folder, name, a, h, mean):
    """Colour bleeds under the cut edge, so nothing dark shows along it."""
    solid = a[..., 3] > 200
    ind = ndimage.distance_transform_edt(~solid, return_distances=False, return_indices=True)
    rgb = a[..., :3][tuple(ind)]
    out = folder / name
    out.mkdir(parents=True, exist_ok=True)
    if mean is not None:
        rgb = rgb * (np.array(mean, np.float32) / np.maximum(1, rgb[solid].mean(0)))
    Image.fromarray(np.dstack([np.clip(rgb, 0, 255), a[..., 3]]).astype(np.uint8)).save(out / f'{name}_farbe.png', compress_level=7)
    Image.fromarray(np.clip(128 + h * STEPS, 0, 255).astype(np.uint8)).save(out / f'{name}_hoehe.png', compress_level=7)
    print('geschrieben', name, a.shape[:2], 'RGBA')


def wein_blatt():
    """A hanging vine: a bent stem, leaves to both sides."""
    n, k = 512, 2
    im = Image.new('RGBA', (n * k, n * k), (0, 0, 0, 0))
    hi = Image.new('L', (n * k, n * k), 0)
    dr, dh = ImageDraw.Draw(im), ImageDraw.Draw(hi)
    rng = np.random.default_rng(161)
    cols = [(48, 30, 24), (104, 48, 34), (142, 72, 42), (128, 116, 62)]
    stem = [(n * .5 + math.sin(t * 9) * 12, n * (.02 + .95 * t)) for t in np.linspace(0, 1, 40)]
    dr.line([(x * k, y * k) for x, y in stem], fill=(84, 58, 38, 255), width=9, joint='curve')
    for i in range(3, 40):
        x, y = stem[i]
        for s in (-1, 1):
            l = rng.uniform(54, 88) * (1 - .35 * i / 40)
            b = (.5 if s > 0 else math.pi - .5) + rng.normal(0, .35)
            cx, cy = x + math.cos(b) * l * .55, y + math.sin(b) * l * .55
            ca, sa = math.cos(b), math.sin(b)
            pt = [((cx + px * ca - py * sa) * k, (cy + px * sa + py * ca) * k) for px, py in leaf_shape(2, l, l * .5)]
            c = tones(cols, rng.uniform(.2, .95), rng)
            dr.polygon(pt, fill=tuple(int(v) for v in c * .82) + (255,))
            dr.polygon(pt[:len(pt) // 2 + 1], fill=tuple(int(v) for v in np.clip(c * 1.08, 0, 255)) + (255,))
            dh.polygon(pt, fill=int(rng.uniform(100, 220)))
    a = np.asarray(im.resize((n, n), Image.LANCZOS)).astype(np.float32)
    a[:, :4], a[:, -4:] = 0, 0
    keep(TEMPEL, 'wein_blatt', a, np.asarray(hi.resize((n, n), Image.LANCZOS)).astype(np.float32) / 255 * 6 - 3, (98, 60, 40))


JOBS = {
    'bronze': lambda: metal(WALD, 'bronze', (104, 75, 35), 91, (44, 28, 14), (108, 78, 38), (184, 142, 78)),
    'schalenbronze': lambda: metal(WALD, 'schalenbronze', (55, 44, 29), 95, (22, 16, 11), (58, 46, 31), (108, 88, 58), (52, 74, 62)),
    'tempel_bronze': lambda: metal(TEMPEL, 'tempel_bronze', (96, 72, 44), 99, (40, 28, 18), (100, 76, 46), (170, 134, 82), size=48),
    'kalkstein_hoch': lambda: kalkstein('kalkstein_hoch', (107, 101, 86), 111, (58, 55, 49), (110, 104, 88), (158, 148, 124)),
    'kalkstein_dunkel': lambda: kalkstein('kalkstein_dunkel', (73, 70, 62), 121, (38, 38, 37), (74, 71, 63), (112, 106, 90)),
    'hofpflaster': lambda: tempelboden('hofpflaster', 128, 128, (77, 72, 61), 171, (42, 40, 35), (78, 73, 62), (110, 103, 86)),
    'hallenfliesen': lambda: tempelboden('hallenfliesen', 256, 256, (83, 75, 60), 181, (46, 41, 33), (84, 76, 61), (116, 106, 84), .08, 1.8),
    'nassstein': lambda: tempelboden('nassstein', 128, 128, (46, 57, 51), 191, (20, 28, 26), (46, 58, 52), (76, 90, 80), .26),
    'wein_blatt': wein_blatt,
}


def main():
    only = sys.argv[sys.argv.index('--only') + 1:] if '--only' in sys.argv else list(JOBS)
    for k in only:
        JOBS[k]()


if __name__ == '__main__':
    main()
